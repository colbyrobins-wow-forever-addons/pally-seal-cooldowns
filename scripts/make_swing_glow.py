"""Generates the swing bar's combat alert halo: PallySealCooldowns/SwingGlow.tga.

Needs Pillow. Writes next to the addon regardless of the current directory:

    python scripts/make_swing_glow.py

The texture is a white halo around a rounded box, tinted by the addon. Appearance.lua
draws its corners at a fixed size and stretches only the straight edges between
them, so it fits a bar of any size. CORNER, REACH, and the texture's size must
match CreateAlertGlow and StyleAlertGlow there.
"""
import math
from pathlib import Path

from PIL import Image

OUTPUT = Path(__file__).resolve().parent.parent / "PallySealCooldowns" / "SwingGlow.tga"
SIZE = 128           # texture pixels
SCALE = 3            # texture pixels per UI unit
CORNER = 16          # UI units per corner piece
REACH = 12           # UI units the halo extends past the bar's frame
RADIUS = 3           # the box's corner radius, in UI units
LINE = 1.1           # half-width of the bright rim
INSIDE = 3           # the halo is gone this far inside the frame's edge


def alpha(distance):
    """Opacity at a signed distance from the frame's edge; positive is outside."""
    rim = 0.55 * math.exp(-((distance / LINE) ** 2))
    if distance >= 0:
        soft = 0.6 * max(0.0, 1 - distance / REACH) ** 2.2
    else:
        soft = 0.6 * max(0.0, 1 + distance / INSIDE) ** 2
    return min(1.0, rim + soft)


def box_distance(x, y, half):
    """Signed distance from a centered rounded square."""
    dx, dy = abs(x) - half + RADIUS, abs(y) - half + RADIUS
    return math.hypot(max(dx, 0), max(dy, 0)) + min(max(dx, dy), 0) - RADIUS


def main():
    image = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
    center = SIZE / 2
    half = center / SCALE - REACH
    for row in range(SIZE):
        for column in range(SIZE):
            x, y = (column + 0.5 - center) / SCALE, (row + 0.5 - center) / SCALE
            value = round(255 * alpha(box_distance(x, y, half)))
            image.putpixel((column, row), (255, 255, 255, value))
    image.save(OUTPUT)


if __name__ == "__main__":
    main()
