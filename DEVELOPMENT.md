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

### 2026-12-24: 0.1.39 release preparation

- The user asked to ship a new version after accepting the changes below in
  game (individual checks not reported are listed in each entry).
- Scope since `v0.1.38`: the tabbed, resizable settings window (`b70d557`),
  and saved styles and the screen alert font fix (`524aa1f`).
- Updated the TOC, README, `release/changelog-0.1.39.md`,
  `release/UPLOAD-GUIDE.md`, and `release/curseforge-description.md`. Runtime
  files match `524aa1f` apart from the TOC version.
- `scripts/check.ps1` passes in Docker: luacheck (skipped during development),
  all 13 Lua suites, the Python tests, and the TOC check.

### 2026-12-24: Screen alert font

- Reported: the alert's font does not match the settings. Found and fixed one
  cause: changing Font, Outline, or Text shadow with settings open did not
  refresh the alert's sample, so it kept the old font.
- The user then confirmed the alert in combat is the wrong one. Suspected, not
  proven: its text is built at login and kept, so a font from before could
  survive the reset to the game default (the sample is built later). The alert
  now sets the default font outright before applying the settings.
- `/psc status` now lists the chosen font, its file, and the fonts the tracker
  and alert really have.
- Local: all Lua suites pass through Lupa (luacheck skipped).
- In game, 2026-12-24: the user reported the alert font seems to work now. The
  suspected cause was not confirmed separately. No version change.

### 2026-12-24: Saved styles

- A Saved styles section leads the Style tab (and that part of Blizzard's
  options page): save the whole setup under a name, then Load, Update, or
  delete it, with Undo for the last action until settings are reopened. Up to
  20, account-wide, in `savedStyles`.
- A style holds every plain setting, so new settings are included on their own.
  Left out: position lock, minimap button, window place, learned durations,
  debug log, and the custom sound files. Removing a custom sound renumbers the
  alerts in saved styles too.
- The Style tab now stays enabled on the Blizzard Cooldown Manager layout,
  showing only Saved styles.
- The SharedMedia note moved from the end of the Style tab to the custom sound
  help on Sound files, reworded to be about sounds.
- `Styles.lua` is a new file in the TOC: restart the client, not `/reload`.
- Local: all Lua suites and the Python tests pass (Lua through Lupa; Docker
  Desktop was not running, so luacheck was skipped).
- Tested uncommitted on base `b70d557`. In game, 2026-12-24: the user confirmed
  save, load, update, delete, and undo, and accepted it. Not individually
  reported: a style kept after `/reload`, and loading during combat.
- No version change.

### 2026-12-24: Tabbed, multi-column settings window (experiment)

- The movable window (`/psc`, minimap button) has tabs: General, Alerts,
  Sound files, Style. Each tab lays its sections side by side in up to two 400 px
  columns, balanced so the taller column is shortest. The window keeps one
  size on every tab and layout: the tallest tab in any layout (up to the
  screen's height), set only when it opens. Clicks, tabs, layout changes,
  and presets never resize it; a tab that outgrows it scrolls until the
  window is reopened. Columns rebalance on open, tab or layout change, and presets, not on
  each click. Tabs with nothing that applies are disabled. Blizzard's
  embedded options page keeps every section on one scrolling page.
- Style is split into Style (presets), Text, and Border & bar, and the Echo
  sounds have their own section, so those tabs fill both columns. Help text
  no longer says "above" or "below" for settings on other tabs.
- Review fixes: every tab is measured the same way so switching tabs never
  resizes the window; switching tabs saves and leaves the box being typed
  in; a one-column window is wide enough for the tab buttons; only open,
  tab or layout changes, and presets rebalance the columns (not Reset,
  Match Blizzard's size, or custom sound edits).
- The missing-seal look (Show missing-seal text, Missing symbol,
  Placeholder icon, Hide tracker when no seal is active) moved from No seal
  active to a new Missing-seal look section after What to show, so the
  Alerts tab holds only alerts and Show seal icon reveals Placeholder icon
  on its own tab. The Test help moved from the end of Sounds to the end of
  the alerts.
- A resize grip in the window's bottom right corner: dragging resizes it
  (narrower than two columns drops to one, live; shorter scrolls), and the
  size is saved with the position in `settingsWindow` (`width`, `height`)
  and replaces the automatic fit. Double-click the grip to fit the settings
  again; sizing starts only on a drag, since starting it on mouse down made
  each double-click land on a different size in game. Blizzard's options
  page has no grip.
- Second review's fixes: the window opens with two columns only where it
  clears the tracker's default place (screens at least 1908 UI px wide);
  smaller screens open with one, and dragging the grip wider gives two. It
  first opens 20 px from the right edge (was 60) so 1920 px screens keep
  two. A resize up to 20 px too narrow keeps both columns and widens back to
  fit them, and sizes are saved in whole pixels. Closing the window mid-resize ends the resize and
  saves the size.
- Simulated window: 824 x 617 px in every layout, or 824 x 679 px with
  the Unsealed Wrath screen alert on (Alerts is then tallest).
- Local: all Lua suites pass through Lupa (Docker Desktop was not running,
  so luacheck was skipped); `git diff --check` clean. Tested
  uncommitted on base `e43d87b`.
- In game: the user tested the build and accepted it on 2026-12-24. Individual
  checks were not reported (resizing, Escape during a resize, dropdowns and
  edit boxes in the second column, embedded page).
- No version change.

### 2026-12-23: Carried forward from 0.1.38

- Published `v0.1.38` by tag (history entry "Pally Seal Cooldowns 0.1.38
  release"). Not yet confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.38.
- The CurseForge app manages this addon on the dev client and replaced the
  junction again on 2026-12-23 (relinked; see the 0.1.38 history). Check
  `git status` and relink after it updates to 0.1.38, or stop CurseForge
  managing it there.
- In game, not tested from 0.1.38: the Echo emblem hiding and returning on a
  real spec or talent change without `/reload` (tested with a faked talent
  answer and `/reload`).
- In game, not individually reported from 0.1.37: the Seal of Fury placeholder
  in each layout that shows it, and the choice after `/reload`.
- In game, not individually reported from 0.1.36: the screen alert's return on
  switching back while 3 Echoes are stored, and its color for the new seal.
- In game, not individually reported from 0.1.35: the screen alert's end on
  unleash and on expiry, turning it on in combat, a custom message, **Reset
  alert to default**, and the Blizzard Cooldown Manager layout.
- In game, not individually reported from 0.1.33: the Echo timer's restart on
  each landed hit, its end when Echoes expire or are unleashed, the icon
  layouts, **Above bar**, the winged crest on a narrow bar, and the setting
  after `/reload`.
- In game, not individually reported from 0.1.32: removing a middle custom
  sound, the messages for a wrong or refused file, the 20-sound limit, and
  custom sounds after `/reload`.
- In game, pending from 0.1.31: the
  loud sounds other than Loud: Bright bell; the Echo emblem centered on the
  fill with **Show seal icon** on; switching bar to swing with fonts
  remembered printing nothing; the swing bar font checks from the 2026-12-08
  entry.
- Open: whether Holy Strike (2495) stores an Echo. In the 20:48 capture, two
  of three casts changed no aura; the third came right after a seal change.
- Not individually confirmed in game, from 0.1.30: the swing line reparent
  fix, the drag fix's placement, the emblem's gap above the swing bar, and
  whether moving the swing line back into the clip after toggling "Hide
  tracker when no seal is active" is refused.
- Optional: Echo sound debug lines are formatted before the debug check; guard
  them if it ever matters.
