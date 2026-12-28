# Development history

Dated entries moved from `DEVELOPMENT.md` once their release shipped, newest
first, including in-game test records. Each entry describes the project as it
was then. Current process and open work are in `DEVELOPMENT.md`.

## Development log

### 2026-12-27: Pally Seal Cooldowns 0.1.42 release

- At the user's request, `main` (through `332aaad`, "Prepare Pally Seal
  Cooldowns 0.1.42 release") was pushed, then tag `v0.1.42` by name. The CI runs
  for both passed, CurseForge accepted the upload, and the GitHub Release has
  `PallySealCooldowns-v0.1.42-forever.zip` (107 files, contents matching the
  tagged addon folder). Not yet confirmed on the CurseForge file feed.

### 2026-12-27: 0.1.42 release preparation

- The user asked to deploy after accepting both halos in game; what was not
  individually reported is listed in the two entries below.
- Scope since `v0.1.41`: the combat alert's glow on the two bar layouts.
- Updated the TOC, README, `release/changelog-0.1.42.md`, and
  `release/UPLOAD-GUIDE.md`. The CurseForge description is unchanged.

### 2026-12-27: Small bar combat alert halo

- **Small icon with timer bar** now has the swing bar's halo, around the icon
  and bar together, instead of a square glow on the icon alone. The Large icon
  and Essential Cooldowns icon keep the square glow.
- Test build: base `79d5bff` plus this change, uncommitted. All local checks pass.
- Accepted in game on 2026-12-27: the halo's look on this layout.
- In game, not individually reported: combat and the settings sample
  separately, and the narrowest and widest bar.
- No version change.

### 2026-12-27: Swing bar combat alert halo

- Reported in game: on the swing bar, the combat alert's glow was a gold smear
  over the middle of the bar, because the square icon glow was stretched to the
  bar's size. The bar now has a halo around its frame, clear inside, from the
  new `SwingGlow.tga` (`scripts/make_swing_glow.py`). Other layouts keep the
  square glow. The live display and the settings sample share the code.
- Test build: base `5dd085f` plus this change, uncommitted. The new texture
  needs a full client restart, not `/reload`. All local checks pass.
- Accepted in game on 2026-12-27: the halo in combat and in the settings sample.
- In game, not individually reported: the halo's end on casting a seal; each
  **Combat alert** choice; the narrowest and tallest bar; with the seal icon
  shown and an Echo emblem above the bar; and the icon layouts' glow, unchanged.
- No version change.

### 2026-12-25: Pally Seal Cooldowns 0.1.41 release

- At the user's request, `main` (through `edd62f4`, "Prepare Pally Seal
  Cooldowns 0.1.41 release") was pushed, then tag `v0.1.41` by name. The CI runs
  for both passed, CurseForge accepted the upload, and the GitHub Release has
  `PallySealCooldowns-v0.1.41-forever.zip` (106 files, contents matching the
  tagged addon folder). Not yet confirmed on the CurseForge file feed.

### 2026-12-25: 0.1.41 release preparation

- The user asked to deploy without reporting in-game results. That is release
  authorization, not in-game confirmation; the checks in the entry below are
  still pending.
- Scope since `v0.1.40`: **Hide empty Echoes outside combat**, on by default.
- Updated the TOC, README, CurseForge description, `release/changelog-0.1.41.md`,
  and `release/UPLOAD-GUIDE.md`.

### 2026-12-25: Hide empty Echoes outside combat

- Requested: **Hide empty Echoes outside combat** (`echoHideEmpty`, on by
  default, also for existing settings) under **What to show**, offered with an Echo emblem or border. Out of
  combat with no Echo stored, the unlit pieces hide; the rest of the tracker and
  the active seal's box stay. Combat or a stored Echo brings them back.
- With it on, the unlit emblem shown with a seal is drawn in a clip frame of
  ours, because nothing inside Blizzard's button may change in combat.
- Local checks: luacheck, all 14 Lua suites, the Python tests, and the TOC
  check pass in Docker.
- In-game acceptance pending; base commit `e5342a8` plus these uncommitted
  changes, no version change. To check, with and without a seal: hiding out of
  combat, returning on combat start, staying while Echoes remain after combat,
  the seal box, **Above bar** and **Middle of bar**, both icon borders, **Hide
  tracker when no seal is active**, and the setting after `/reload`.

### 2026-12-25: Pally Seal Cooldowns 0.1.40 release

- At the user's request, `main` (through `0fc99ef`, "Prepare Pally Seal
  Cooldowns 0.1.40 release") was pushed; its CI run, including luacheck,
  passed before tag `v0.1.40` was pushed by name. The tag's release workflow
  passed (check and release jobs), the CurseForge upload printed "Success!",
  and the GitHub Release has `PallySealCooldowns-v0.1.40-forever.zip` (106
  files, contents matching the tagged addon folder). Not yet confirmed on the
  CurseForge file feed.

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

### 2026-12-24: Pally Seal Cooldowns 0.1.39 release

- At the user's request, `main` (through `abf62cd`, "Prepare Pally Seal
  Cooldowns 0.1.39 release") was pushed; its CI run, including luacheck,
  passed before tag `v0.1.39` was pushed by name. The tag's release workflow
  passed (check and release jobs), the CurseForge upload printed "Success!",
  and the GitHub Release has `PallySealCooldowns-v0.1.39-forever.zip` (106
  files, matching the tagged addon folder). Not yet confirmed on the
  CurseForge file feed.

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

### 2026-12-23: Pally Seal Cooldowns 0.1.38 release

- At the user's request, `main` (through `8b6d095`, "Prepare Pally Seal
  Cooldowns 0.1.38 release") was pushed; its CI run, including luacheck,
  passed before tag `v0.1.38` was pushed by name. The tag's release workflow
  passed (check and release jobs), the CurseForge upload printed "Success!",
  and the GitHub Release has `PallySealCooldowns-v0.1.38-forever.zip` (105
  files, matching the tagged addon folder). Not yet confirmed on the
  CurseForge file feed.

### 2026-12-23: 0.1.38 release preparation

- User accepted the change in game and asked to prepare and publish 0.1.38.
- Scope since `v0.1.37`: the Echo emblem hidden without Unsealed Wrath
  (`647ff8f`).
- Updated the TOC, README version, `release/changelog-0.1.38.md`,
  `release/UPLOAD-GUIDE.md`, and `release/curseforge-description.md`. Runtime
  files match `647ff8f` apart from the TOC version.
- Lua and Python tests pass locally. Docker was off, so luacheck is left to CI
  on `main`, which must pass before the tag is pushed.

### 2026-12-23: Hide the Echo emblem without Unsealed Wrath

- A player reported the three empty Echo circles on the swing timer bar in
  tank spec. The emblem, the seal box beside it, the icon layouts' Echo border,
  and the Echo sounds now stay hidden when `IsPlayerSpell(1310735)` reads
  false; the short bar shows the seal name in the emblem's place. An unreadable
  answer or a missing API keeps the old behavior. Rechecked on
  `PLAYER_ENTERING_WORLD` and `SPELLS_CHANGED`. Settings keep the emblem's
  options and add a "not learned" hint.
- Local: all 13 Lua suites and both Python suites pass under Lupa and Python on
  a scratch copy of HEAD plus these changes, with the assets restored
  (luacheck not run: Docker was down). The new Echo tests fail against the old
  code. `git diff --check` is clean.
- In game, reported by the user: `IsPlayerSpell(1310735)` prints `true` on a
  Ret paladin with the talent. With a temporary helper addon (outside the
  repository, deleted after) that made only 1310735 read false, the user
  reported "everything works": the emblem hidden, the settings hint, the other
  layouts, and the emblem's return after switching the fake off and
  reloading. Accepted.
- In game, not tested: a real spec or talent change (too costly to repeat);
  that relies on `SPELLS_CHANGED` rechecking without `/reload`.
- Committed after acceptance. No version change.
- The CurseForge app had replaced the junction with a real 0.1.37 folder
  (11:48 that day) and deleted `PallySealCooldowns/Emblems/` and
  `PallySealCooldowns/Sounds/` from the repository. Restored both with
  `git restore`. Moved the real folder to
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-junction-5f1ed1f-0f91f164-985e-456b-bde7-948bf1e914f5`
  (105 files, SHA-256 match), and relinked the junction to the repository's
  `PallySealCooldowns` folder (105 files read through it match). The installed
  copy differed from the source only in line endings, apart from this
  change's files. Relinked while the client was running; restart it before
  testing.

### 2026-12-20: Pally Seal Cooldowns 0.1.37 release

- At the user's request, `main` (through `59d0a28`, "Prepare Pally Seal
  Cooldowns 0.1.37 release") was pushed; its CI run, including luacheck,
  passed before tag `v0.1.37` was pushed by name. The tag's release workflow
  passed (check and release jobs), the CurseForge upload printed "Success!",
  and the GitHub Release has `PallySealCooldowns-v0.1.37-forever.zip` (105
  files; contents match the archive built from the tag). Not yet confirmed on
  the CurseForge file feed.

### 2026-12-20: 0.1.37 release preparation

- User accepted the change in game and asked to prepare and publish 0.1.37. The
  cases not individually reported are in the entry below.
- Scope since `v0.1.36`: the Seal of Fury placeholder icon (`d35b2f8`).
- Updated the TOC, README version, `release/changelog-0.1.37.md`, and
  `release/UPLOAD-GUIDE.md`. Runtime files match `d35b2f8` apart from the TOC
  version.
- Lua and Python tests pass locally. Docker was off, so luacheck is left to CI
  on `main`, which must pass before the tag is pushed.

### 2026-12-20: Seal of Fury placeholder icon

- **Placeholder icon** offers Seal of Fury, the one seal it was missing.
- Tested in game uncommitted on `81f1ac1` and accepted ("it works in game"); no
  version change. Not individually reported: each layout that shows the icon,
  and the choice after `/reload`.
- Lua and Python tests pass locally; luacheck not run (Docker was off).

### 2026-12-19: Pally Seal Cooldowns 0.1.36 release

- At the user's request, `main` (through `3c018df`, "Prepare Pally Seal
  Cooldowns 0.1.36 release") and then tag `v0.1.36` were pushed by name. The
  tag's release workflow passed (check and release jobs), the CurseForge
  upload printed "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.36-forever.zip` (105 files; contents match the
  archive built from the tag). Not yet confirmed on the CurseForge file feed.

### 2026-12-19: 0.1.36 release preparation

- User accepted the fix in game and asked to prepare and publish 0.1.36. The
  cases not individually reported are in the entry below.
- Scope since `v0.1.35`: the screen alert ends on a seal change (`9f54aa1`).
- Updated the TOC, README version, `release/changelog-0.1.36.md`,
  `release/UPLOAD-GUIDE.md`, and `release/curseforge-description.md`. Runtime
  files match `9f54aa1` apart from the TOC version.
- `scripts/check.ps1`, including luacheck, passes on the release content.

### 2026-12-19: Screen alert ends on a seal change

- User report on 0.1.35: the screen alert sometimes stayed after switching
  seals. It followed only the stack count, and Echoes stay stored until a hit
  with the new seal lands, so a miss or being out of range kept it up.
- The alert for an Echo now shows only while that Echo's seal is active.
  Switching back while 3 Echoes are still stored shows it again.
- Tested uncommitted on `6878c0e`; no version change. `scripts/check.ps1` passes.
- In game, first build: the alert still stayed until the Echoes were used. The
  debug log shows the cast recognized in combat, so the likely cause is the
  alpha set on frames inside the pulse animation (not confirmed). Each Echo's
  alert is now shown or hidden whole, from outside its own pulse, and
  `/psc debug on` logs "echo alert seal=" on each change.
- In game, second build, 2026-12-19: the user confirmed it works and accepted
  it. Not individually reported: switching back while 3 Echoes are stored, the
  new seal's color, and the Blizzard Cooldown Manager layout.

### 2026-12-19: Pally Seal Cooldowns 0.1.35 release

- At the user's request, `main` (through `234ff4e`, "Prepare Pally Seal
  Cooldowns 0.1.35 release") and then tag `v0.1.35` were pushed by name. The
  tag's release workflow passed (check and release jobs), the CurseForge
  upload printed "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.35-forever.zip` (105 files; contents match the
  archive built from the tag). Not yet confirmed on the CurseForge file feed.

### 2026-12-19: 0.1.35 release preparation

- User accepted the screen alert in game and asked to ship 0.1.35. The cases
  not individually reported are in the entry below.
- Scope since `v0.1.34`: the screen alert at 3 Echoes (`12b35e7`).
- Updated the TOC, README version, `release/changelog-0.1.35.md`, and
  `release/UPLOAD-GUIDE.md`; `release/curseforge-description.md` was updated
  with the feature. Runtime files match `12b35e7` apart from the TOC version.
- `scripts/check.ps1`, including luacheck, passes on the release content.

### 2026-12-19: Screen alert at 3 Echoes

- **Show screen alert at 3 Echoes** (off by default) shows a large pulsing
  "<SWITCH SEALS!>" while 3 Echoes are stored, on any layout, with message, size,
  and height settings. Blizzard's stack count gates it, as for the emblem's third piece.
