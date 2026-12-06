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

### 2026-12-05: Dragging a scaled tracker

- Reported in game: the swing timer bar jumped away from where it was dropped.
  Cause: the drop is saved in UIParent units but `SetPoint` took it in the
  frame's scaled units, so at scale 1.1 every drop landed 10% further from the
  screen center. `ApplyPosition` now divides by the scale; covered in
  `tests/addon_events_test.lua`. All checks pass in Docker. Not yet confirmed
  in game. Saved positions shift toward the center once, by the scale's excess.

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

### 2026-12-05: Emblem position on the swing timer bar

- Requested: **Emblem position** now also shows for the Swing timer bar.
  **Above bar** centers the emblem with its art's lowest point 2 px above the
  frame's top, at the same size as in the middle, and gives the label the
  whole bar. **Middle of bar** is unchanged. The user's saved
  `echoPosition` is already "above", so the emblem moves up on reload.
  Covered in `tests/echo_test.lua` and `tests/settings_test.lua`. All checks
  pass in Docker. Not yet seen in game (size and gap above the wood border).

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

### 2026-12-05: Accepted in game; preparing 0.1.30

- The user tested the build and asked to merge and release: "tested. lets
  merge and release new version". Not individually confirmed: whether the
  swing line reparent error is gone, and the drag fix beyond the saved
  position changing. Version 0.1.30 chosen with the user.
