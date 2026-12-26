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

### 2026-12-25: 0.1.40 release preparation

- The user accepted The Creator's layout and asked to commit it and publish a
  new release (individual checks not reported are listed in each entry).
- Scope since `v0.1.39`: the display and preview fixes, **Reset this layout**,
  the screen alert sample fix, and The Creator's layout (`de3c239`).
- Updated the TOC, README, CurseForge description, `release/changelog-0.1.40.md`, and
  `release/UPLOAD-GUIDE.md`. Runtime files match `de3c239` apart from the TOC
  version.

### 2026-12-25: The Creator's layout

- The **Layout** menu offers **The Creator's layout**: the swing timer bar with the
  user's own size, look, and display options, draining as they confirmed. It
  keeps the player's position, alerts, and sounds, and offers Undo.
  Leaving it unchanged brings the old look back. It replaced a row under
  **Saved styles** that was never committed.
- `/psc style creator` chooses it too. `/psc style` now uses the same code as
  the menu.
- The menu entry is last, with a gold star and name, and its description says
  it is the addon author's own setup.
- `scripts/check.ps1` passes in Docker, including luacheck.
- The user tried it through the link as uncommitted changes on `3444201`, then
  accepted it and asked for a release. Not individually reported: choosing it
  and Undo from each layout, in and out of combat, and after `/reload`.

### 2026-12-26: Screen alert sample ends with settings

- The user reported the screen alert's sample staying up for a couple of seconds
  after settings close, for example after choosing a style. It only ended on its
  3 second timer; closing settings now ends it at once. The real alert at 3
  Echoes has its own frame and is not touched.
- The user tested the fix in game and confirmed it works. Not individually
  reported: the real alert at 3 Echoes afterwards.

### 2026-12-26: Reset this layout

- **Reset this layout**, under the layout choice, resets the current layout's
  position, size, look, and display options in one click, with an Undo. Alerts,
  sounds, and saved styles stay. Other layouts' own settings stay too, but the
  settings all layouts share change everywhere, as the tooltip says.
- `scripts/check.sh` passes, including luacheck. Pushed to a branch for testing.
- In game, pending: the reset and Undo on each layout, in and out of combat, the
  tooltip, and the button's place under the layout choice.

### 2026-12-26: Small bar matches the settings preview

- A player reported the small icon bar losing its texture and metal outline
  when settings close. The preview used Blizzard's Cooldown Manager bar art;
  the native display never did. The native small bar now has the same fill,
  outline, rounded icon corners, icon border margins, and white seal name.
- `scripts/check.sh` passes, including luacheck; the new native display checks
  fail without the fix. Pushed to a branch for testing at the user's request.
- The user tested the small bar fix in game and asked for the same check on
  the other layouts, then chose to fix everything it found:
  - Essential: the sample's icon border stayed on screen after settings closed,
    red if they closed during its red part. It is now hidden with the sample.
  - Large icon: the native icon has the sample's rounded corners, dark backing,
    and name color. The swing bar's seal icon has rounded corners too.
  - The sample no longer colors the border and bar at the refresh warning, shows
    whole seconds under 10 (tenths stay on the swing bar), draws the thin bar's
    dark track, and puts custom borders around the icon, as the native display
    does. The fallback tracker keeps its warning colors and tenths.
- The user then saw black lines above the small bar in game with no seal
  active. The clip around the missing-seal display ended at the tracker's top,
  cutting off the icon border, the alert glow, and an Echo emblem above the bar
  (its last 3 px stayed as dark slivers). The clip now opens 64 px above.
  The user confirmed in game that this fixed the lines.
- `tests/preview_match_test.lua` draws both on every layout and compares them,
  so a later change to only one fails.
- In game, not individually reported: each layout against its preview with and without a seal, in
  and out of combat; closing settings on Essential while the sample is red; and
  Solid and Tooltip borders.

### 2026-12-24: Carried forward from 0.1.39

- Published `v0.1.39` by tag (history entry "Pally Seal Cooldowns 0.1.39
  release"). Not yet confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.39.
- The CurseForge app manages this addon on the dev client and replaced the
  junction again on 2026-12-23 (relinked; see the 0.1.38 history). Check
  `git status` and relink after it updates to 0.1.39, or stop CurseForge
  managing it there.
- In game, not individually reported from 0.1.39: a saved style kept after
  `/reload`, loading a style in combat, resizing the settings window, Escape
  during a resize, dropdowns and edit boxes in the second column, and the
  embedded options page.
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