- Tested uncommitted on `39af192`. `scripts/check.ps1` passes.
- At 22:34 the client's junction was replaced by a real folder holding an
  unmodified 0.1.32, most likely by the CurseForge app. The 91 tracked
  `Emblems` and `Sounds` files were deleted from the working tree through it
  and restored from `HEAD`. Relinked on request with the client running: the
  folder moved to `<workspace>/addon-deployment-backups/
  PallySealCooldowns-before-junction-39af192-cd222531-6790-478e-8235-02cb6cd89847`;
  all 105 files match by SHA-256, and files read through the junction
  match the source.
- In game, 2026-12-19: the user confirmed it works and accepted it. Not
  individually reported: its end on unleash and on expiry, turning it on in
  combat, a custom message, **Reset alert to default**, and the Blizzard
  Cooldown Manager layout.

### 2026-12-19: Pally Seal Cooldowns 0.1.34 release

- At the user's request, `main` (through `a1b62a2`, "Prepare Pally Seal
  Cooldowns 0.1.34 release") and then tag `v0.1.34` were pushed by name. The
  tag's release workflow passed (check and release jobs), the CurseForge
  upload printed "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.34-forever.zip` (105 files; contents match the
  archive built from the tag). Not yet confirmed on the CurseForge file feed.

### 2026-12-19: 0.1.34 release preparation

- User confirmed the Echo timer fix in game and asked to ship 0.1.34.
- Scope since `v0.1.33`: Echo timer rounding (`636c3ac`).
- Updated the TOC, README version, `release/changelog-0.1.34.md`, and
  `release/UPLOAD-GUIDE.md`. Runtime files match `636c3ac` apart from the TOC
  version.
- `scripts/check.ps1`, including luacheck, passes on the release content.

### 2026-12-19: Echo timer rounding

- User report on 0.1.33: the Echo timer seems 1 second off from the game's own
  timer. Likely cause: it rounded up, while buff icon times round down. It now
  rounds down, so it reads 0 in its last second. The seal countdown still
  rounds up.
- Tested uncommitted on `5bba68b`. `scripts/check.ps1` passes.
- In game, 2026-12-19: the user confirmed it works.

### 2026-12-19: Pally Seal Cooldowns 0.1.33 release

- At the user's request, `main` (through `913b68b`, "Prepare Pally Seal
  Cooldowns 0.1.33 release") and then tag `v0.1.33` were pushed by name. The
  tag's release workflow passed (check and release jobs), the CurseForge
  upload printed "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.33-forever.zip` (105 files; contents match the
  archive built from the tag). Not yet confirmed on the CurseForge file feed.

### 2026-12-19: 0.1.33 release preparation

- User reported the Echo timer works in game and asked to ship the next
  release. 0.1.33 follows the 0.1.x pattern. The cases not individually
  reported are in the entry below.
- Scope since `v0.1.32`: the Echo timer (`b15f9b7`).
- Updated the TOC, README version, `release/changelog-0.1.33.md`,
  `release/UPLOAD-GUIDE.md`, and `release/curseforge-description.md`. Runtime
  files match `b15f9b7` apart from the TOC version.
- `scripts/check.ps1`, including luacheck, passes on the release content.

### 2026-12-19: Echo timer

- **Show Echo timer** (off by default) shows the seconds left on the stored
  Echoes just right of the emblem, or above the Echo border on the icon
  layouts. It uses Blizzard's own duration text, so it should stay
  right in combat.
- Tested uncommitted on base commit `02f05f0`. `scripts/check.ps1` passes.
- In game: the user reported that it works, without details (layout and client
  build not stated). Not individually confirmed: its restart on each landed
  hit, its end when Echoes expire or are unleashed, the icon layouts, **Above
  bar**, the winged crest on a narrow bar, and the setting after `/reload`.

### 2026-12-18: Pally Seal Cooldowns 0.1.32 release

- At the user's request, `main` (through `eac8037`, "Prepare Pally Seal
  Cooldowns 0.1.32 release") and then tag `v0.1.32` were pushed by name. The
  tag's release workflow passed (check and release jobs), the CurseForge
  upload printed "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.32-forever.zip` (105 files; contents match the
  archive built from the tag). Not yet confirmed on the CurseForge file feed.

### 2026-12-18: 0.1.32 release preparation

- User accepted the custom sound list in game and asked to prepare the
  release. 0.1.32 follows the 0.1.x pattern. The cases not individually
  reported are in the entry below.
- Scope since `v0.1.31`: multiple custom sounds (`cfa6f1b`).
- Updated the TOC, README version, `release/changelog-0.1.32.md`, and
  `release/UPLOAD-GUIDE.md`; `release/curseforge-description.md` was updated
  with the feature. Runtime files match `cfa6f1b` apart from the TOC version.
- CI, including luacheck, passed on `cfa6f1b`.
- Not published. Publishing is pushing `main`, then the `v0.1.32` tag.

### 2026-12-18: Multiple custom sounds

- The Sounds section lists up to 20 custom sounds, one line each: file,
  optional name, Test, and X. **Add a sound** adds a row. A file name alone
  means `Interface\MySounds`, Enter saves and plays a new file, and results
  show under the list. Removing a row moves later ones up with their alerts;
  alerts using the removed one return to their defaults. A saved custom file
  stays as the first.
- Tested as uncommitted changes on `7852c04`. No version change.
- Local: all Lua suites pass through Lupa. Docker was not running, so luacheck
  ran only in CI.
- Client link restored on request, with the client running: CurseForge had
  replaced the junction with a real 0.1.31 folder (same code as the tag, apart
  from line endings). Moved to `<workspace>/addon-deployment-backups/
  PallySealCooldowns-before-junction-7852c04-89cbbcfb-2043-4dcb-8c55-ca9af75d3b26`;
  all 105 files match by SHA-256, and files read through the junction match
  the source.
- In game, 2026-12-18: the user confirmed the custom sound list works and
  accepted it. Not individually reported: removing a middle row, the wrong
  file name message, the 20-sound limit, and settings after `/reload`.

### 2026-12-10: Pally Seal Cooldowns 0.1.31 release

- At the user's request, `main` (through `584173a`, "Prepare Pally Seal
  Cooldowns 0.1.31 release") and tag `v0.1.31` were pushed by name. CI passed
  on `main`; the tag's release workflow passed (check and release jobs), the
  CurseForge upload printed "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.31-forever.zip` (108 files, including the 16 loud
  sounds; TOC version 0.1.31). Not yet confirmed on the CurseForge file feed.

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

### 2026-12-05: Pally Seal Cooldowns 0.1.30 release

- User chose version 0.1.30 and asked to merge and release after testing the
  build. `4632626` ("Prepare Pally Seal Cooldowns 0.1.30 release") was
  fast-forwarded onto `main` and pushed; CI passed. Tag `v0.1.30` was pushed
  by name; the release workflow passed, the CurseForge upload printed
  "Success!", and the GitHub Release has
  `PallySealCooldowns-v0.1.30-forever.zip`. `dist/PallySealCooldowns-0.1.30.zip`
  was built with `git archive` from the tag (89 files).

### 2026-12-05: Accepted in game; preparing 0.1.30

- The user tested the build and asked to merge and release: "tested. lets
  merge and release new version". Not individually confirmed: whether the
  swing line reparent error is gone, and the drag fix beyond the saved
  position changing. Version 0.1.30 chosen with the user.

### 2026-12-05: Active seal box beside the seal icon emblems

- Requested: **Show active seal beside the Echoes** (`echoSealBox`, off by
  default) for the Circles and Squares emblems: a box in the other shape, 62
  design units left of the emblem's center, with the active seal's icon.
  Its unlit ring (`SquareBoxBase.tga`, `CircleBoxBase.tga`, from
  `make_echo_emblems.py`) is drawn with the unlit emblem. The native display
  fills the icon through a new `SealBox` aura slot that Blizzard binds, so it
  follows the real seal in combat; the fallback uses the tracked seal's icon.
  Regenerating with current shapely/Pillow (Docker `python:3.12-slim`) shifted
  pixels in five existing Crest and Gems TGAs, so those were restored and only
  the two new files kept. Covered in `tests/echo_test.lua`,
  `tests/native_display_test.lua`, `tests/settings_test.lua`. All checks pass in
  Docker. Not yet seen in game.

### 2026-12-05: Emblem position on the swing timer bar

- Requested: **Emblem position** now also shows for the Swing timer bar.
  **Above bar** centers the emblem with its art's lowest point 2 px above the
  frame's top, at the same size as in the middle, and gives the label the
  whole bar. **Middle of bar** is unchanged. The user's saved
  `echoPosition` is already "above", so the emblem moves up on reload.
  Covered in `tests/echo_test.lua` and `tests/settings_test.lua`. All checks
  pass in Docker. Not yet seen in game (size and gap above the wood border).

### 2026-12-05: Swing line reparent error

- In game (21:35, count 4, from a settings change): `StatusBar:SetParent():
  Reparenting disallowed as child object would inherit forbidden aspects:
  UntrustedLayoutScriptExecution` at `NativeDisplay.lua` `Apply`. Each `Apply`
  re-parented the swing line into `presentClip` (a
  `DisableUntrustedLayoutScriptsTemplate` frame) even when it was already there.
  Present since 0.1.28. Now it moves only when the parent changes, under `pcall`.
  Covered in `tests/native_display_test.lua`. All checks pass in Docker. Not yet
  confirmed in game; whether moving it back into the clip after turning "hide
  when missing" off and on is refused is unknown (if so the line stays visible
  without a seal until `/reload`).

### 2026-12-05: Echo sound count reported off

- The user's capture from 16:07 showed one fight in which the count followed
  every Echo aura change. It also showed Holy Strike casts each followed by a
  `PLAYER_SWING` about 0.2 s later, so they count as swings.
- Added: the debug log records every `PLAYER_SWING` with its type. Out of
  combat, after each player aura change and when combat ends, the count is
  checked against the readable Echo aura, corrected, and any mismatch logged
  as `echo check`. A seal is matched to its Echo by icon. Covered in
  `tests/echo_sound_test.lua`. All checks pass in Docker. Not yet tried in game.
- Second capture (16:14): the user heard the 3 Echoes sound early. The first
  Seal of Command hit after three Righteousness Echoes produced a removal-only
  `UNIT_AURA` (the unleash, nothing stored), but it was counted as Command's
  first Echo, so the sound played one hit early. The update info's lists are
  secret in combat but present or absent, so now only a change that adds or
  updates counts as a stored Echo. A removal alone plays the unleash when the
  seal differs and leaves the swing pending. Covered in `tests/echo_sound_test.lua`.
  All checks pass in Docker. Not yet tried in game.

### 2026-12-05: Dragging a scaled tracker

- Reported in game: the swing timer bar jumped away from where it was dropped.
  Cause: the drop is saved in UIParent units but `SetPoint` took it in the
  frame's scaled units, so at scale 1.1 every drop landed 10% further from the
  screen center. `ApplyPosition` now divides by the scale; covered in
  `tests/addon_events_test.lua`. All checks pass in Docker. Not yet confirmed
  in game. Saved positions shift toward the center once, by the scale's excess.

### 2026-12-05: Carried forward from 0.1.29

- Published `v0.1.29` by tag. GitHub Actions passed on `main` and the tag; the
  CurseForge upload reported success and the GitHub Release has
  `PallySealCooldowns-v0.1.29-forever.zip`. Not yet confirmed on the
  CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.29.
