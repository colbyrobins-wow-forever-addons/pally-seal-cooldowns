# 0.1.36

- **Fixed: the screen alert now goes away as soon as you switch seals.** With
  **Show screen alert at 3 Echoes** on, the message used to stay up until a hit
  with the new seal used the stored Echoes, so a miss or being out of range
  could leave it on your screen.

If you switch back while the 3 Echoes are still stored, the alert returns.

Targets Forever beta 1.60.1, interface 16001. 12 Lua test suites pass locally.
