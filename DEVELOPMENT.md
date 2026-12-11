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