- The CurseForge app manages this addon on the dev client and replaced the
  junction with 0.1.28 on 2026-12-05 (history entry "Carried forward from
  0.1.28"). Expect the same for 0.1.29: check `git status` and relink after it
  updates, or stop CurseForge managing it there.
- Open: whether Holy Strike (2495) stores an Echo; it is not counted toward
  the Unsealed Wrath sounds. Check it against the native Echo emblem.
- In game, pending from 0.1.28: the items listed in its history entries with
  no later specific confirmation. For 0.1.29 the user accepted the seal icon
  emblems and the Unsealed Wrath sounds as a whole; the dropdown arrows' layout
  with long names was not reported on.

### 2026-12-05: Pally Seal Cooldowns 0.1.29 release

- User chose version 0.1.29 and asked to publish after accepting the seal icon
  emblems in game. Contents: Unsealed Wrath sounds (with the landed-hit fix),
  the new sounds, dropdown arrows, and the seal icon emblems (entries below).
- TOC, `release/changelog-0.1.29.md`, `release/UPLOAD-GUIDE.md`, README, and
  `release/curseforge-description.md` updated. The CurseForge project
  description is still pasted by hand.
- Release archive: `dist/PallySealCooldowns-0.1.29.zip`, built with
  `git archive` from tag `v0.1.29`.
- Expect the CurseForge app to replace the client junction with this release
  when it updates (see the 0.1.28 carry-forward entry); relink after.

### 2026-12-05: Seal icon Echo emblems

- Base `1f11f2e`. Two more **Echo emblem** choices for the bar layouts:
  **Seal icons (circles)** and **Seal icons (squares)**, chosen by the user
  from a mockup offering both. Three rings (art from
  `scripts/make_echo_emblems.py`: `Circles*` and `Squares*` TGAs, plus
  `IconMask.tga`) light in the seal's color like the other emblems, and each
  lit ring shows the echoed seal's icon: square icons whole, round ones
  through the mask. Icons are file IDs from the Forever spell data (each Echo
  shares its seal's icon), set once per seal's native slots, so nothing is
  read or changed in combat. Regenerating left the existing TGAs identical.
- Local checks: luacheck and all suites pass.
- In game: the user reports both emblems work and accepted them; no
  per-scenario results were given.

### 2026-12-05: Unsealed Wrath sounds

- Base `09174fa`. New `EchoSound.lua`, settings section **Unsealed Wrath**:
  **Play sound at 3 Echoes** and **Play sound when Echoes are unleashed**, both
  off by default, each with its own sound choice (defaults Holy shimmer and Radiant
  burst) and Test button, on the shared audio channel.
- Echo auras and the combat log are restricted in combat, so Echoes are counted
  from `PLAYER_SWING` (main and off hand) with the seal the tracker knows is
  active: up to 3, 15 s each (Forever data for 1311701 and the other Echo IDs).
  A swing with a different seal while Echoes are stored is the unleash. Misses
  and special attacks are not told apart, so a sound can come early or late.
- New sounds for every alert's list: four generated by
  `scripts/make_alert_sounds.py` (Radiant burst, Hammer of light, Triple strike,
  Echo release; regenerating left the existing WAVs byte-identical) and five
  game sounds by kit ID (Orb impact 97597, Power rank up 54129, War Mode on
  118563, Specialization activate 207761, Reforge 23291). Each kit has entries
  in the Forever 1.60.1 sound data; whether each plays in game is untested.
- Every dropdown in settings has `<` and `>` arrows that step through its
  list (wrapping) and preview sounds like a pick; dropdowns are 22 px
  narrower to fit them. Untested in game: layout and long names truncating.
- Fix (user report: the 3 Echoes sound sometimes played early): misses were
  counted. A swing now counts only with a player `UNIT_AURA` up to 0.75 s
  after it or 0.25 s before it, since a landed hit stores or refreshes an Echo
  and a miss changes nothing. An unrelated aura change at the same moment can
  still count a miss.
- A first version also read real Echo stacks when readable and used a 0.3 s
  window; in game the sounds then stopped playing when they should (user
  report). Likely cause: combat lookups return empty rather than secret, so it
  saw 0 Echoes; possibly also lag beyond 0.3 s. Stack reads were removed.
- Debug mode (`/psc debug on`, then `/psc debug dump`) records each counted
  hit as `echo hit seal=... count=... lag=...` and each uncounted swing as
  `echo miss`, so the lag and any missed counts can be measured.
- In game (2026-12-05, after `/reload`): user reports both sounds now play
  when they should. The saved debug log shows hits counted with 0.00-0.12 s
  lag, an uncounted swing (no aura change) before the third hit, the 3 Echoes
  sound on the third Seal of Command hit, and the unleash sound on the first
  Seal of Righteousness hit.
- Open: Holy Strike (2495) is an instant strike, not a swing, so it is not
  counted. In the log, a Holy Strike brought no aura change, suggesting it
  stores no Echo; unconfirmed. Check it against the native Echo emblem.
- The loud swoosh itself is not muted. The 3-stack sound is likely Blizzard's
  Spell Alert sound (`UI_POWER_AURA_GENERIC`, file 568016); the unleash swoosh
  is not identified.
- Local checks: luacheck and all suites pass. The 12 `Sounds/*.wav` files had
  been deleted from the working tree (not by this change) and were restored
  from `HEAD` on request before the final run.
- Committed on request without in-game results. In game: pending. Check both sounds, each toggle and choice, seal twisting,
  Echoes expiring, and settings after `/reload`. Restart the client first:
  the TOC gained a file.

### 2026-12-03: Carried forward from 0.1.28

- Published `v0.1.28` by tag. GitHub Actions passed on `main` and the tag; the
  CurseForge upload reported success and the GitHub Release was created. Not yet
  confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.28.
- The client addon folder is a junction to this repository (seen 2026-12-03).
  On 2026-12-05 at 09:32 the CurseForge app's update run installed 0.1.28 over
  it (its log shows project 1722816), leaving a plain copy. The 12
  `Sounds/*.wav` files deleted from this repository the same morning were most
  likely removed through the junction; they were restored from `HEAD`. The
  copy was moved to
  `<workspace>/addon-deployment-backups/PallySealCooldowns-curseforge-0.1.28-20261205-113819`
  and the junction recreated on request. Until CurseForge stops managing this
  addon on the dev client, every published release can replace the junction
  and delete repository files through it: check `git status` after updates.
- In game, the 0.1.28 features were accepted by the user as a whole; per-scenario
  results were not given. The detailed lists are in the history entries.
- In game, pending from the one-page settings and settings wiring entries: the
  items listed there with no later specific confirmation.
- Echoes of two seals at once draw over each other (known limitation).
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

### 2026-12-03: 0.1.28 release preparation

- User chose version 0.1.28 and, asked about the Echo border, Emblem position,
  the fixed swing line, and the active seal name (listed as untested in the
  entries below), answered that all were tested and to publish. Recorded as
  in-game acceptance and publish authorization; no per-scenario results given.
- Scope since `v0.1.27`: the entries below down to "One-page settings".
- Updated the TOC, README (including the one-page settings), changelog,
  CurseForge description, and upload guide.

### 2026-12-03: Echo emblem on bar layouts

- `Echo.lua`: crest, wax seals, or gems (off by default) on the swing and bar
  layouts, built the first time an emblem is chosen. Art is generated by
  `scripts/make_echo_emblems.py` into `Emblems/`.
- Per Echo ID, native slots show piece one with the Echo itself. Pieces two and
  three and the pulse sit on StatusBars bound with `SetApplicationBar`:
  Blizzard's `ApplyApplicationBar` ends with
  `statusBar:SetShown(applications >= minApplications)` (`forever` branch of
  wow-ui-source), so each appears from its stack count up.
- Rejected, from in-game reports: pieces drawn as font glyphs (displaced copy
  and a glowing rectangle at 2 stacks), and clips following the width of an
  invisible count (only piece one lit; art and alignment looked improved).
- Local checks pass in Docker.
- In game (2026-12-03): the StatusBar version works and looks good on the swing
  bar. On the Small icon bar the emblem overlapped the seal name.
- Added **Emblem position** for the Small icon bar: in the middle it replaces
  the seal name while a seal is active (missing-seal text still shows, without
  the unlit emblem); above keeps the name. In game: not tested.

### 2026-12-03: Echo border on icon layouts

- **Show Echo border** (off by default) on the Large and Essential icon layouts:
  a segmented border using the emblem's native sets. It surrounds the large icon
  (its thin bar moves down 3 px) and lies over the Essential icon's edge,
  glowing inward only so neighbors stay clear.
- Local checks pass in Docker.
- In game: not tested. Verify: fit on both icons and with custom icon borders;
  Essential icon size changes; neighbors uncovered; 1 to 3 stacks in combat.

### 2026-12-03: Main-hand swing line

- `SwingLine.lua`: **Show main-hand swing line** on the swing bar, off by
  default, driven by `PLAYER_SWING` (duration, type; not marked secret in the
  `forever` branch of wow-ui-source).
- In-game report (2026-12-03): a line inside the native seal button raised
  "Attempt to access forbidden object" from `SetValue`. The native line now
  belongs to the stage, or with **Hide tracker when no seal is active** to a
  clip open only while a seal is present. Retest pending.
- The unlit emblem moved to its own frame above the line.
- Local checks pass in Docker.
- In game: otherwise not tested. Verify: no errors; the line matches
  Blizzard's swing timer, also with that timer hidden; off-hand ignored; sample;
  no seal; emblem over the line; all layouts' emblems and borders still correct.

### 2026-12-03: Active seal on the swing bar

- **Show active seal instead of Seal Timer** (off by default): the native seal
  name replaces the fixed label. Local checks pass in Docker. In game: not
  tested. Verify: the name in combat and after seal changes, its font and fit
  beside an emblem, and the no-seal text.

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

### 2026-11-26: 0.1.27 release preparation

- User asked to "commit and deploy this as a new version" after testing the
  redeployed build. Recorded as release and publish authorization; specific
  in-game results were not reported (see the entry below).
- Chose patch version 0.1.27 following the 0.1.x pattern. Scope since `v0.1.26`:
  the entry below.
- Updated the TOC, README version, `release/changelog-0.1.27.md`,
  `release/curseforge-description.md`, and `release/UPLOAD-GUIDE.md`.
- The 12 bundled `Sounds/*.wav` files are deleted in the working tree but not in
  Git; they stay in the release. Local checks pass on a copy with them restored.

### 2026-11-26: Test session, fine slider controls

- Every settings slider gets < and > buttons (one step each: 1, or 0.05 for
  **Display size**) and a box to type a value, clamped and rounded to the
  slider's range and step. For font sizes and **Essential icon size**, the arrows
  jump between 0 and the smallest custom size (8 px or 16 px). Redeployed
  `Settings.lua` with this; first deployed with the two width sliders only.
- Base commit `4f8fd37`; uncommitted: `PallySealCooldowns/Settings.lua`,
  `tests/settings_test.lua`. The working tree also shows the 12 bundled
  `Sounds/*.wav` deleted (not part of this change).
- Local checks passed (luacheck, Lua and Python tests, TOC check) on a copy with
  the sounds restored from HEAD; with them deleted, the settings test fails at
  the bundled-sound check.
- The client addon folder is a real folder, not a junction. It matched HEAD
  apart from line endings. Backed up to
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-fine-width-4f8fd37-7f4a3cf5`
  (SHA-256 verified), then only `Settings.lua` was copied in.
- In game: after the redeploy the user replied "sweet" and asked to commit and
  release, without reporting specific results. Not individually confirmed:
  arrows and box line up with each slider; arrows step and stop at the range
  ends; Display size accepts a typed decimal; the snap gap jumps for font and
  icon sizes; typed values apply on Enter and clamp; Escape or clicking away
  restores the value; the controls hide with their slider on other layouts;
  values persist after `/reload`.

### 2026-11-11: Carried forward from 0.1.26

- Published `v0.1.26` by tag. GitHub Actions passed (luacheck included) and
  created the GitHub Release with `PallySealCooldowns-v0.1.26-forever.zip`. The
  upload step passed with no warning annotations, but the CurseForge file feed
  still listed 0.1.25 as newest right after the run, so the file was not
  confirmed there. 0.1.25 also showed up only later.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 or 0.1.26.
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

### 2026-11-11: 0.1.26 release preparation

- User requested a release ("push a new release") without reporting in-game
  results. Recorded as release authorization, not in-game confirmation: the
  Blizzard Cooldown Manager layout below is untested in game.
- Chose patch version 0.1.26 following the 0.1.x pattern. Scope since `v0.1.25`:
  the entry below.
- Updated the TOC, README version, `release/changelog-0.1.26.md`,
  `release/curseforge-description.md`, and `release/UPLOAD-GUIDE.md`.
- Local Lua suites pass under Lupa; luacheck runs in CI because Docker Desktop was
  not running.

### 2026-11-11: Blizzard Cooldown Manager layout (alerts only)

- New fifth layout, **Blizzard Cooldown Manager** (`/psc style blizzard`), for
  seals tracked by Blizzard's own Cooldown Manager. The addon draws nothing: the
  tracker frame is set to alpha 0, is not clickable, and ignores **Hide outside
  combat** and **Hide tracker when no seal is active**, so its update loop keeps
  polling auras. The refresh and missing-seal sounds and the **Refresh warning**
  time still apply. Settings pages hide every option for the tracker's look and
  position. Presets are not offered. A missing-seal placeholder was tried and
  removed at the user's request.
- Local tests: all Lua suites pass under Lupa. Docker Desktop was not running, so
  luacheck was not run.
- In game, pending: Blizzard's Cooldown Manager shows the seal while this addon
  shows nothing; refresh and missing-seal sounds still play on the native display
  and the estimated tracker; Refresh warning changes when the refresh sound plays;
  switching to and from the layout outside combat; settings pages list only the
  alert options.
- No version change. Uncommitted.

### 2026-11-08: Carried forward from 0.1.25

- Published `v0.1.25` by tag. GitHub Actions passed and created the GitHub Release
  with `PallySealCooldowns-v0.1.25-forever.zip`. The upload step passed with no
  skipped-upload warning, but the public CurseForge listing still showed 0.1.24
  right after the run, so the file was not confirmed there.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done yet.
- In game, with no specific result reported: dying with a seal up plays no sound.
- Known limitations from code review, not seen in game; fix only if they show up:
  - One empty lookup at combat exit, on zoning, or during a seal switch could play a
    false missing-seal alert.
  - After a `/reload` in combat, a seal lost in that fight may not warn.
  - A loss seen with the sound off can play when the sound is enabled.
  - With **Hide outside combat** on, the hidden tracker stops polling, so the
    out-of-combat sound checks run only on aura events.
- Older items with no specific later confirmation; they may be stale:
  - Command damage (spell 20424) no longer resets the seal timer: retest.
  - Sound checks: how each bundled sound sounds and its volume against game audio,
    Ready check and Alarm clock on Forever 1.60.1, and SharedMedia listing and
    playback.
  - Essential Cooldowns icon: no taint in combat, and Edit Mode follow behavior.
  - Combat cancellation and dispel: which removal signals the client provides.
    Enemy dispel remains a documented limitation.

### 2026-11-08: 0.1.25 release preparation

- User accepted the in-game results ("love it") and requested a new version. Chose
  patch version 0.1.25 following the 0.1.x pattern. Scope since `v0.1.24`: the
  entries below.
- Updated the TOC, `release/changelog-0.1.25.md`, `release/curseforge-description.md`
  (also its stale sound limitations and client folder), and `release/UPLOAD-GUIDE.md`.
- `v0.1.24` was tagged locally but never pushed, and GitHub had no releases, so this
  is the pipeline's first real upload. Which versions CurseForge already has was not
  checked.

### 2026-11-08: Swing bar size and zero time when no seal is active

- The swing bar was half the width of Blizzard's main-hand timer: 213 was the stored
  Edit Mode value, which `ConvertValueDiffFromMin` adds to the slider's 213 minimum.
  The Modern layout's default is 426 x 30 (the Classic layout's would be 333 x 21).
  Forever source 1.60.1.70862. New `swingWidth` setting, default 426, range 213–852
  like Edit Mode, shown as **Swing bar width**. **Bar width** now applies only to the
  small icon layout. Existing swing bars move to 426, including customized ones.
- New **Missing symbol** choice, **Zero time (0.0)**, in white like Blizzard's idle
  swing timer, on every layout. The default stays "!".
- Added regression tests, which failed before the changes. `scripts/check.ps1` passes.
- User reported "love it" after a checklist covering the size beside the main-hand
  timer, "0.0" with no seal, and **Swing bar width** and reset. No per-item results
  were reported.

### 2026-11-08: Essential Cooldowns icon matches Blizzard's by default

- Matched `CooldownViewerEssentialItemTemplate` from Blizzard's public UI source. The
  values were first read from retail 12.1.5.70783, then confirmed unchanged in the
  Forever branch (1.60.1.70862): overlay margins of 9/8 px at 50 px, scaling with the icon; the rounded swipe
  texture; the swipe drawn over the overlay; and `ITEM_COOLDOWN_COLOR` unreversed.
  The user first chose Blizzard's gold active-buff color, then decided against it.
  Other layouts keep their look.
- The bar, seal name, and status text below the icon now default off on this layout.
  New `cdmShowBar`, `cdmShowName`, and `cdmShowStatus` hold its choices, so existing
  Essential users lose those extras until they re-enable them, and other layouts'
  settings are unchanged. Choosing a layout now refreshes the settings checkboxes.
- Kept on purpose: the missing-seal state (placeholder icon, warning-colored overlay,
  "!", combat alert), which Blizzard's icons have no equivalent for; the countdown
  turning the warning color at the refresh threshold; and the saved border and font
  choices.
- **Gap from bar** now defaults to 1 px, Blizzard's default icon spacing in that
  source (`iconPadding` 5, offset -4). A saved 2 px, the old default, updates to 1 px
  once, chosen by the user.
- User reported that reset does not work for all layouts. It reset only position and
  scale, which the Essential icon ignores or compensates for, and never bar width.
  **Reset position and size** and `/psc reset` now also restore the current layout's
  bar width, or the Essential icon's size, snap position, and gap.
- Added regression tests, which failed before the changes. `scripts/check.ps1`
  passes. Mock tests cannot show how it looks.
- User reported "i like it hkow it is" after a checklist covering the icon beside the
  bar's icons, the swipe, nothing below the icon, reset on each layout, and other
  layouts unchanged. No per-item results were reported.

### 2026-11-08: no missing-seal sound on death

- On the native display, the missing-seal sound now stays silent when a seal is
  lost to death, and after resurrection until a seal has been active again. Added a
  regression test, which failed before the fix. `scripts/check.ps1` passes.
- CI now installs `python3` explicitly, matching `scripts/check.ps1`.
- From a code review, not seen in game and deliberately not fixed. Fix one only if
  it shows up in play:
  - One empty lookup at combat exit, on zoning, or during a seal switch could play a
    false alert. A one-second confirmation handled this in a discarded build.
  - After a `/reload` in combat, a seal lost in that fight may not warn.
  - A loss seen with the sound off can play when the sound is enabled.
  - With **Hide outside combat** on, the hidden tracker stops polling, so the
    out-of-combat sound checks run only on aura events.
- In game pending: dying with a seal up plays no sound. The check relies on the game
  reporting death by the time the seal's removal is seen. Committed at the user's
  request before this in-game result. No version change.

### 2026-11-08: missing-seal sound on the native display

- Fixed: with the native display and default settings, the missing-seal sound
  never played automatically. `Render` checks it only outside combat, while
  `missingCombatOnly` (default on) requires combat.
- The native display now ignores that option and hides its checkbox. The saved
  value is kept, and the older tracker still honors it. The sound plays once after
  a seal ends outside combat, or after combat for one lost during combat. Login
  and `/reload` without a seal stay quiet until a seal has been active, including
  for players who had already unchecked the box.
- Added regression tests; the sound test failed on the old code. `scripts/check.ps1`
  passes with the fix. The new settings hint text has no test.
- User reported after the in-game checklist: "I think everything checks out". The
  checklist covered the sound after a seal expires outside combat and after combat;
  no sound at login, `/reload`, or in combat; no false alert on loading screens;
  and the checkbox hidden on the Alerts page. No per-item results were reported.
- At release, update `release/curseforge-description.md`, whose sound limitations
  text predates this. No version change.

### 2026-11-08: README corrections

- Corrected the README's icon size, warning color, bar size, test command, and
  missing-seal sound descriptions. No runtime or version change.

### 2026-11-08: Development log trimmed to open work

- Moved entries through the 0.1.24 release, unchanged, to
  `docs/development-history.md`, and added `docs` to the `.pkgmeta` ignore list.
  No runtime changes, version change, or in-game testing needed.
- Carried forward from the history: the log shows these as pending, with no
  specific later confirmation found. Release acceptance may have covered some, so
  they may be stale. Not a complete list; search the history for "pending".
  - Command damage (spell 20424) no longer resets the seal timer: retest.
  - Sound checks: how each bundled sound sounds and its volume against game audio,
    Ready check and Alarm clock on Forever 1.60.1, and SharedMedia listing and
    playback.
  - Essential Cooldowns icon: no taint in combat, and Edit Mode follow behavior.
  - Combat cancellation and dispel: which removal signals the client provides.
    Enemy dispel remains a documented limitation.

### 2026-11-08: Local check script and linked in-game testing

- Added `scripts/check.sh`, now called by CI, and `scripts/check.ps1`, which runs
  it in Docker. Added `.gitattributes` and `.vscode/extensions.json`. The
  in-game process now uses a junction instead of copied deployments.
- `scripts/check.ps1` passes locally. In throwaway copies, a lint typo, a failing
  test, and a missing TOC file each stop it with a non-zero exit at the expected
  stage. A `release.sh -d` dry run produced a ZIP with one `PallySealCooldowns`
  folder and no development files.
- The updated workflow has not run on GitHub yet. No runtime changes, version
  change, or in-game testing needed.
- Junction created 2026-11-08 with the client closed, on base commit `4ae7613` plus
  the uncommitted changes in `git status`. The client addon folder now points to
  this repository's `PallySealCooldowns` folder. All 23 files read through the link
  match the source by SHA-256, and the 23-file backup matches the original by
  SHA-256. Backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-junction-4ae7613-4bd0a701-e503-47cc-8727-98de09db86f7`.
- User reported "I think everything checks out" after a checklist that included
  the addon loading through the link and an edit appearing after `/reload`.

### 2026-11-08: CI and release pipeline

- Added `.github/workflows/ci-release.yml`, `.pkgmeta`, and `.luacheckrc`. Pushes
  and pull requests run luacheck, the Lua and Python tests, and the TOC check.
  Pushing a `v*` tag also packages with `BigWigsMods/packager`.
- The TOC keeps its literal version, not `@project-version@`, so test deployments
  still show the last released version.
- Tested in an Ubuntu 24.04 container: the check steps and `release.sh -d` pass,
  and the failure cases (Lua test, lint typo, missing TOC file, tag mismatch,
  missing changelog) each stop the job. The ZIP matches the addon folder apart
  from CRLF line endings added by the packager.
- User reported the push and tag workflows passing on GitHub Actions in a
  private test repo, from a commit without the project ID so that no upload was
  possible. A real CurseForge upload is still unverified.
- Added `X-Curse-Project-ID` to the TOC; `CF_API_TOKEN` is a repository secret. No
  runtime changes, version change, or in-game testing needed.

### 2026-11-07: 0.1.24 release preparation

- User accepted the in-game results ("looks great") for the Essential-only
  snapping deployment, which contains all work below, and requested a
  release. Chose patch version 0.1.24 with the user, following the
  0.1.21–0.1.23 precedent.
- Scope since `v0.1.23`: the Swing timer bar layout built on Blizzard's swing
  timer atlases with the fixed "Seal Timer" label and tenths countdown;
  layout-aware settings; swing-safe presets; snapping only for the Essential
  Cooldowns icon with the snap checkbox removed (entries below).
- Updated the TOC, README, `release/changelog-0.1.24.md` (new),
  `release/curseforge-description.md` (four layouts, Essential-only
  snapping, presets, `/psc style swing`), and `release/UPLOAD-GUIDE.md`. Also
  repaired a non-UTF-8 byte in the upload guide's source/issues separator.
- Runtime files match the accepted test build (`diff -r` shows only the TOC
  version line).
- Ten Lua 5.1 suites (Lupa) and three Python exporter tests passed; TOC files
  present; `git diff --check` clean.
- Release archive: `dist/PallySealCooldowns-0.1.24.zip`, built with
  `git archive` from tag `v0.1.24`. Public upload is a separate step; the
  commit, tag, and archive are local.

### 2026-11-07: test deployment of Essential-only snapping

- Base commit `c0703df` plus uncommitted `Appearance.lua`,
  `CooldownManager.lua`, `NativeDisplay.lua`, `PallySealCooldowns.lua`, and
  `Settings.lua` (everything in the entries below). Supersedes the
  layout-aware settings deployment.
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup of the previous test build:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-b54ccea3-382b-4865-9d85-4ab1a2572b6d`;
  all 23 files matched by SHA-256. All 23 deployed files match the source by
  SHA-256, with no extra files. TOC version unchanged (0.1.23); no archive.
- In-game checklist: `/reload`; Essential icon attaches to the bar and
  follows it in Edit Mode, with Snap position and Gap from bar under its
  options; the other three layouts show no snap options, stay at their saved
  position, drag when unlocked, and never print the bar-not-found message;
  `/psc status`; no snap checkbox anywhere.
- In-game acceptance pending.

### 2026-11-07: snapping is the Essential Cooldowns icon's behavior

- User decided only the Essential Cooldowns icon should snap, and that
  snapping should not be a setting. Supersedes the swing-only snap change
  below. `SnapToCooldownViewer` now snaps exactly when the layout is
  `essential`; the Snap to Essential Cooldowns bar checkbox is removed and
  `NormalizeCooldownManager` drops the saved `snapToCDM` value. Snap
  position, Gap from bar, and the placement note now sit under Essential
  icon size and show only for that layout. The bar-not-found warning and
  `/psc status` snap state apply only to the Essential icon.
- Behavior change for existing users: a Large icon or Small icon with timer
  bar tracker that was snapped now uses its saved free position; an
  Essential icon that was not snapped now attaches to the bar.
- Ten Lua 5.1 suites (Lupa) passed with updated cooldown manager, addon
  event, and settings tests; `git diff --check` clean. Not deployed;
  in-game check pending. `release/curseforge-description.md` still
  describes snapping as an option and is updated at release.

### 2026-11-07: no Essential Cooldowns snapping for the Swing timer bar

- User asked that snapping not be an option for the swing bar. The snap
  heading, checkbox, position, gap, and hint are hidden on that layout,
  and `SnapToCooldownViewer` returns false for it, so a saved snap setting
  neither anchors the bar nor prints the "bar not found" warning; the bar
  stays free and draggable. `/psc status` omits the snap state there.
  Switching to another layout snaps again with the saved setting.
- Ten Lua 5.1 suites (Lupa) passed, with new coverage in the cooldown
  manager, addon event, and settings tests; `git diff --check` clean.
  Not deployed; in-game check pending.

### 2026-11-07: test deployment of layout-aware settings and presets

- Base commit `c0703df` plus uncommitted `Appearance.lua`, `NativeDisplay.lua`,
  `PallySealCooldowns.lua`, and `Settings.lua` (everything in the entries
  below). Supersedes the "Seal Timer" label deployment.
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup of the previous test build:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-1c5ba2f9-9fba-433b-b24d-fd91aa1e8cd1`;
  all 23 files matched by SHA-256. All 23 deployed files match the source by
  SHA-256, with no extra files. TOC version unchanged (0.1.23); no archive.
- In-game checklist: `/reload`; in both the `/psc` window and Options >
  AddOns, switch each layout and confirm only its options show with no gaps
  or overlaps; the Layout heading names the layout; toggling Show duration
  bar under icon and Border None hide their dependent options at once; on
  the swing bar, presets keep Blizzard's fill and frame and Classic Gold and
  Paladin Pink are hidden; settings persist after `/reload`.
- In-game acceptance pending.

### 2026-11-07: layout-aware settings and presets

- User asked that settings show only what applies to the chosen layout,
  and that presets be cleaned up. Settings rows now register with an
  optional condition; `panel:Relayout()` (after every change and on
  Synchronize) hides rows that do not apply and moves later rows up.
- Hidden by layout: Show seal name (swing); Show duration bar under icon
  (bar, swing); Essential icon size (all but Essential); Bar width (icon,
  Essential); Bar texture and Bar counts down (icon layouts with the icon
  bar off); Placeholder icon (swing); Border color (swing, or Border None);
  Custom border thickness (swing, Border None, or default border). The
  Layout page heading names the chosen layout; the name font slider reads
  "Label font size" on the swing bar.
- Presets: on the swing bar they keep `statusbar`, `border`, `borderColor`,
  and `borderSize`, so Blizzard's fill and frame survive (Minimal, High
  Contrast, Paladin Pink, and Clean Text used to switch the fill to flat
  gold). Classic Gold and Paladin Pink are hidden there.
- Ten Lua 5.1 suites (Lupa) passed, with new coverage in the settings and
  appearance tests; `git diff --check` clean. Not deployed; in-game check
  pending (both the standalone window and Blizzard Settings pages).

### 2026-11-07: "Seal Timer" label visibility fix and test deployment

- User reported the label still missing (with `/fstack` showing the overlay
  frame on top). Actual cause, from the client's saved variables: Show seal
  name and Show missing-seal text were both off, and the label followed those
  options. The previous entry's native-binding theory was not the cause (the
  separate font string is kept). "Seal Timer" is now a fixed title in the
  swing layout, shown regardless of those options, like Blizzard's "Main
  Hand"; the label shadow follows it. Other layouts unchanged.
