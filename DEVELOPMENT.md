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

### 2026-12-10: Carried forward from 0.1.31

- Published `v0.1.31` by tag (history entry "Pally Seal Cooldowns 0.1.31
  release"). Not yet confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.31.
- The CurseForge app manages this addon on the dev client and has replaced the
  junction before. Check `git status` and relink after it updates to 0.1.31,
  or stop CurseForge managing it there.
- In game, pending from 0.1.31: the custom-path chat messages (a wrong path
  falling back with "couldn't play", a refused path saying only that); the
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
