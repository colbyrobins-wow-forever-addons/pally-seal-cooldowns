# Development and release workflow

Features and fixes are developed and tested in game before establishing a new
release version. Git commits track development independently of release numbers.

## Development cycle

1. Make a focused change and add regression coverage for changed behavior.
2. Run the local checks. Record what passed and what still needs the client.
3. Leave the change uncommitted in the working tree. Do not commit each edit;
   iterate on the working tree through in-game testing.
4. The Forever client loads the addon through a directory junction to this
   repository's `PallySealCooldowns` folder, so saved edits go live on the next
   `/reload`. Restart the client after adding files or changing the TOC. Do not
   bump the TOC version or build a release archive for this step. Remove the link
   only with `cmd /c rmdir "<client addon folder>"`, never a recursive delete,
   which can delete the source files.
5. Record the base Git commit (`git rev-parse --short HEAD`), the uncommitted
   changes under test (`git status --short`), client build, date, scenarios, and
   observed results. Compare timers with actual buffs; test combat entry,
   recasts, seal switches, cancellation, expiration, sound controls, both
   layouts, and settings after `/reload`.
6. Fix problems, rerun the relevant local checks, `/reload`, and repeat in-game
   testing until the user accepts the results. Record untested cases as pending.
7. After the user accepts the in-game results, commit the source, tests,
   documentation, and required assets together, and update the unreleased work
   below with the scope and verification status.

Run all local checks from the repository root with Docker Desktop running:

```powershell
scripts/check.ps1
```

This runs `scripts/check.sh` in the same Ubuntu release and packages as CI:
luacheck, the Lua and Python tests, and the TOC check. Test dependencies are not
shipped with the addon.

Without Docker, run each `tests/*_test.lua` from the repository root with any Lua
5.1 runtime, such as `lua` or Lupa's `lupa.lua51.LuaRuntime().execute(...)`. This
skips luacheck, so say so when recording results.

## Release gate

After in-game acceptance and a request to prepare a release:

1. Choose the next version with the user and update the TOC, release changelog,
   and current upload metadata together. Do not infer a released baseline from
   an old archive or upload guide.
2. Run the local suites and check that the release content matches the accepted
   test build, apart from release metadata and documentation.
3. Commit the release changes, tag that commit as `v<version>`, and create the
   matching archive under ignored `dist/`. Include only the addon folder and its
   required assets.
4. Publish only when requested. Record publication separately from preparation.
   Pushing a `v*` tag is the publish step: `.github/workflows/ci-release.yml`
   reruns the checks, requires the tag to match the TOC version and
   `release/changelog-<version>.md`, then creates the GitHub Release and uploads
   to CurseForge. Push one tag by name, and never push a tag while preparing.
5. After publishing, move that release's entries below unchanged to the top of
   `docs/development-history.md`, and carry anything still pending forward as a
   new entry.

## Current unreleased work

Log what Git cannot show: in-game results, uncommitted test builds, and release
status. Entries from shipped releases are in `docs/development-history.md`.

### 2026-12-10: 0.1.31 release preparation

- User asked to make a new release and chose 0.1.31, following the 0.1.x
  pattern. Recorded as release authorization, not in-game acceptance: the
  checks marked pending in the entries below (custom path chat messages, the
  other 15 loud sounds, the Echo emblem with the seal icon on, switching to
  swing with fonts remembered) were not reported.
- Scope since `v0.1.30`: every entry below down to "Swing bar fonts no longer
  change between redraws" (commits `efe5a1a` through `8326f82`).
- Updated the TOC, README version, `release/changelog-0.1.31.md`,
  `release/curseforge-description.md`, and `release/UPLOAD-GUIDE.md`. Runtime
  files match `8326f82`; only release metadata and documentation changed.
- Not pushed or published. Publishing is pushing the `v0.1.31` tag.

### 2026-12-10: Custom sound files