- Ten Lua 5.1 suites (Lupa) passed, with regressions for both options off in
  the native display and addon event tests; `git diff --check` clean.
- Deployed on base commit `c0703df` plus uncommitted `Appearance.lua`,
  `NativeDisplay.lua`, `PallySealCooldowns.lua`, and `Settings.lua`. Backup of
  the previous test build:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-6eb7d61c-8f95-4cac-9f46-677d9cf15fcd`;
  all 23 files matched by SHA-256. All 23 deployed files match the source by
  SHA-256, with no extra files. TOC version unchanged (0.1.23); no archive.
- In-game checklist: `/reload`; "Seal Timer" shows with and without a seal
  while Show seal name is off; other layouts still hide the seal name.
- In-game acceptance pending.

### 2026-11-07: fix and test deployment for the missing "Seal Timer" label

- User reported in game that the "Seal Timer" text did not appear. Likely
  cause: the label was written into the font string the native button binds
  for the spell name, which the native button clears after the binding is
  removed. The swing layout now uses its own font string (`view.label`) that
  is never natively bound; the bound name string is hidden in this layout.
  Not confirmed in game which state (with or without a seal) was affected.
- Ten Lua 5.1 suites (Lupa) passed; `git diff --check` clean.
- Deployed `NativeDisplay.lua` change on top of the previous build (base
  commit `c0703df` plus uncommitted `Appearance.lua`, `NativeDisplay.lua`,
  `PallySealCooldowns.lua`, and `Settings.lua`). Backup of the previous test
  build:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-debf760c-dbc3-410c-9a71-e76b70ee419a`;
  all 23 files matched by SHA-256. All 23 deployed files match the source by
  SHA-256, with no extra files. TOC version unchanged (0.1.23); no archive.
