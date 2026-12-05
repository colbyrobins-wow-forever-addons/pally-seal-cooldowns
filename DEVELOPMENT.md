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
