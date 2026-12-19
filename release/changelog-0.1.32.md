# 0.1.32

- **New: up to 20 custom sounds.** The **Sounds** section now lists your own
  sounds, one per line, and each alert can use a different one. Click **Add a
  sound** for another line and **X** to remove one; alerts using a removed
  sound go back to their default.
- **Easier to add:** copy a `.wav`, `.ogg`, or `.mp3` into
  `_forever_\Interface\MySounds`, restart the game, and type just its file
  name, such as `alert.wav`. Files elsewhere in the Interface folder still
  work by their path.
- **Hear it right away:** pressing Enter on a new file saves and plays it, and
  a line under the list says whether the game found it.
- **Names are optional:** without one, the sound menus use the file's name.

The custom sound you already set is kept as the first in the list.

Targets Forever beta 1.60.1, interface 16001. 12 Lua test suites pass locally.