- In-game checklist: `/reload`; "Seal Timer" shows with a seal, after a seal
  switch, and with no seal; Show seal name hides it; other layouts show the
  seal name.
- In-game acceptance pending.

### 2026-11-07: test deployment of the "Seal Timer" label

- User reported the atlas-based Swing timer bar "looks good" in game and
  asked for "Seal Timer" on the left of the bar. The swing layout now shows
  the fixed label "Seal Timer" (like Blizzard's "Main Hand") instead of the
  seal name, in every state; the native seal-name binding is cleared for this
  layout. Show seal name still toggles the label. Other layouts unchanged.
- Ten Lua 5.1 suites (Lupa) passed, with label coverage in the native display
  and addon event tests; `git diff --check` clean.
- Base commit `c0703df` plus uncommitted `Appearance.lua`, `NativeDisplay.lua`,
  `PallySealCooldowns.lua`, and `Settings.lua`. Supersedes the atlas-based
  test deployment below.
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup (the atlas-based test build):
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-e9ff03bf-f149-41e7-9947-f452bf2be28e`;
  all 23 files matched by SHA-256.
- All 23 deployed files match the source by SHA-256, with no extra files.
  Saved variables and other addons untouched; TOC version unchanged
  (0.1.23); no archive built.
- In-game checklist: `/reload`; the bar reads "Seal Timer" with a seal, after
  a seal switch, and with no seal; other layouts still show the seal name.
- In-game acceptance pending.

### 2026-11-07: test deployment of the atlas-based Swing timer bar

- Base commit `c0703df` plus uncommitted `Appearance.lua`, `NativeDisplay.lua`,
  `PallySealCooldowns.lua`, and `Settings.lua`. Supersedes the drawn-frame
  test deployment earlier today.
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup (the drawn-frame test build):
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-382f20af-ff36-467c-a4a8-571869ae716b`;
  all 23 files matched by SHA-256.
- All 23 deployed files match the source by SHA-256, with no extra files.
  Saved variables and other addons untouched; TOC version unchanged
  (0.1.23); no archive built.
- In-game checklist: `/reload`; with Swing timer bar chosen, compare side by
  side with Blizzard's main-hand bar (frame, background, fill color, pip at
  the fill edge, label shadow, font, 213 x 30 size); tenths countdown on the
  native display; warning color at the refresh threshold; no pip and the
  glow/bounce when no seal is active in combat; Bar texture and Border None
  options; switching to and from the other layouts; persists after `/reload`.
- In-game acceptance pending.

### 2026-11-07: test deployment of the Swing timer bar layout

- Base commit `c0703df` plus uncommitted `Appearance.lua`, `NativeDisplay.lua`,
  `PallySealCooldowns.lua`, and `Settings.lua` (tests and docs are not shipped).
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup (the 0.1.23 release build):
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-c0703df-uncommitted-f47abfbb-a755-409b-83bc-18fc292b3163`;
  all 23 files matched by SHA-256.
- All 23 deployed files match the source by SHA-256, with no extra files.
  Saved variables and other addons untouched; TOC version unchanged
  (0.1.23); no archive built.
- In-game checklist: `/reload`; pick Swing timer bar from the Layout
  dropdown and with `/psc style swing`; compare with the built-in swing
  timer; countdown shows tenths (`12.3`) on the native display; fill and
  warning color at the refresh threshold; missing state, glow, and bounce
  in combat; Border None removes the frame; Bar width, texture, and
  countdown options; switching back to the other three layouts restores
  their icons; choice persists after `/reload`.
- In-game acceptance pending.
- Superseded in source: this build used the drawn bronze frame. The layout
  was then rebuilt on Blizzard's swing timer atlases (entry below), which is
  not yet deployed.

### 2026-11-07: Swing timer bar layout

- New fourth layout, **Swing timer bar** (`/psc style swing`), matching
  Forever's built-in main-hand swing timer (`SwingTimerMainHandFrame`, found
  with `/fstack`). Its art and geometry follow `Blizzard_SwingTimer.xml` in
  the public UI source mirror (Gethe/wow-ui-source, `forever` branch): atlases
  `ui-swingtimerbar-background`, `-frame`, `-filling-mainhand`, `-pip`, and
  `-textshadow-left` (171 px); bar inset 5/4 px; `GameFontHighlightSmall`
  labels 10 px inside; tenths countdown. Only atlas names and layout values
  are reused; Blizzard's template is not inherited, so no Edit Mode or swing
  event code runs. Size is 30 px tall and Bar width + 25 (213 at the default,
  Blizzard's minimum width).
- The atlas fill keeps its own color (white vertex) until the refresh
  warning; a chosen Bar texture replaces it with the gold fill. The pip
  follows the fill's edge and hides without a seal. Border None removes the
  frame. Clients without the atlases fall back to a drawn bronze frame.
- Works for the native display and the estimated tracker. The native icon
  and swipe stay bound but use alpha 0; the missing-seal glow surrounds the
  whole bar. Settings Layout page lists it and shares the bar width,
  texture, and countdown options with it.
- Ten Lua 5.1 suites (Lupa) passed with new coverage in the native display
  (atlases, size, pip, fill, fallback frame), addon event, appearance, and
  settings tests; `git diff --check` clean.
- Pending in game: the look against the real swing timer, the pip position,
  that the native `%.1f` countdown renders, warning colors, missing state
  and glow, and switching layouts in and out.
- Not deployed; no version change.

### 2026-11-07: public repository preparation

- Added the MIT `LICENSE`; README, upload guide, and `NOTICE.md` now name it.
  The rank data keeps its CC BY 4.0 attribution.
- Rewrote the unpublished Git history before the first push: commit and tag
  emails now use the GitHub noreply address, and local paths in this file
  were replaced with `<workspace>/` in every commit. File contents otherwise
  match, and the shipped addon folder is identical at every release tag. A
  stray local undo-checkpoint ref from another tool was removed. Backup
  bundles of the old history are kept outside the repository.
- Commit IDs changed, so IDs in older entries refer to the old history. Old to
  new: 2229e14 → 38c85a9 (v0.1.22), a79034f → 4ae62e5 (v0.1.21),
  d66b956 → 03c54a8 (v0.1.20), a1ec025 → eafb044, 5db969d → 5cebbf7,
  ac7301a → 8c9e3fc, db8616c → 141b0b2, 0de4553 → a6d055b,
  9b731b2 → 14c92b1, cd6db65 → b7fc7a2, 88475ea → 5cf4a44,
  63620a5 → e38c97f, 80a1059 → da8d40c, b69846d → 90a4466,
  244e5a4 → a6107f5, 5788153 → d22d9df, 19024ad → f976594,
  43cbefc → 04b82ce, bc87432 → 018722a, 507c2c1 → 92854ac,
  e40ea62 → 88c5045 (v0.1.23).
- `AGENTS.md` now forbids personal paths and identifiers in committed files.
- No runtime code change; `NOTICE.md` wording changes in the next release.

### 2026-11-07: 0.1.23 release preparation

- User requested release packaging. Assigned next patch version 0.1.23,
  following the 0.1.22 precedent. No in-game results were reported for the
  test deployment before the request, so the request is recorded as release
  authorization, not as test confirmation.
- Scope since `v0.1.22`: more alert sounds (ten generated sounds, cat meow,
  Ready check, Alarm clock, SharedMedia sounds), dropdown menus for all
  settings choices, and the code review fixes (entries below).
- Updated the TOC, README, `release/changelog-0.1.23.md` (new),
  `release/curseforge-description.md` (sound features), and
  `release/UPLOAD-GUIDE.md`.
- Runtime files match the build deployed to `_forever_` earlier today
  (`diff -r` shows only the TOC version line).
- Ten Lua 5.1 suites (Lupa) and three Python exporter tests passed; TOC files
  present; `git diff --check` clean.
- Release archive: `dist/PallySealCooldowns-0.1.23.zip`, built with
  `git archive` from tag `v0.1.23`. Public upload is a separate step; the
  commit, tag, and archive are local.

### 2026-11-07: test deployment of dropdowns, ten new sounds, and review fixes

- Base commit `2229e14` plus uncommitted `Appearance.lua`, `Settings.lua`,
  `PallySealCooldowns.lua`, and new sounds `CatMeow.wav`, `BrightBell.wav`,
  `DoubleChime.wav`, `RisingArpeggio.wav`, `HolyShimmer.wav`, `SoftGong.wav`,
  `HarpPluck.wav`, `WoodBlock.wav`, `BubblePop.wav`, `GlassPing.wav`,
  `UrgentBeeps.wav` (tests, docs, and scripts are not shipped). Supersedes the
  earlier sound-options test deployment today.
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup (the earlier test deployment):
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-2229e14-uncommitted-a74fc2d9-c494-4b56-a03f-f313c792f02e`;
  all 13 files matched by SHA-256.
- All 23 deployed files match the source by SHA-256. Saved variables and other
  addons untouched; TOC version unchanged (0.1.22); no archive built.
- In-game checklist: fully restart the client (new sound files); every choice
  on Layout, Alerts, and Appearance is a dropdown that lines up with its label
  and opens above the window, both from `/psc` and inside Blizzard Settings;
  picking a sound plays it once; each of the 17 built-in sounds plays and is a
  reasonable volume; Ready check and Alarm clock exist on this client (else
  refresh falls back to the chime); SharedMedia sounds appear and scroll, with
  no "None"; choices persist after `/reload`; the Appearance hint no longer
  mentions left/right click.
- In-game acceptance pending.

### 2026-11-07: code review fixes for sounds and dropdowns