- Requested: load your own `.wav`; .wav files dropped into `Sounds/` were not
  listed, because addons cannot list a folder, and the user reported the
  bundled sounds were too quiet. (Measured: bundled sounds peak
  at -4 to -15 dBFS, about -19 dBFS RMS, by `make_alert_sounds.py`'s caps.)
- Every sound menu gains **Custom file** (after the built-ins, before
  SharedMedia), with a **File path** box per alert shown only while it is
  chosen. Paths are cleaned into the form the game plays: slashes, quotes, and
  doubled backslashes are fixed, a full Windows path is cut to its Interface
  part, and anything not a .wav/.ogg/.mp3 inside Interface (or containing
  `..`) is refused with a chat explanation. **Test** saves a typed path first,
  then says in chat whether the game played it. A missing file falls back to
  the alert's default sound. Saved paths are re-checked on load. A hint under
  **Audio channel** explains the folder and restart, shown while any alert
  uses a custom file.
- Uncommitted on base `7a2bf06`. Full `scripts/check.sh` passes in Docker;
  tests in `tests/settings_test.lua`.
- In game (user report): a generated test alert (`TestAlert.wav`, 16-bit mono
  44.1 kHz, -1 dBFS peak) plays from both `Interface\MySounds\` and
  `Interface\AddOns\MySounds\`, so `.wav` files outside `AddOns` work. The
  first try failed only because the file was added while the client was
  running; it was found after a full restart, as the hint says. Still
  pending: a wrong path falling back to the default with the "couldn't play"
  chat message, which depends on `PlaySoundFile` reporting false for a
  missing file.
- Requested: one custom file for several alerts. The four per-alert path
  boxes are replaced by one **Custom sound file** box under **Audio
  channel** (`customSoundPath`), shown while any alert uses **Custom file**;
  every such alert plays it. The test build's per-alert paths are taken over
  on load: the first usable one, in refresh, missing, 3 Echoes, unleash
  order, becomes the shared path, and the old keys are removed.
- Settings placement: the box appeared far below the alert that chose Custom
  file, under the Unsealed Wrath heading. **Audio channel**, **Custom sound
  file** (now always shown, so it can be set first), and the sound hints now
  have a **Sounds** section of their own, after Unsealed Wrath and before
  Style. Under each alert set to Custom file, a note names the file it plays
  (or says none is set) and points to Sounds.
- A **Test** button beside the path box (box narrowed to 270 px) saves a
  typed path, then plays only the custom file, whether or not an alert uses
  it, and says in chat whether the game found it. Unlike an alert's Test, a
  missing file plays nothing else.
- Requested: name the custom sound and list it first. A **Custom sound name**
  box above the path (`customSoundName`; trimmed, `|` removed so it cannot
  start text codes, 32 characters at most; empty means "Custom file"). Once a
  valid path is set, the custom choice leads every sound menu under that
  name; without one it stays after the built-ins, so players who never use it
  see no change. Saving a name or path refreshes the menus and selectors, and
  the note under an alert shows the name with the file. Full
  `scripts/check.sh` passes in Docker. In game: pending.
- Review fixes: leaving the path box with an unusable path (closing the
  window, say) now says in chat why it was not saved, instead of dropping it
  unseen; Enter then losing focus still says it once. The custom sound name is
  cut at 32 characters rather than 32 bytes, so an accented letter is never
  split. Full `scripts/check.sh` passes in Docker. In game: pending.
- Second review fixes: a full path is now cut only at the Interface folder
  right inside a game folder (`_forever_`, `_retail_`, and so on), so
  `C:\Interface\WoW\_forever_\Interface\MySounds\a.wav` saves as
  `Interface\MySounds\a.wav`, and a path like `Sound\Interface\x.ogg` is
  refused instead of rewritten. The path box reapplies settings only when the
  saved path changes (Enter, then the focus loss, ran it twice). A Test with
  a refused path and none saved says only that it was refused, then plays
  the default. Choosing a sound in a dropdown now goes through the alert's
  Test, so picking Custom file with no file set says so in chat. Full
  `scripts/check.sh` passes in Docker. In game: pending.
- Requested: louder versions of the bundled sounds as separate choices, kept
  alongside the originals. `scripts/make_loud_sounds.py` writes
  `<Name>Loud.wav` for all 16 bundled sounds: it compresses the peaks (4:1),
  raises the average to about -12 dBFS, and soft-limits peaks under -1 dBFS.
  Measured: +7 to +11 dB RMS for the generated sounds and the gentle chime,
  +3.5 dB for the cat meow (already the loudest). They follow Cat meow in
  every sound menu as **Loud: <name>** (keys `<key>loud`); about 1.5 MB more
  in the ZIP. `tests/test_loud_sounds.py` checks each copy's length, ceiling,
  and gain. Full `scripts/check.sh` passes in Docker.
- In game (2026-12-10, user report, after a client restart): **Loud: Bright
  bell** plays and sounds fine. The other 15 loud sounds were not reported;
  pending, especially Loud: Glass ping and Loud: Gentle chime.
- Committed at the user's request, with the rest of this entry; the
  in-game checks marked pending above stay pending.

### 2026-12-10: Swing bar seal icon and per-seal bar colors

- Requested: the seal's icon on the swing timer bar, and a bar color for each
  seal. Both are swing-layout options, off by default.
- **Show seal icon** (What to show): Blizzard's bound seal icon, which the
  swing layout already had but kept invisible, shows at the bar's left inside
  the frame, trimmed like the seal box icon. The fill, label room, text shadow,
  and swing line start after it. **Placeholder icon** is offered again for it.
- **Color the bar by seal** (Style), then one color per seal; defaults are
  each seal's Echo color. The seal's name is secret in combat, so a separate
  aura container with one slot per seal (filtered to that seal's ranks, like
  the Echo emblems) binds a fill of its own in that seal's color; Blizzard
  shows only the active seal's. The main fill turns invisible and is raised
  one level so its pip and text shadow draw over the colored fill, with the
  text above both. Colored fills are desaturated so the tint reads true.
  The container is built the first time the option is on; if the client
  refuses it, chat says so once and the bar keeps its own fill. The fallback
  tracker and settings sample color the bar by the seal's name, and keep the
  seal's color through the refresh warning, like the native bar.
- Seal rank IDs moved from `NativePrototype.lua` to `SealLogic.lua`, grouped
  by seal; the filter for all seals is unchanged.
- Uncommitted on base `efe5a1a`. Locally (Docker `scripts/check.ps1`):
  luacheck clean, every Lua suite passes, Python tests and the TOC check pass;
  `git diff --check` clean. Regression tests in `tests/native_display_test.lua`,
  `tests/appearance_test.lua`, `tests/settings_test.lua`, and
  `tests/addon_events_test.lua`.
- In-game checklist (pending): the icon shows the active seal and changes
  with a seal switch in combat; the grayed placeholder shows with no seal; each
  seal's color is right in and out of combat, including a seal switch in
  combat; the pip and the "Seal Timer" text draw over the colored fill; Bar
  counts down, a chosen bar texture, and Bar's own color; the swing line and
  an Echo emblem with the icon on; turning the options off restores the bar.
  Whether the desaturated main-hand atlas tints well is a visual call for the
  user. No version change.
- Review fixes: turning **Color the bar by seal** off, or leaving the swing
  layout, only disabled the fills container, so an active seal's fill could
  stay on screen, frozen. The container is now hidden as well, like the Echo
  sets. Swing bar fonts (from `efe5a1a`): a read that found only the label,
  as when Blizzard's timer text is blank, ended the pending read, so the timer
  font was never read. Now a read stays pending until both fonts are
  remembered, and later out-of-combat redraws fill in only the missing one,
  never replacing a remembered font. Choosing the swing layout in combat now
  also reads later instead of asking the player to choose it again. Full
  `scripts/check.sh` passes in Docker.
- In game (2026-12-10, user report, through the junction): the review-fix
  checklist passed. The colored fill hides when **Color the bar by seal** is
  turned off and on other layouts, and returns on the swing layout.
  `/psc status` lists remembered label and timer fonts, which stayed the same
  through combat, seal loss and recast, and relogging. The rest of the
  checklist above (seal icon, colors in combat, Bar counts down, textures)
  was not reported separately. Committed at the user's request.
- Review nits, on base `82e5343`, uncommitted: the fallback tracker and the
  settings sample now trim the swing bar's seal icon like the native bar, and
  draw it whole on other layouts. The fallback tracker's seal color now
  matches an aura by the name of any of its seal's ranks, not only the base
  spell's, and remembers a name matching no seal once every rank's name has
  been read, so renders stop looking it up. The tracker's aura names are the
  names it queried, so they stay readable in combat; the reported in-combat
  color loss could only come from a rank named unlike its base spell, which
  this covers. Comment fix on the swing glow, which stays around the whole
  bar with the icon shown. Full `scripts/check.sh` passes in Docker.
- In game (user report): all ten review-nit cases passed. The settings sample
  and live bar trim the icon alike, other layouts draw it whole, and the
  placeholder is trimmed. The missing-seal glow surrounds the whole bar.
  Seal colors are right per seal and after a seal switch in combat, the
  sample shows Righteousness's color, and there are no errors or frame-rate
  drops. The fallback tracker's color matching is covered only by local
  tests, since the native display is always available in normal play.
  Committed at the user's request.
- Review fixes, on base `7a2bf06`, uncommitted: the fallback tracker's seal
  name lookup counted a rank whose name had not loaded yet (nil) as read, so
  a seal could lose its color until `/reload`. A nil name now keeps the
  lookup incomplete unless the client says the spell does not exist; while
  incomplete it rebuilds at most once a second instead of on every render;
  and `SPELLS_CHANGED` clears it. Choosing the swing layout again no longer
  replaces remembered swing fonts, and warns that they couldn't be read only
  when one is still missing. With **Show seal icon** on, the Echo emblem is
  centered on the fill instead of the whole bar, so it moves right by half
  the icon's width. Full `scripts/check.sh` passes in Docker. In game:
  pending (emblem position with the icon on; switching bar to swing with
  fonts remembered, which should print nothing). Committed at the user's
  request, before in-game testing.

### 2026-12-08: Junction restored (test session)

- The client folder was a real copy of released 0.1.30 (dated 2026-12-07,
  matching `v0.1.30` apart from line endings), most likely installed by the
  CurseForge app. Earlier in-game reports on 2026-12-08 therefore ran 0.1.30,
  not the font fix below. The repository's `Emblems/` and `Sounds/` files had
  been deleted from the working tree; restored with `git restore`.
- Moved the client folder to
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-junction-a07b790-c657578f`
  (89 files, SHA-256 identical after the move) and linked the client folder to
  this repository's `PallySealCooldowns`; 89 files match through the link. Done
  at the user's request while the client was still running, so `/reload` or
  restart before testing.
- Base `a07b790`; the swing bar font fix below was tested uncommitted on top of
  it, then committed on 2026-12-10.
- In-game checklist: swing bar fonts stay the same through combat, seal loss
  and regain, and relogging; `/psc status` lists remembered label and timer
  fonts; emblems and bundled sounds load. In-game acceptance pending.

### 2026-12-08: Swing bar fonts no longer change between redraws

- Reported: with the Default style, the swing timer bar's look sometimes
  changed after relogging, and later also mid-session after a clean restart.
  The bar re-read its label and timer fonts from Blizzard's main-hand swing
  timer on every redraw (seal lost or regained, combat end, Edit Mode). Those
  texts change while Blizzard's bar runs: blank right after login, and other
  texts can fill in during combat, so a different font could be picked.
- Second build (in game: the font stayed put, user reported "i think its
  fixed"): the first read taken out of combat was saved (`blizzardSwingFonts`)
  and used from then on; **Match Blizzard's size** forgot it.
- Third build, per the user: fonts are read only when the swing layout is
  chosen (Settings or `/psc style swing`, out of combat), saved, and never
  read at redraws. If the read finds nothing (Blizzard's swing timer hidden,
  or in combat), the saved fonts stay and chat says to show Blizzard's swing
  timer and choose the layout again. **Match Blizzard's size** only resizes
  again. Players already on the swing layout with nothing saved (upgrading
  from 0.1.30) get one read at the first redraw out of combat where Blizzard's
  bar shows both its label and timer. `/psc status` lists the remembered
  fonts. The first test build's `swingFonts` is discarded.
- Cause inferred, not captured: the live read sorts Blizzard's texts by what
  they show, so different moments could pick different texts.
- Base `a07b790`. Regression tests in `tests/appearance_test.lua`
  and `tests/addon_events_test.lua`. Locally (Lupa, Docker not running, so no
  luacheck): every Lua suite passes; `git diff --check` clean.
- In game (2026-12-10): the user reports the third build as fixed and is
  testing longer; committed at that point. Still to confirm over that testing:
  choosing Swing timer bar from another layout keeps Blizzard's look; choosing
  it in combat or with Blizzard's swing timer hidden prints the message; fonts
  stay through combat, seal changes, Edit Mode, `/reload`, and relog; the
  upgrade read. No version change.

### 2026-12-05: Carried forward from 0.1.30

- Published `v0.1.30` by tag (history entry "Pally Seal Cooldowns 0.1.30
  release"). Not yet confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.30.
- The CurseForge app manages this addon on the dev client and has replaced the
  junction before. Check `git status` and relink after it updates to 0.1.30,
  or stop CurseForge managing it there.
- Open: whether Holy Strike (2495) stores an Echo. In the 20:48 capture, two
  of three casts changed no aura; the third came right after a seal change.
- Not individually confirmed in game: the swing line reparent fix, the drag
  fix's placement, the emblem's gap above the swing bar, and whether moving the
  swing line back into the clip after toggling "Hide tracker when no seal is
  active" is refused.
- Optional: Echo sound debug lines are formatted before the debug check; guard
  them if it ever matters.
