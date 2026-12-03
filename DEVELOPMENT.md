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

### 2026-12-02: Settings sample border and swing bar defaults

- The settings sample's no-seal phase played the combat-alert glow, which
  covered the border being styled. The sample now shows the plain missing seal;
  the alert plays for one no-seal phase only after **Combat alert** changes,
  jumping straight to it. Real combat alerts are unchanged.
- Swing timer bar fonts: with **Font**, **Outline**, and sizes at their
  defaults, the label and timer copy the font file, size, and outline of
  `SwingTimerMainHandFrame`'s own texts, read live (a number such as the idle
  0.0 is the timer, words such as "Main Hand" the label, blank texts are
  skipped), falling back to `GameFontHighlightSmall`. Applies to the sample and
  the native display.
- Removed the **Swing Timer** preset. On the swing layout, **Default** restores
  Blizzard's look in full (atlas fill and frame, fonts, fill growing, white
  0.0); other presets keep the art. No preset changes size: a new **Match
  Blizzard's size** button under the swing bar sliders copies width, height,
  and display size from `SwingTimerMainHandFrame` (426 x 30 at 1 if missing).
- Font size sliders at 0 read "Default (N px)", N being the size the layout's
  text uses (`addon.LayoutFontSizes`, recorded in `ApplyLayout`).
- `/psc status` on the swing layout lists Blizzard's bar size, scale, and each
  text's font next to this bar's.
- Removed a stray `66` before a comment in `Settings.lua` that broke loading.
- Local: Docker checks passed (luacheck, all Lua suites, Python tests, TOC
  check). In game: accepted by the user on 2026-12-02 (sample border, swing
  bar fonts and size, presets, font size sliders).
- Committed on 2026-12-02 together with the two entries below; no version
  change.

### 2026-12-01: Settings wiring review

- Traced every saved setting from its control to where the tracker and native
  display read it and where it is repaired on load. Fixed:
  - Native display: returning **Font**, **Outline**, or a font size to the game
    default now restores the missing-seal status text, the swing bar's "Seal
    Timer" label, and the native REFRESH SEAL text; before, they kept the
    previous font until `/reload`.
  - With the native display and **Hide outside combat** on, the settings sample
    was hidden and reshown on every update, which can stop its combat-alert
    glow and bounce. It now stays shown.
  - Presets keep **Warning color**, which now sits with the refresh warning
    rather than in Style (presets used to reset it to red).
  - Open settings views refresh after `/psc` commands that change settings
    (lock, sound, style, counter, warn, scale, reset) and after a change in the
    other view; before, they showed stale values and layout rows.
  - `/psc warn` rounds to whole seconds like the Warning time slider; `/psc`
    help lists `style`. Bar layout without the Cooldown Manager bar atlas
    resets its fill when the texture returns to the default. The sound hint
    promises a preview on selection only where dropdowns provide one.
- Local: `scripts/check.ps1` passed (luacheck, all Lua suites, Python tests,
  TOC check); each new regression test was confirmed to fail without its fix.
  In game, pending: font and outline reset on the native display (including
  the swing label and REFRESH SEAL), the sample's combat alert with Hide
  outside combat on, and `/psc lock` or `/psc style bar` updating the open
  settings window.
- Committed on 2026-12-02 with the entry above; no version change.

### 2026-11-30: One-page settings

- Settings are one scrolling page instead of a General category with Layout,
  Alerts, Appearance, and Presets sub-pages (or tabs in the standalone window).
  **Layout** is the first choice, with a short description of the chosen
  layout, followed in setup order by **Position & size**, **What to show**,
  **Refresh warning**, **No seal active**, and **Style**. Layout-specific
  options sit in those sections (widths and Essential snapping under Position
  & size, the icon bar toggle under What to show, bar texture and countdown
  under Style). Rows that do not apply are hidden and the rows below close the
  gap; with the **Blizzard Cooldown Manager** layout only the two alert
  sections remain, without their visual rows.
- Each alert keeps its timing, look, and sound together: **Warning time**
  (renamed from Refresh warning) and **Warning color** lead Refresh warning.
  Each sound choice has a **Test** button beside it in place of the separate
  test rows; **Audio channel** sits once at the end of No seal active. Presets
  lead Style, ahead of the fine controls. Help text is shorter. Rows stack by
  height instead of fixed offsets.
- Blizzard's options window cannot move and covers the tracker, so `/psc` and
  the minimap button now toggle the addon's own movable window. It first opens
  at the right edge and reopens where it was last dragged (saved as
  `settingsWindow`). The AddOns options page remains, with an **Open movable
  window** button that closes Blizzard's options and opens it.