- Cycling buttons (clients without the dropdown template) no longer play a
  preview on every click; only picking a sound from a dropdown previews it.
- A sound that cannot play (removed SharedMedia sound, sound kit missing from
  the client, failed file) now falls back to that alert's own default: gentle
  chime for refresh, raid warning for missing seal. Previously every failure
  played raid warning. Defaults live in `addon.SoundDefaults`, which reload
  repair also uses.
- SharedMedia's silent "None" sound is rejected as a saved choice and repaired
  to the default on reload, so an alert cannot be silently disabled.
- Sound lists reuse `addon.MediaChoices`/`addon.MediaPath` from
  `Appearance.lua` instead of a second copy of the SharedMedia lookup.
- Both sound generators write next to the addon regardless of the current
  directory; regenerating from `scripts/` produced byte-identical WAVs.
- Skipped review items: regenerating all dropdown menus on page show (cheap,
  page-show only) and restructuring the sound list literal (style only).
- Ten Lua 5.1 suites pass with new regression checks for each fix. Not
  deployed. No version change.

### 2026-11-07: ten more bundled alert sounds

- User asked for a variety of chimes for the community. Added Double chime,
  Bright bell, Glass ping, Rising arpeggio, Holy shimmer, Harp pluck, Soft
  gong, Wood block, Bubble pop, and Urgent beeps, listed right after Gentle
  chime in both sound dropdowns.
- All ten are synthesized from scratch by `scripts/make_alert_sounds.py`
  (stdlib only, seeded randomness, reproducible), 0.35-1.8 s mono 16-bit
  44.1 kHz WAV, about 800 KB together. Levels are normalized to a common RMS
  (about -19 dBFS) between the gentle chime and the cat meow, peak capped at
  about -4.4 dBFS.
- New test checks that every bundled sound file exists in the addon, has a
  RIFF header, and that sound keys and labels are unique; reload test covers
  two new keys. Ten Lua 5.1 suites pass.
- In game pending: how each sound actually sounds and its volume relative to
  game audio. Not deployed. No version change.

### 2026-11-07: dropdown menus for settings choices

- User found left/right-click cycling awkward. All 14 choice selectors
  (layout, textures, snap side, sounds, channel, missing-seal options, font,
  outline, border, colors) are now Blizzard dropdowns
  (`WowStyle1DropdownTemplate` with `SetupMenu`/`CreateRadio`), the same API
  Questie and Bagnon use on the installed Forever client. Label on the left,
  dropdown on the right, same row positions.
- Choosing a refresh or missing sound plays it once. Long lists (SharedMedia)
  scroll. A saved but unavailable media choice shows "<name> (unavailable)".
- If `DoesTemplateExist` reports no template, the old cycling buttons are kept
  (and the Appearance hint still mentions left/right click).
- Ten Lua 5.1 suites pass, with new tests for the dropdown path (choices,
  selected mark, sound previews, silent non-sound choices, unavailable media,
  no write on refresh) alongside the unchanged fallback tests.
- In game pending: dropdown appearance and alignment on each page, menus
  opening above the settings window both standalone and inside Blizzard
  Settings, sound preview on choose, and scrolling with many SharedMedia sounds.
- Not deployed yet (the earlier sound-options deployment does not include this).
  No version change.

### 2026-11-07: test deployment of more alert sounds

- Base commit `2229e14` plus uncommitted `PallySealCooldowns/Settings.lua`,
  `PallySealCooldowns/PallySealCooldowns.lua`, and new
  `PallySealCooldowns/Sounds/CatMeow.wav` (tests, docs, and the generator
  script are not shipped).
- Target: `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
- Backup: `<workspace>/addon-deployment-backups/PallySealCooldowns-before-2229e14-uncommitted-d1b29095-9a5e-4563-9638-22428bcd427b`;
  all 12 files matched the prior install by SHA-256.
- All 13 deployed files match the source by SHA-256. Saved variables and other
  addons untouched; TOC version unchanged (0.1.22); no archive built.
- In-game checklist: `/reload`; on the Alerts page cycle **Refresh sound** and
  **Missing sound** through Ready check, Alarm clock, and Cat meow and use the
  Test buttons on each audio channel; judge the meow's volume against the
  chime; with a SharedMedia sound pack installed, confirm its sounds appear after
  the built-ins (no "None") and play; `/reload` and confirm choices persist;
  confirm the longer hint fits on the Alerts page.
- In-game acceptance pending.

### 2026-11-07: more alert sounds (community request)

- Community feedback asked for more sound options, such as a cat meow. Both
  sound selectors now offer **Ready check**, **Alarm clock**, and a bundled
  **Cat meow**, followed by any installed SharedMedia sounds (same pattern as
  fonts and textures; LSM's "None" entry is skipped).
- `Sounds/CatMeow.wav` is synthesized from scratch by
  `scripts/make_cat_meow.py` (no third-party recording), 0.72 s mono 16-bit
  44.1 kHz, peak about -9 dBFS. Windows playback succeeded.
- Saved SharedMedia choices survive reloads even before the media pack
  registers; empty or non-string choices are repaired to defaults. A missing
  SharedMedia sound or a sound kit absent from the client falls back to raid
  warning. Alerts page height grew for the longer hint.
- Ten Lua 5.1 suites (Lupa) pass, including new settings and reload
  regression checks; TOC files present; `git diff --check` clean.
- In game pending: the cat meow's sound and volume, the Ready check and Alarm
  clock sounds on Forever 1.60.1, and SharedMedia sound listing and playback.
- Not deployed. No version change.

### 2026-11-06: 0.1.22 release preparation

- User requested a new release version. Assigned next patch version 0.1.22.
  Updated the TOC, README, changelog, and upload guide together. The
  CurseForge description needed no change.
- Scope since `v0.1.21`: plain countdown numbers (entry below).
- Runtime Lua matches the build deployed to `_forever_` earlier today
  (`diff -r` shows only the TOC version line). No in-game results were reported
  before the release request, so the request is recorded as release
  authorization, not as test confirmation.
- Ten Lua 5.1 suites (Lupa) and three Python exporter tests passed.
- Release archive: `dist/PallySealCooldowns-0.1.22.zip`, built with
  `git archive` from tag `v0.1.22`. Public upload is a separate step; the
  commit, tag, and archive are local.

### 2026-11-06: plain countdown numbers

- The native countdown's default format appends a unit ("12s"). The countdown
  is now bound with a `C_StringUtil.CreateNumericRuleFormatter` formatter
  (`%d` rounded up, `%d:%02d` from 60 seconds), the same API ForeverAuras and
  BetterBlizzPlates use on this client. If the client rejects the
  formatter, the default binding is kept. The "REFRESH SEAL" text binding is
  unchanged. The estimated (non-native) display already showed bare numbers.
- All ten suites pass, with new coverage for the bound formatter, its rules,
  and the fallback. The TOC remains 0.1.21.
- 2026-11-06: deployed base commit `a79034f` (`v0.1.21`) plus uncommitted
  `PallySealCooldowns/NativeDisplay.lua` (with `tests/native_display_test.lua` and
  `DEVELOPMENT.md` changed but not shipped) to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
  Verified by `diff -r`. Backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-forever-before-plain-countdown-on-a79034f-20261106190813`.
  Client build not recorded. No in-game testing performed yet.

### 2026-11-06: 0.1.21 release preparation

- User requested release packaging. Assigned next patch version 0.1.21,
  following the 0.1.x pattern; the user declined a version question and asked
  to package. Updated the TOC, README, changelog, CurseForge description, and
  upload guide together.
- Scope since `v0.1.20`: Essential Cooldowns icon layout and snapping, hideable
  icon bar, missing-seal options, warning color, and the five-page settings
  layout (entries below).
- Runtime Lua matches the build deployed to `_forever_` earlier today
  (`diff -r` shows only the TOC version line). No in-game results were reported
  before the release request. As with 0.1.20, the request is recorded as
  release authorization, not as test confirmation. All in-game checks listed
  below remain unconfirmed.
- Ten Lua 5.1 suites (Lupa) and three Python exporter tests passed.
- Release archive: `dist/PallySealCooldowns-0.1.21.zip`, built with
  `git archive` from tag `v0.1.21`. Public upload is a separate step; no remote
  is configured, so the commit, tag, and archive are local.

### 2026-11-06: Essential Cooldowns style and snapping

- New `CooldownManager.lua` with saved, default-off settings: `cdmStyle`
  (match Essential icon style), `cdmIconSize` (0 follows Blizzard, else 16–80),
  `snapToCDM`, `snapSide` (right/left/top/bottom), and `snapGap` (0–20).
- Snapping anchors the tracker frame to `EssentialCooldownViewer` (name
  confirmed in the installed ForeverAuras source for this client). It never
  calls the viewer's methods, since that taints Blizzard's refresh path. Relayouts
  are observed with a `hooksecurefunc` post-hook on `RefreshLayout` and
  re-applied only when the matched size changes. `ADDON_LOADED` for
  `Blizzard_CooldownViewer`, `EDIT_MODE_LAYOUTS_UPDATED`, and
  `COOLDOWN_VIEWER_DATA_LOADED` also re-apply the anchor.
- The matched size is read from an active Essential icon's width and effective
  scale with secret-value and error guards. It falls back to the last readable
  size, then to 50 px. Native widget geometry is still never read.
- All ten Lua 5.1 suites pass through Lupa. The new `cooldown_manager_test.lua`
  covers normalization, anchors on every side, gap scaling, size reading,
  secret geometry, and the single hook. The other suites add matched-style
  native sizing and masking, settings controls, and snap and fallback behavior
  with drag blocking.
- Pending in-game: whether the Essential icon geometry is readable on Forever,
  whether the mask and overlay outsets look like Blizzard's icons, whether
  anchoring to the viewer avoids taint during combat, and Edit Mode follow
  behavior.
- 2026-11-06: deployed base commit `d66b956` plus uncommitted changes to
  `NativeDisplay.lua`, `PallySealCooldowns.lua`, `PallySealCooldowns.toc`,
  `Settings.lua`, and new `CooldownManager.lua` to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
  The tests, `README.md`, and `DEVELOPMENT.md` also changed but are not shipped.
  The installed folder matched the source by `diff -r` after copying. Backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-forever-before-cdm-snap-on-d66b956-20261106183124`.
  Client build not recorded. No in-game testing performed yet.
- Added saved **Show duration bar under icon (icon layout)** appearance checkbox
  (`showIconBar`, on by default). When off, the thin icon-layout bar is hidden
  with alpha 0 so it stays bound to the native timer. The bar layout always shows
  its bar. All ten suites pass. Redeployed on top of `d66b956` with the same
  uncommitted file set and verified by `diff -r`. Backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-forever-before-iconbar-toggle-on-d66b956-20261106183839`.
  Pending in-game: confirm the native bar stays hidden while the timer runs.
