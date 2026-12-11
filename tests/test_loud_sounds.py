"""Checks the bundled loud sounds that scripts/make_loud_sounds.py writes."""

import unittest

from scripts.make_loud_sounds import CEILING, SOUNDS_DIR, SOURCES, read, rms


class LoudSoundTests(unittest.TestCase):
    """Every bundled sound has a louder copy that never clips."""

    def test_each_sound_has_a_louder_copy_under_the_ceiling(self) -> None:
        for name in SOURCES:
            with self.subTest(sound=name):
                quiet, quiet_rate = read(SOUNDS_DIR / f"{name}.wav")
                loud, loud_rate = read(SOUNDS_DIR / f"{name}Loud.wav")
                self.assertEqual(loud_rate, quiet_rate)
                self.assertEqual(len(loud), len(quiet), "Same length as the original")
                self.assertLessEqual(max(abs(s) for s in loud), CEILING + 1e-4, "Never clips")
                # At least 3 dB louder on average (1.41 times the RMS).
                self.assertGreater(rms(loud), 1.41 * rms(quiet))


if __name__ == "__main__":
    unittest.main()
