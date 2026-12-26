# 0.1.40

- **New: The Creator's layout.** The gold star at the bottom of the **Layout**
  menu is the addon author's personal setup: the swing timer bar with a color
  for each seal, the seal's name, the main-hand swing line, and your Echoes
  above the bar. It keeps your position, alerts, and sounds. **Undo**, or
  switching to another layout before you change anything, brings your own look
  back. `/psc style creator` works too.
- **New: Reset this layout.** A button under the **Layout** menu puts the
  current layout's position, size, look, and display options back to their
  defaults, with **Undo**. Alerts, sounds, and saved styles stay.
- **Fixed: the display now matches the settings preview.** The small icon bar
  keeps its texture and metal outline when settings close. The large icon and
  the swing bar's seal icon have the preview's rounded corners, and the preview
  shows countdowns, bars, and borders the way the live display does.
- **Fixed: no-seal display cut off at the top.** Black lines no longer show
  above the small bar, and icon borders, the alert glow, and Echoes above the
  bar are no longer clipped.
- **Fixed:** the Essential Cooldowns icon's sample border, and the screen
  alert's sample, no longer stay on screen after settings close.

Targets Forever beta 1.60.1, interface 16001. 14 Lua test suites pass locally.