- Settings reorganized into five pages: General, Layout, Alerts (was "Alerts &
  sounds"), Appearance, and Presets. Tabs are narrower to fit the standalone
  window. The bar checkbox and the Essential style checkbox became one
  `displayStyle` selector with `icon`, `bar`, and `essential` values. A saved
  test-build `cdmStyle = true` migrates to `essential`. Layout-specific options
  are grouped under headings on the Layout page.
- New missing-seal options, normalized by `addon.NormalizeDisplayOptions` and
  kept out of presets: `missingAlert` (both/glow/bounce/none),
  `hideWhenMissing`, `showMissingText`, `missingSymbol` (bang/none), and
  `missingIcon`. New `warningColor` appearance option (presets reset it to red).
  It drives warning borders, countdown and status curves, and the missing
  symbol. The default red border shifts slightly from (1, 0.3, 0.15) to match
  the text red (1, 0.35, 0.2).
- Native hide-when-missing sets alpha 0 on the missing clip's frame, so the
  native presence gate is unchanged. Native `Apply` resets the combat alert, so
  a changed alert choice takes effect on the next update.
- All ten suites pass, with new coverage for normalization and migration, alert
  parts on both displays, native and legacy hiding, the missing-text split, the
  symbol, icon, and color bindings, and the five-page settings structure.
- 2026-11-06: deployed base commit `d66b956` plus uncommitted changes to
  `Appearance.lua`, `CooldownManager.lua` (new), `NativeDisplay.lua`,
  `PallySealCooldowns.lua`, `PallySealCooldowns.toc`, and `Settings.lua` to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
  The tests, `README.md`, and `DEVELOPMENT.md` also changed but are not shipped.
  Verified by `diff -r`. Backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-forever-before-layout-missing-options-on-d66b956-20261106185520`.
  Client build not recorded. No in-game testing performed yet.

### 2026-11-05: 0.1.20 release preparation

- User requested a release with a changelog and updated CurseForge description.
  Assigned next patch version 0.1.20; updated the TOC, changelog, README,
  project description, and upload guide together.
- Scope since `v0.1.19`: combat refresh sounds from cast timers (`63620a5`),
  optional draining duration bar (`a1ec025`), and settings sub-pages (below).
- Runtime Lua matches the build deployed to `_forever_` earlier today; only the
  TOC version changed. No in-game results were reported for the sub-pages,
  bar direction, or combat refresh sound before the release request; that
  request is recorded as release authorization, not as test confirmation.
- Eight Lua 5.1 suites (Lupa) and three Python exporter tests passed.
- Release archive: `dist/PallySealCooldowns-0.1.20.zip`, built with
  `git archive` from tag `v0.1.20`. Public upload is a separate step; no remote
  is configured, so the commit, tag, and archive are local.

### 2026-11-05: settings sub-pages

- The single two-column settings view is split into four single-column pages.
  **General** (lock, countdown mode, layout, combat visibility, name/status
  text, warning time, size, bar width, reset) is the addon category itself.
  **Alerts & sounds**, **Appearance**, and **Presets** register beneath it with
  `Settings.RegisterCanvasLayoutSubcategory`, or as legacy categories whose
  `parent` is the addon name. Every saved control and key is unchanged.
- If the modern API lacks sub-categories, and in the standalone fallback window,
  the same pages are shown behind four tabs. Controls on all pages stay in sync,
  so presets and reset refresh the other pages.
- All eight Lua 5.1 suites pass through Lupa. The settings suite now finds
  controls by label and checks page placement, tab switching, sub-page
  registration on the modern, legacy, and standalone paths, and late
  registration. Actual client layout, sub-page navigation, and sub-page
  refresh on show remain pending in-game verification.
- 2026-11-05: deployed base commit `a1ec025` plus uncommitted changes to
  `PallySealCooldowns/Settings.lua` (with `tests/settings_test.lua`,
  `README.md`, `DEVELOPMENT.md`, and `AGENTS.md` changed but not shipped) to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/PallySealCooldowns`.
  The installed copy matched `a1ec025` apart from line endings; backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-forever-before-subpages-on-a1ec025-20261105220832`.
  Client build not recorded. No in-game testing performed yet.

### 2026-11-05: optional draining duration bar

- New saved **Bar counts down** appearance checkbox (`barCountdown`, off by
  default). When on, the native duration bar binds with
  `Enum.StatusBarTimerDirection.RemainingTime`, so it starts full and drains
  right to left; when off, the existing native binding is unchanged.
- The estimated-timer fallback now follows the same choice; it previously
  always drained, so with the default it now fills like the native bar.
- All eight Lua 5.1 suites pass through Lupa, covering native bind options,
  estimated bar values both ways, and checkbox save/restore. In-game
  confirmation of native fill direction in both layouts remains pending.

### 2026-10-16: Forever XP settings window

- `/foreverxp` and `/foreverxp settings` open a movable window with mutually
  exclusive always/mouseover visibility choices and a taller-bar checkbox.
  Changes save and apply immediately; height changes still defer in combat.
  The window supports Escape/close and refreshes saved values when reopened.
- Diagnostic output moved to `/foreverxp status`; existing setting shortcuts
  remain available. All ten Lua 5.1 suites pass, including window control state,
  callback application, reopening, combat notices, and slash-command routing.
- Actual client layout and interaction remain pending in-game verification.

### 2026-10-16: XP text visibility setting

- Added saved `/foreverxp always` (default) and `/foreverxp mouseover` options.
  The full text format and default-position tooltip are preserved. Only the
  text hides when idle in mouseover mode; the XP bar remains visible.
- Focused Lua coverage verifies native refresh suppression, hover/leave,
  persistence through settings normalization, and switching during combat.
  In-game verification remains pending.

### 2026-10-16: one permanent full XP display

- Full styled XP totals, percentage, and XP to next level now show at all times.
  Hover changes only the tooltip. Removed compact/full commands and retired
  the saved mode preference; tall/normal height choices remain available.
- Focused Forever XP Lua 5.1 suite covers full text without hover, unchanged
  text on hover/leave, and migration from the old compact preference.
  In-game confirmation remains pending.

### 2026-10-16: Forever XP default tooltip position

- Use Blizzard's default screen tooltip anchor for expanded XP details instead
  of anchoring above the bar. Retains ownership for refresh and leave handling.
- Focused Forever XP Lua 5.1 suite passes, including default-anchor coverage.
  In-game positioning confirmation remains pending.

### 2026-10-16: Forever XP presentation and tooltip

- User confirmed the container discovery repair works, then requested styled
  compact/full text, optional taller bar, and expanded hover information.
- Compact default: gold percentage and soft-white XP remaining/next level;
  hover expands current/required XP. Text uses an outline and subtle shadow.
- Tooltip shows current/required XP, percentage, next-level XP, and rested bonus
  XP. Includes rested tick hover and guards against delayed native tooltip text
  overwrites. It never replaces unrelated owned tooltips during XP updates.
- Saved `/foreverxp compact|full` and `/foreverxp tall|normal` controls. Normal
  height remains the default; tall is 18 pixels minimum. Height/font changes
  defer during combat; native bar colors and rested indicator remain intact.
- All nine Lua 5.1 suites pass, including hover transitions, tooltip refreshes,
  formatting, combat-deferred height, and restoring original height. Visual fit,
  tooltip behavior, tall-bar layout, and persistence still need in-game retest.

### 2026-10-16: Forever XP bar discovery repair

- First in-game report: addon loaded but did not change the bar. Initial
  discovery only supported `MainMenuExpBar`; installed XPForever code identifies
  the newer status-tracking manager and its per-container experience bars.
- Added discovery and independent bindings for all manager XP bar copies,
  including reputation layout changes, plus native SetShown handling.
- Added `/foreverxp` attachment/XP status and a warning when XPForever is loaded.
  XPForever is installed and its code hides Blizzard's bar; whether it is enabled
  in the user's current session is not known. Other addons are left unchanged.
- All nine Lua suites pass, now including newer container discovery, late
  loading, combat deferral, multiple XP copies, and the conflict diagnostic.
  Actual client verification remains pending after redeployment.

### 2026-10-16: Forever XP development addon

- Added the independent `ForeverXP` addon for interface 16001. It changes the
  existing Blizzard XP label to current/maximum XP, percentage, and XP till
  level. The text remains visible while Blizzard shows the XP bar.
- Uses post-hooks on the existing label; leaves bar fill, layout, rested XP,
  tooltips, and CVars intact. Requires the default `MainMenuExpBar`; does not
  claim compatibility with replacement action bars.
- All nine Lua 5.1 suites passed through Lupa, including the new formatting and
  event tests. See `ForeverXP/README.md` for installation and in-game checks.
- No deployment or in-game verification yet. No release version or archive
  assigned. Pally Seal Cooldowns source and release version are unchanged.

### 2026-10-15: restore native refresh sound reminders

- Reporter confirms combat display works, but refresh sound played in only
  2 of 14 fights on a level 21 paladin using Crusader and Righteousness.
  Exact client build and installed version were not supplied.
- Native mode now permits refresh warnings from live cast-based or previously
  observed timers retained through restricted combat queries. The native
  display continues to own visual state. Sound enable/combat-only settings
  remain unchanged; both alert types default to combat-only.
- Known limitation: an early cancellation/dispel hidden by the client can
  leave the estimated refresh reminder scheduled. Readable removal cancels it;
  recasts/switches replace the deadline. Expired estimates do not emit missing
  alerts. This is a timer-based reminder, not native sound integration.
- Local verification: all eight Lua 5.1 suites pass through Lupa, including
  14 successive combat warnings, recast/switch, disabled audio, confirmed
  removal, secret timing, precombat seals, and hidden out-of-combat trackers.
- Pending in-game verification: repeat the reporter's seal/rank combinations,
  casts/expiration inside and outside combat, and early removal. Version stays
  0.1.19; no deployment, release preparation, or publication performed.

Release **0.1.19** was authorized on 2026-10-12 from repaired runtime commit
`80a1059`. The user requested release after the repair was installed; that is
recorded as acceptance for release preparation, not as a detailed test report
for every pending scenario. Enemy dispel and native combat sounds remain the
documented limitations. The work/status notes below preserve the development
history leading to this release.

The TOC remains at **0.1.18**. The first Git commit captures the current working
snapshot, including unreleased work; it is not a release tag or proof of in-game
acceptance. No remote repository is configured.

| Work | Local verification | In-game status |
| --- | --- | --- |
| Gentle refresh chime and separate missing-seal alert, independent choices/toggles/combat filters and previews | All five Lua suites pass; WAV validated and Windows playback succeeded | Pending |
| Sound settings persistence, restricted-data silence, hidden-tracker audio, channels, and fallback | Regression checks pass; see `tests/SOUND-VERIFICATION.md` | Pending |
| False missing-seal display from empty combat lookups | Captured client 1.60.1/build 70338 returned empty after casts and recovered the matching expiration on combat exit. Fix preserves live estimates, honors known removal events, and reconciles outside combat; all six Lua suites pass | Fix awaiting in-game retest; the original reporter's exact seal/rank remains unknown |
| Optional `/psc debug` capture for combat-entry detection | Bounded, deduplicated capture and query classification covered by diagnostics and event tests | Pending reproduction; detection behavior unchanged |
| Cancellation/dispel during empty combat lookups | Added-aura instance tracking and guarded player combat-log removal covered by regression tests | Pending client confirmation of available removal signals |
| Command damage effect incorrectly resets seal timer | Spell 20424 excluded from buff-cast recognition; regression test verifies no timer reset | Pending retest |
| Saved diagnostic capture export to UTF-8 text | Python exporter tested for extraction, escapes, malformed data, and source/output safety; exported 40 saved entries | Report saved locally under ignored `diagnostics/`; diagnosis pending review |

No new release is ready based on local tests alone.

## In-game test record

### 2026-10-16: settings window deployment

- Deployed clean source commit `5db969d` to beta `AddOns/ForeverXP`; all five
  runtime files verified by SHA-256. All ten Lua suites pass.
- Previous installation backed up and verified at
  `<workspace>/addon-deployment-backups/ForeverXP-before-5db969d-28e8ea1853ac48d8838600fea3179866`.
- Pending: reload, open `/foreverxp`, exercise both visibility options and bar
  height, close/reopen, and confirm persistence after reload. No release assigned.

### 2026-10-16: XP visibility setting deployment

- Deployed clean source commit `ac7301a` to beta `AddOns/ForeverXP`; all four
  runtime files verified by SHA-256. Focused Forever XP Lua suite passes.
- Previous installation backed up and verified at
  `<workspace>/addon-deployment-backups/ForeverXP-before-ac7301a-2c682df50d6648ae97bd920c8b260149`.
- Pending: reload, test `/foreverxp mouseover` and `/foreverxp always`, then
  verify persistence after another reload. No release assigned.

### 2026-10-16: permanent full XP display deployment

- Deployed clean source commit `db8616c` to beta `AddOns/ForeverXP`; all four
  runtime file hashes match. Focused Forever XP Lua suite passes.
- Previous installation backed up and verified at
  `<workspace>/addon-deployment-backups/ForeverXP-before-db8616c-d5c29f19e97b4364a90efd6c8d6605ae`.
- Pending: reload and confirm full text stays unchanged on hover/leave while
  the expanded tooltip remains at its default screen anchor. No release assigned.

### 2026-10-16: default tooltip anchor deployment

- Deployed clean source commit `0de4553` to beta `AddOns/ForeverXP`; all four
  runtime file hashes match. Focused Forever XP Lua suite passes.
- Previous installation backed up and verified at
  `<workspace>/addon-deployment-backups/ForeverXP-before-0de4553-037dfed241164d52bccf2d6b6911640c`.
- Pending: reload and confirm the expanded tooltip appears at the default
  screen location. No version or release assigned.

### 2026-10-16: Forever XP presentation test deployment

- Deployed clean source commit `9b731b2` to the beta `AddOns/ForeverXP` folder.
  All four runtime files, including the new presentation module and TOC,
  verified by SHA-256 against source.
- Previous installation backed up and verified at
  `<workspace>/addon-deployment-backups/ForeverXP-before-9b731b2-9c4e676747c24d999c21ea91b4ef13af`.
- Nine Lua suites pass. Pending: reload, hover the bar/rested tick, gain XP,
  test compact/full and tall/normal, confirm choices survive reload, and check
  reputation layout and combat. No release version assigned.

### 2026-10-16: Forever XP compatibility repair deployment

- Deployed source commit `cd6db65` to the same beta `AddOns/ForeverXP` folder.
  All three installed runtime files match source by SHA-256.
- Previous installation backed up and hashes verified at
  `<workspace>/addon-deployment-backups/ForeverXP-before-cd6db65-91dec53ae2944ca595394b67277c700d`.
- Nine Lua suites pass. Reload and check the bar; use `/foreverxp` if unchanged.
  Disable XPForever if enabled because it hides the default bar. No other
  addons were modified. In-game acceptance and client build remain pending.

### 2026-10-16: Forever XP test deployment

- Installed clean source commit `88475ea` to
  `C:/Program Files (x86)/World of Warcraft/_classic_beta_/Interface/AddOns/ForeverXP`.
- No existing Forever XP installation was present, so no backup was needed.
  Copied the TOC and two Lua files; all three installed hashes match source.
- All nine Lua suites passed before deployment. No in-game testing performed.
  Enable Forever XP and verify XP gains, level changes, hovering, and combat.
- Client build, visual fit, and user acceptance remain pending. This is an
  unversioned development installation, not a release.

For each test session, append a dated record here containing:

- Git commit and whether the deployed source had uncommitted changes.
- Client version/build and relevant character level, seal, and rank.
- Scenarios tested, expected versus observed behavior, and errors if any.
- Remaining issues and whether the user accepted the build for release.

No in-game results for the unreleased sound changes have been recorded yet.

### 2026-10-12: diagnostic test deployment

- Deployed source commit: `507c2c1`, clean at deployment; TOC remains 0.1.18.
- Target: `C:/Program Files (x86)/World of Warcraft/_classic_beta_/Interface/AddOns/PallySealCooldowns`.
- Existing installation backed up to
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-507c2c1-9abda78800f44a12b1c25d367ae4189a`.
- Backup hashes verified before copying; all eight source files verified by hash
  against the installed files afterward. Deployment includes the unreleased
  sound changes and diagnostic mode.
- All six local Lua 5.1 suites passed. No client gameplay was performed.
- Pending: reload/restart the client, enable `/psc debug on`, cast a seal outside
  combat, enter combat, compare the tracker with the buff, then recast in combat.
  Use `/psc debug off` and `/psc debug dump` to collect the results.
- Client build, character level, seal/rank, observed results, and acceptance
  remain pending. This deployment is not a release or a confirmed detection fix.

### 2026-10-12: combat lookup fix deployment

- Deployed clean source commit `bc87432` to the same Forever beta addon folder;
  version remains 0.1.18. All eight source file hashes matched after copying.
- Verified backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-bc87432-35850e4f929845ae89e106335dfc6dd5`.
- All six Lua suites passed, including the captured cast/empty lookup/combat-exit
  sequence, precombat seal retention, confirmed removal, expired uncertain
  estimates without false audio, seal switching, and out-of-combat absence.
- Pending in-game retest: `/reload`, enable diagnostics, cast and enter combat,
  recast/switch/cancel, then leave combat and compare against actual buffs.
  Cancellation without readable removal events may remain estimated until
  reconciliation; this limitation is documented. User acceptance is pending.

### 2026-10-12: cancellation/dispel test deployment

- User confirmed the combat countdown fix works; reported cancellation/dispel
  still retained the estimate.
- Deployed clean source commit `43cbefc` to the same Forever beta addon folder;
  version remains 0.1.18. All eight installed source file hashes verified.
- Verified backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-43cbefc-3e5f4d99e5254276bdd6304e278987af`.
- Six Lua suites passed with new coverage for added-aura instance IDs, matched
  removal, player-specific combat-log removal, unrelated events, secret values,
  and unavailable combat-log reads.
- Pending: reload, enable diagnostics, cast during combat and cancel/dispel the
  buff. Verify immediate removal and one missing-seal alert, then save the capture
  with `/psc debug off` and `/reload`. Client support for these removal signals
  remains unconfirmed; no release acceptance is recorded.

### 2026-10-12: removal retest failed in combat

- Exported 44 entries to ignored `diagnostics/seal-removal-retest.txt`.
- Capture confirms matched UNIT_AURA removal outside combat. During combat,
  casts produce estimates with no observed additions or recognized removals;
  the user confirmed the timer kept counting after cancellation/dispel.
- Combat-log availability was omitted when the API was absent, so the previous
  capture cannot fully establish client capabilities. Expanded diagnostics now
  always report capabilities and UNIT_AURA payload availability/counts.
- The capture also shows spell 20424 repeatedly refreshing the Command estimate.
  Its damage effect now cannot start or restart a seal timer.
- Cancellation/dispel remains unresolved until a usable combat removal signal
  is identified. Expanded diagnostics require a short focused retest.

- Expanded diagnostic source commit `19024ad` deployed clean to the same beta
  addon folder; all eight file hashes verified, version still 0.1.18.
- Verified backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-19024ad-6a1540b0dfe24b5a959bd0025699ab41`.
- Next capture: reload, enable diagnostics, cast in combat, manually cancel the
  buff, disable diagnostics, and reload. This is an investigation build, not a
  confirmed combat cancellation/dispel fix.

### 2026-10-12: combat removal signals are restricted

- Fresh capture exported as 20 entries to ignored
  `diagnostics/seal-removal-capabilities-latest.txt`.
- Client 1.60.1/build 70338 reports `combat-log-api=false registered=false`.
- Combat cast at 1350.5 reports restricted `isFullUpdate` and `addedAuras`;
  no readable instance ID can be attached to this cast.
- Cancellation event at 1353.4 reports restricted `removedAuraInstanceIDs`.
  The event arrives, but the addon cannot identify the removed buff.
- The available alternative aura APIs have not been verified to return usable
  data in this client. Availability alone does not establish readable combat
  results; no automatic combat cancellation/dispel fix is confirmed.
- Do not clear a seal on every UNIT_AURA event, inspect restricted values, or
  treat empty combat queries as proof of removal. These would reintroduce
  false warnings or depend on unsupported access.
- Further implementation requires a supported readable presence/removal signal
  or a native UI mechanism that can consume restricted aura data. A manual
  reset could be offered separately but would not solve automatic dispel tracking.

### Compatibility probe implementation

- Diagnostics now compare GetPlayerAuraBySpellID, GetUnitAuraBySpellID,
  GetAuraDataByAuraInstanceID, and the known-instance HELPFUL filter result.
- Use only readable known seal/rank and instance IDs; record safe outcomes
  without raw errors or restricted-value inspection. Deduplicate stable probes.
- Retain a known instance for an after-removal comparison, and explicitly report
  unknown instances for casts not observed outside combat. Probes do not change
  detection logic, timers, or release version.
- Pending: compare active versus cancelled seals in combat, first with a known
  precombat instance, then with a fresh cast made entirely in combat.
- All six Lua 5.1 suites passed. Deployed clean source commit `5788153` to the
  same beta addon folder, with all eight file hashes verified; version is 0.1.18.
- Verified backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-5788153-a943a360fb534f56a8b3e702d5363a5d`.
- In-game compatibility results and cancellation/dispel acceptance remain pending.

### 2026-10-12: compatibility results

- Fresh capture: 65 entries exported to ignored
  `diagnostics/seal-compatibility-final.txt`.
- Command instance 139 was found outside combat at 1951.6 and briefly on combat
  entry at 1954.3. By 1954.6 both spell-ID queries returned empty and both the
  instance lookup and HELPFUL filter probe returned errors. Command damage
  spell 20424 occurred at 1955.5, supporting that empty queries were not proof
  the seal was absent. The damage effect was correctly ignored as a buff cast.
- Restricted removal events arrived during combat without readable IDs. No
  successful alternative lookup distinguished cancellation in combat.
- On combat exit at 1972.4, instance lookup returned empty and filter returned
  true, and the tracker reconciled to missing. That does not solve immediate
  combat cancellation/dispel tracking.
- This capture contains one observed seal application; it does not separately
  verify a fresh seal cast entirely during combat. Repeating that case is not
  needed to justify rejecting empty lookup results as confirmed removal.
- Remaining investigation: a supported native aura display that can consume
  restricted data. Such a mechanism has not been established for this client.
  Current estimate tracking remains the verified fallback; cancellation/dispel
  acceptance is still unresolved. Do not establish a release from these results.

### Native aura-container prototype

- `/psc native on|off` controls a separate session-only test icon outside combat.
  It uses CustomAuraContainerTemplate, a HELPFUL slot filtered to seal ranks,
  and native icon, duration, and spell-name bindings. It never reads restricted
  button state, visibility, geometry, or text.
- Rank IDs are attributed to talentsforever.com via the installed ForeverAuras
  dataset under CC BY 4.0; implementation uses Blizzard's public container API
  independently, with no ForeverAuras runtime dependency.
- Fixed-size icon appears beside the existing tracker. Sound, missing-seal
  animation, bar layout, and replacement of the original display are deferred
  until native presence/removal is verified in this client.
- Seven Lua 5.1 suites pass, including native binding setup, rank filtering,
  combat guards, repeated enable/disable, and graceful initialization failure.
- Pending: enable outside combat, test precombat and in-combat casts, cancel and
  dispel, and confirm the native icon disappears immediately while its label
  remains. Do not interpret initialization tests as in-game acceptance.
- Deployed clean source commit `244e5a4` to the same beta addon folder. All nine
  source hashes verified after copying; version remains 0.1.18.
- Verified backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-244e5a4-94cd2f8107e54ad88b55ee3a964e10d9`.

### 2026-10-12: native manual cancellation confirmed

- User confirmed that the NATIVE SEAL TEST icon disappears immediately when
  the seal is cancelled during the requested in-game trial of `244e5a4`.
- This validates native visual removal for manual cancellation in combat,
  without requiring Lua to inspect restricted aura state.
- Enemy dispel, all seal ranks, both production layouts, and sound behavior
  remain unverified. The existing estimated tracker has not been replaced.
- Next implementation step: integrate native aura bindings into the production
  display, then verify the icon/bar layouts and missing-seal presentation.
  Sound notifications require a supported native trigger and separate testing.
- Version remains 0.1.18; this confirmation is prototype acceptance, not release
  acceptance for the complete addon.

### Native display integration

- Main tracker initializes a native aura slot automatically on supported clients,
  binding the seal icon, countdown, name, and duration bar. The existing Lua
  tracker is retained as an initialization fallback and a source of readable
  diagnostics; its rendering is disabled when native owns presentation.
- Native HELPFUL presence-group geometry clips the missing-seal icon/text and
  combat glow/bounce without observing secret visibility, text, size, or values.
- Both icon and bar layouts preserve saved position/scale and appearance/text
  controls. Refresh-only countdown and warning text use native duration color
  curves. Configuration changes during combat defer until combat ends.
- No sound is inferred from restricted native visibility. Previews remain;
  refresh sounds use only an observed timer, outside-combat missing sounds use
  readable absence. Native combat removal/entry sounds remain pending rather
  than issuing alerts from obsolete estimates.
- Eight Lua 5.1 suites pass, including native layout/binding configuration,
  missing clipping anchors, combat deferral, initialization fallback, stable
  animations, and suppression of legacy renders. Actual native clipping and
  layout must still be checked in game.
- Pending acceptance: main icon and bar with active seals, combat casts and
  cancellation, enemy dispel, missing presentation, refresh countdown/warning,
  saved settings and visibility after reload. Version remains 0.1.18.
- Deployed clean source commit `b69846d` to the same beta addon folder. All ten
  addon file hashes verified against the source after copying.
- Verified backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-b69846d-b9536051a40c4769ad43ba61f4adac41`.
- After reload the main tracker uses native display automatically when available;
  no prototype command is required. In-game integration acceptance is pending.

### 2026-10-12: native integration failure and recovery

- User reported the integrated build failed and supplied a Backdrop.lua error:
  native descendant width was secret during a SetBackdrop call from Apply.
  The native gold/tooltip border with thickness 12 reproduced the path.
- Restored the nine-file pre-integration `244e5a4` backup and verified hashes.
  Preserved the failed installation at
  `<workspace>/addon-deployment-backups/PallySealCooldowns-failed-b69846d-14a2f530b332428d8fa243a3612b2dec`.
- Recovery restored the legacy main tracker and its known cancellation limitation;
  this was not acceptance or a fix of the native integration.
- Repair removes BackdropTemplate and backdrop calls from native descendants.
  Borders use eight precreated textures with sizes/coordinates derived only from
  configured icon size and border thickness, without querying frame geometry.
- Regression tests now reject backdrop templates/calls and all native size/scale
  queries. Reapplying the gold border, switching icon/bar layouts, and selecting
  none/solid borders pass. All eight Lua 5.1 suites pass after the repair.
- Repaired native integration still needs in-game cancellation and appearance
  confirmation. Earlier mock-only acceptance missed the backdrop dependency.
- User noted recovery no longer detected cancellation; explained that the restored
  legacy build retains that limitation. Deployed repaired native source commit
  `80a1059` to the same beta addon folder, clean at deployment; ten hashes verified.
- Verified recovery backup:
  `<workspace>/addon-deployment-backups/PallySealCooldowns-before-80a1059-cdb5bfca1b0f4fc98194b6954251e4ad`.
- Pending: reload, use the gold preset, move/restyle the main tracker, and cancel
  a seal during combat. Native integration acceptance is still pending.

### 2026-10-12: 0.1.19 release preparation

- User requested release of the repaired integration. Assigned next patch
  version 0.1.19; updated the TOC, changelog, README, project description, and
  upload guide together.
- Runtime Lua code matches `80a1059`; only release metadata/documentation and
  the packaged rank-data notice were added. No new behavior was introduced.
- Eight Lua 5.1 suites and three Python exporter tests passed.
- Release archive: `dist/PallySealCooldowns-0.1.19.zip`, built from the release
  Git tag `v0.1.19`; one top-level addon folder, required sound asset and NOTICE,
  no tests, scripts, settings captures, backups, or development dependencies.
- Public upload/publishing is separate from preparation. No remote is configured;
  the archive, commit, and tag are local. Native combat sound integration and
  independently documented enemy-dispel confirmation remain outstanding.

## 2026-10-17: Forever XP project relocation

ForeverXP and its two tests moved to ../wow-addons-foreverXpBar.
Earlier entries above are historical; future Forever XP work belongs in that project. Git history through 5db969d remains here.
