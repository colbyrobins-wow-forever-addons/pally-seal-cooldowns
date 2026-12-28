# 0.1.42

- **Fixed the missing-seal glow on the Swing timer bar.** The combat alert's
  glow was a gold smear across the middle of the bar. It is now a clean gold
  halo around the bar's frame, and the text inside stays clear.
- **Small icon with timer bar glows as a whole.** The halo now surrounds the
  icon and bar together, instead of only the icon.

The Large icon and Essential Cooldowns icon keep their glow, and your **Combat
alert** choice stays as it is.

**Restart the game after updating.** The new glow uses a new texture file, which
`/reload` does not load.

Targets Forever beta 1.60.1, interface 16001. 14 Lua test suites pass locally.
