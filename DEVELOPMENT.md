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

### 2026-12-20: Carried forward from 0.1.37

- Published `v0.1.37` by tag (history entry "Pally Seal Cooldowns 0.1.37
  release"). Not yet confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.37.
- The CurseForge app manages this addon on the dev client and has replaced the
  junction before. Check `git status` and relink after it updates to 0.1.37,
  or stop CurseForge managing it there.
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
