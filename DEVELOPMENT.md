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