- The movable window uses Blizzard's portrait frame (`PortraitFrameTemplate`,
  as on the spellbook): title bar, close button, a seal icon portrait, and the
  settings in a dark inset below the portrait. Clients without that template
  get the classic dialog frame (gold `UI-DialogBox-Border` and header banner).
  The AddOns page keeps no frame of its own.
- New **Swing Timer** style preset, shown only for the swing timer bar layout,
  so the bar matches Blizzard's main-hand swing timer in width, height, text,
  and shading: default style (including the atlas fill and frame, which other
  presets keep as chosen), the bar filling up as time passes, and the idle
  timer's white 0.0 as the missing symbol. Width, height, and display size are
  copied from `SwingTimerMainHandFrame` as sized in Edit Mode (its size and
  effective scale relative to UIParent), clamped to the settings' ranges;
  Blizzard's 426 x 30 at size 1 when that frame is unavailable. Warning and
  sound settings are unchanged. The label stays "Seal Timer" (user's choice).
- New **Swing bar height** setting (`swingHeight`, 15-60 px, default 30) under
  Position & size for the swing layout; the bar was fixed at 30 px. Reset
  position and size restores it.
- While any settings view is open out of combat, the tracker loops a sample
  seal (30 s, or warning time + 10 s; then 4 s with no seal), marked SAMPLE,
  even if Hide outside combat or Hide tracker when no seal would hide it. It
  shows the refresh warning and the combat alert, plays no sounds (real alerts
  still follow the real seal), ends on combat entry, and resumes after combat.
  With the native display, the native widgets are hidden by alpha and the
  sample uses the addon's own widgets, so it may differ slightly from the
  native look. No sample for the Blizzard Cooldown Manager layout.
- Local: `scripts/check.ps1` passed (luacheck, all Lua suites including the
  rewritten settings test, Python tests, TOC check). In game, pending: spacing
  and scrolling of the one page in the AddOns settings canvas and the
  standalone `/psc` window, dropdown and Test button alignment (dropdowns
  narrow to 170 px beside Test), whether "&" renders in "Position & size",
  every layout's visible rows, presets grid, and switching layouts while the
  page is open. Also pending: dragging and reopening the movable window, the
  Open movable window button closing Blizzard's options, Escape, the window's
  frame (portrait icon, title, inset spacing, scroll bar inside the inset), the
  sample seal in each layout (and how closely it matches the native display),
  the sample ending on combat entry, and the real tracker returning on close.
- Committed on 2026-12-02 with the entries above; no version change. README
  and CurseForge description still describe the old sub-pages; update them
  with the release.

### 2026-11-26: Carried forward from 0.1.27

- Published `v0.1.27` by tag. GitHub Actions passed on `main` and the tag
  (luacheck included) and created the GitHub Release with
  `PallySealCooldowns-v0.1.27-forever.zip`; the upload step passed. Not yet
  confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25, 0.1.26, or 0.1.27.
- The 12 bundled `Sounds/*.wav` files are deleted in the working tree but remain
  in Git and in the release; with them deleted, the settings test fails at the
  bundled-sound check.
- The client addon folder is a real copy, not a junction. Its 0.1.27
  `Settings.lua` and TOC were copied in from the repository; the other files
  match apart from line endings.
- In game, not individually confirmed for the 0.1.27 slider arrows and value
  boxes: alignment on every page, decimal entry for Display size, the snap gap
  for font and icon sizes, Escape and clamping, and values after `/reload`.
- In game, pending for the **Blizzard Cooldown Manager** layout (shipped untested):
  Blizzard's Cooldown Manager shows the seal while this addon shows nothing;
  refresh and missing-seal sounds still play on the native display and the
  estimated tracker; Refresh warning changes when the refresh sound plays;
  switching to and from the layout outside combat; settings pages list only the
  alert options.
- In game, with no specific result reported: dying with a seal up plays no sound.
- Known limitations from code review, not seen in game; fix only if they show up:
  - One empty lookup at combat exit, on zoning, or during a seal switch could play a
    false missing-seal alert.
  - After a `/reload` in combat, a seal lost in that fight may not warn.
  - A loss seen with the sound off can play when the sound is enabled.
  - With **Hide outside combat** on, the hidden tracker stops polling, so the
    out-of-combat sound checks run only on aura events. (The Blizzard Cooldown
    Manager layout keeps polling.)
- Older items with no specific later confirmation; they may be stale:
  - Command damage (spell 20424) no longer resets the seal timer: retest.
  - Sound checks: how each bundled sound sounds and its volume against game audio,
    Ready check and Alarm clock on Forever 1.60.1, and SharedMedia listing and
    playback.
  - Essential Cooldowns icon: no taint in combat, and Edit Mode follow behavior.
  - Combat cancellation and dispel: which removal signals the client provides.
    Enemy dispel remains a documented limitation.
