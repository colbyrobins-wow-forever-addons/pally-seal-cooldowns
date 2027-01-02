# Development and release workflow

Features and fixes are developed and tested in game before establishing a new
release version. Git commits track development independently of release numbers.

## Development cycle

1. Make a focused change and add regression coverage for changed behavior.
2. Run the local checks. Record what passed and what still needs the client.
3. Commit tested changes on an isolated topic branch and open a draft PR with
   regression evidence, risks and a client checklist. Wait for CI and independent
   review. Deploy only on request, from the exact clean PR head.
4. The Forever client loads the addon through a directory junction to this
   repository's `PallySealCooldowns` folder, so saved edits go live on the next
   `/reload`. Restart the client after adding files or changing the TOC. Do not
   bump the TOC version or build a release archive for this step. Remove the link
   only with `cmd /c rmdir "<client addon folder>"`, never a recursive delete,
   which can delete the source files.
5. Record the exact tested commit on the PR with client build, date, scenarios and
   observed results. Compare timers with actual buffs; test combat entry,
   recasts, seal switches, cancellation, expiration, sound controls, both
   layouts, and settings after `/reload`.
6. Fix problems, rerun the relevant local checks, `/reload`, and repeat in-game
   testing until the user accepts the results. Record untested cases as pending.
7. Return to draft after any change and repeat checks, review and testing.
   Require passing CI, resolved findings and explicit in-game acceptance of the
   exact SHA before readiness or approval. Merge only on owner request.
   Documentation-only changes need owner review instead of a playtest.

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

### 2026-12-27: Carried forward from 0.1.42

- Published `v0.1.42` by tag (history entry "Pally Seal Cooldowns 0.1.42
  release"). Not yet confirmed on the CurseForge file feed.
- The CurseForge project description is updated by hand from
  `release/curseforge-description.md`; not done for 0.1.25 through 0.1.42.
- The CurseForge app manages this addon on the dev client and replaced the
  junction again on 2026-12-23 (relinked; see the 0.1.38 history). Check
  `git status` and relink after it updates to 0.1.42, or stop CurseForge
  managing it there.
- In game, not individually reported from 0.1.42: the combat alert halo's end
  on casting a seal; each **Combat alert** choice; the narrowest, widest, and
  tallest bars; the swing bar with the seal icon shown and an Echo emblem above
  it; the small bar's halo in combat and in the settings sample separately; and
  the icon layouts' glow, unchanged.
- In game, not tested from 0.1.41: **Hide empty Echoes outside combat**, with
  and without a seal: hiding out of combat, returning on combat start, staying
  while Echoes remain after combat, the seal box, **Above bar** and **Middle of
  bar**, both icon borders, **Hide tracker when no seal is active**, and the
  setting after `/reload`.
- In game, not individually reported from 0.1.40: choosing The Creator's layout
  and its Undo from each layout, in and out of combat, and after `/reload`;
  **Reset this layout** and its Undo on each layout; each layout against its
  preview with and without a seal; Solid and Tooltip borders; and the real
  screen alert at 3 Echoes after closing settings.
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
