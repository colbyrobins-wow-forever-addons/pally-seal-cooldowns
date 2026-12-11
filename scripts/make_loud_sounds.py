"""Write a louder copy of every bundled alert sound in PallySealCooldowns/Sounds/.

Each <Name>.wav gets a <Name>Loud.wav beside it, offered as its own sound
choice. The bundled sounds already peak near -4 dBFS, so turning them up alone
would gain little; instead the peaks are compressed, the whole sound is raised
to a much higher average level, and a soft limiter keeps it just under -1 dBFS
without hard clipping. Standard library only. Run it after regenerating any
bundled sound:

    python scripts/make_loud_sounds.py
"""
import math
import struct
import sys
import wave
from pathlib import Path

SOUNDS_DIR = Path(__file__).resolve().parent.parent / "PallySealCooldowns" / "Sounds"
SOURCES = [
    "RefreshChime", "DoubleChime", "BrightBell", "GlassPing", "RisingArpeggio", "HolyShimmer",
    "HarpPluck", "SoftGong", "WoodBlock", "BubblePop", "UrgentBeeps", "RadiantBurst",
    "HammerOfLight", "TripleStrike", "EchoRelease", "CatMeow",
]
THRESHOLD = 0.2      # compression starts here, relative to the sound's own peak
RATIO = 4.0
ATTACK = 0.001       # seconds
RELEASE = 0.08
TARGET_RMS = 0.25    # about -12 dBFS; the bundled sounds sit near -19 dBFS
MAX_GAIN = 8.0       # about +18 dB, so a very quiet tail is not raised into noise
KNEE = 0.6           # the limiter is untouched below this level
CEILING = 0.89       # about -1 dBFS


def read(path):
    with wave.open(str(path), "rb") as source:
        channels, width, rate = source.getnchannels(), source.getsampwidth(), source.getframerate()
        if width != 2:
            raise ValueError(f"{path.name}: expected 16-bit samples, found {8 * width}-bit")
        raw = source.readframes(source.getnframes())
    values = struct.unpack(f"<{len(raw) // 2}h", raw)
    # Mixed down to mono, as every bundled sound already is.
    samples = [sum(values[i:i + channels]) / channels / 32768 for i in range(0, len(values), channels)]
    return samples, rate


def compress(samples, rate):
    peak = max(abs(s) for s in samples) or 1.0
    threshold = THRESHOLD * peak
    attack = math.exp(-1 / (ATTACK * rate))
    release = math.exp(-1 / (RELEASE * rate))
    envelope, out = 0.0, []
    for s in samples:
        level = abs(s)
        coefficient = attack if level > envelope else release
        envelope = coefficient * envelope + (1 - coefficient) * level
        gain = (envelope / threshold) ** (1 / RATIO - 1) if envelope > threshold else 1.0
        out.append(s * gain)
    return out


def limit(s):
    level = abs(s)
    if level <= KNEE:
        return s
    room = CEILING - KNEE
    return math.copysign(KNEE + room * math.tanh((level - KNEE) / room), s)


def rms(samples):
    return math.sqrt(sum(s * s for s in samples) / len(samples)) or 1e-9


def dbfs(value):
    return 20 * math.log10(max(value, 1e-9))


def louder(samples, rate):
    squeezed = compress(samples, rate)
    gain = min(MAX_GAIN, TARGET_RMS / rms(squeezed))
    return [limit(s * gain) for s in squeezed]


def write(path, samples, rate):
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(rate)
        out.writeframes(b"".join(struct.pack("<h", int(round(s * 32767))) for s in samples))


def main():
    for name in SOURCES:
        samples, rate = read(SOUNDS_DIR / f"{name}.wav")
        loud = louder(samples, rate)
        write(SOUNDS_DIR / f"{name}Loud.wav", loud, rate)
        print(f"{name}Loud.wav: peak {dbfs(max(abs(s) for s in samples)):.1f} -> "
              f"{dbfs(max(abs(s) for s in loud)):.1f} dBFS, RMS {dbfs(rms(samples)):.1f} -> "
              f"{dbfs(rms(loud)):.1f} dBFS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
