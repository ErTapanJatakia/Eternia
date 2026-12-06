# ETERNIA v1 — Consolidated Physical Acceptance Checklist

**Target session:** 24:00 IST, 6 December 2026  
**Candidate:** PR #8 — `v1/regional-world-environments`  
**Current code validation:** Run #347 (`47499100946`) passed all 19 substantive Android Gate 0 stages on exact source SHA `db7b50cdae7d64e472acab3dddb7abdba3f14c00`. Candidate debug APK artifact `15923916517`, 28,417,350 bytes; archive SHA-256 `4282758014c0f5a22f7771dcded27e2011eb782e17ce9c44752056e3e4f14a17`; expires 12 December 2026. Debug validation APK only; not production-signed.

Perform one comprehensive phone/tablet session. Do not use a valuable existing save for destructive corruption tests; use a copied/test profile or controlled test data. Record Pass / Fail / Not applicable and a short note for each item. If any defect is found, leave PR #8 open, report the item number and observed behaviour, and engineering will fix and rerun the affected regression before merge.

## A. Regional world presentation

- [ ] 01 — Start a fresh journey; verify Verdant Reach woodland trail, canopy clusters, guide and enemy placements.
- [ ] 02 — Enter Frostveil; verify frozen river, snow shelves, ice spires and distinct encounters.
- [ ] 03 — Enter Ashen Dominion; verify lava fissures, scorched ground, basalt vents/craters and encounter positions.
- [ ] 04 — Enter Drowned Expanse; verify flooded channels, causeways, sunken columns and ripples.
- [ ] 05 — Enter Celestial Divide; verify floating sky-isles, starfield and constellation paths.
- [ ] 06 — Verify portal accents change by region and player, guide, enemies, shards and UI remain visible.
- [ ] 07 — Confirm environment decoration does not obstruct movement, combat, interaction, controls or HUD.
- [ ] 08 — Check overall readability on the physical phone and tablet in landscape orientation.

## B. Regional guide, dialogue and progression

- [ ] 09 — Verify each region displays its correct localized guide name.
- [ ] 10 — Verify first-contact dialogue is distinct and localized.
- [ ] 11 — Verify hunt-reminder dialogue is distinct and localized.
- [ ] 12 — Verify post-hunt acknowledgement is distinct and localized.
- [ ] 13 — Confirm dialogue transitions do not reset quest progression or collected resources.
- [ ] 14 — Defeat the three regional enemies and verify the eastern gate unlocks.
- [ ] 15 — Complete a region transition and confirm the next region loads correctly.

## C. Combat, movement, inventory and economy

- [ ] 16 — Verify joystick movement, normalized diagonal speed and world-boundary clamping.
- [ ] 17 — Verify enemy pursuit, aggro distance, contact damage and damage cooldown.
- [ ] 18 — Verify attack range/cooldown, enemy defeat and reward counters.
- [ ] 19 — Verify player defeat recovery at the safe point and regional enemy respawn.
- [ ] 20 — Verify Field Ration healing limits and consumption behaviour.
- [ ] 21 — Verify XP thresholds, level progression and level-up ration reward.
- [ ] 22 — Verify weapon/armour upgrade costs, resource deductions, effects and tier-3 cap.
- [ ] 23 — Verify Inventory values and next-upgrade costs match the actual gameplay state.
- [ ] 24 — Verify Quest Journal region, objective, enemies remaining, defeats and shard progress.
- [ ] 25 — Verify left- and right-side joystick selection persists after restarting the app.

## D. Existing save continuity and recovery

- [ ] 26 — Load an existing schema-v4 save and verify region, player position, quest, enemies, inventory, equipment and shards are preserved.
- [ ] 27 — Save, force-stop and relaunch; verify the journey resumes at the saved state.
- [ ] 28 — Verify a valid primary save is used without unnecessary rewrite or migration.
- [ ] 29 — With controlled test data, corrupt the primary and verify recovery from a valid backup.
- [ ] 30 — Verify an invalid primary and invalid backup fail safely without silently creating or overwriting user progress.
- [ ] 31 — Perform repeated saves and verify the prior valid backup remains recoverable.
- [ ] 32 — Verify an unsupported gameplay schema in the primary is rejected and a valid backup is used.
- [ ] 33 — Verify a failed or interrupted save does not replace the existing primary with partial data.
- [ ] 34 — Verify a successful save leaves no stale staged temporary save file.

## E. Mobile lifecycle, overlays and accessibility

- [ ] 35 — Verify active-play autosave preserves recent progress.
- [ ] 36 — Background the Android app during gameplay, resume it, and verify current player position is saved.
- [ ] 37 — Confirm application pause/resume clears held movement and stale joystick touch/mouse input.
- [ ] 38 — Open Inventory; verify simulation pauses, joystick input is blocked and closing restores gameplay.
- [ ] 39 — Open Quest Journal; verify simulation pauses, joystick input is blocked and closing restores gameplay.
- [ ] 40 — Verify Escape/Android Back closes overlays, opens the pause menu and resumes correctly.
- [ ] 41 — Verify keyboard focus moves to modal controls and returns to the originating HUD control after close/resume.
- [ ] 42 — Verify gameplay simulation remains frozen while an overlay or pause menu is open.
- [ ] 43 — Verify Android Back on the title screen does not unexpectedly start, pause or alter a journey.
- [ ] 44 — Verify title-screen pause/idle processing does not rewrite an existing journey save.

## F. Compact and localized UI

- [ ] 45 — On the physical phone, verify title-menu controls remain visible and do not overlap in landscape.
- [ ] 46 — Switch English/Russian; verify title, utility and action button labels are fully visible without clipping.
- [ ] 47 — Test both joystick sides; verify joystick hit areas do not intersect utility or action controls.
- [ ] 48 — Verify progress, objective, language and pause controls remain readable, separate and within the viewport on phone and tablet.

## G. Offline and release candidate sanity

- [ ] 49 — Enable airplane mode and verify the game remains fully playable without network access.
- [ ] 50 — Confirm the tested APK is the latest validated candidate and reports package `com.eternia.game`, label `ETERNIA`, minimum SDK 24, target SDK 36, Android game category and landscape orientation manifest flags.
- [ ] 51 — Confirm no unexpected permission prompt or external account/login requirement appears.
- [ ] 52 — Record any visual, performance, thermal, crash, save or usability issue for engineering follow-up.

## Acceptance record

| Field | Owner record |
|---|---|
| Device model / Android version | |
| Screen resolution / density | |
| APK artifact / checksum | Run #338 artifact `15821084982`; archive SHA-256 `dbdf3ed2d0b61b5f41759afbf64616d0d24cb216847e3a036c92c9eb35f1f047`; APK SHA-256 `faa2e26626c39c6d3915eab69dc2ff2575460fbdb97ddf153b571b7cc86085c1`; expires 11 Dec 2026. Debug validation APK only; not production-signed. |
| Date/time (IST) | |
| Passed items | |
| Failed items | |
| Not applicable | |
| Overall decision | Pending |
| Notes / defect references | |

**Merge rule:** PR #8 remains open and unmerged until this checklist is completed, all failures are resolved, and a fresh Android workflow passes on the final candidate commit. Production signing, store assets, legal approval and RuStore submission remain separate release gates.


## Candidate refresh — Run #336 — 4 December 2026

Superseded candidate: Run #336 (`47296274743`) on SHA `64fb20bafda6e34035451dee3e71b74d99344917`; retained as historical evidence only. Debug-only; not production-signed.


## Candidate refresh — Run #338 — 4 December 2026

Superseded candidate: Run #338 (`47297153758`) on SHA `ecdb2194657d15e2d336fdf6df6e0d1819e8781a`; retained as historical evidence only. Debug-only; not production-signed.


## Latest validated candidate — Run #343 — 4 December 2026

Run #343 (`47306079587`) passed all 19 substantive Android Gate 0 stages on exact SHA `f95643f1bbd20ccf4959a383ef97b23db275d199`. Artifact `15826177234`, 28,414,678 bytes; archive SHA-256 `6ba0f8f08d8a3b0fd46862c79964c5160a109aa848332c5fcce8e10ef83730e4`; expires 11 December 2026. Debug validation APK only; not production-signed. This supersedes prior Run #336/#338 candidate references. The owner's single 24:00 IST physical acceptance remains pending; any later source or documentation commit requires its own full workflow before it becomes the latest acceptance candidate.


## Latest validated physical-acceptance candidate — Run #344 — 4 December 2026

Run #344 (`47306463081`) passed all 19 substantive Android Gate 0 stages on exact SHA `58cb3906f90cd418f108fd2e442087ed2cfbf5e9`. Artifact `15825983445`, 28,415,206 bytes; archive SHA-256 `9a46856e45625952b1723dbe14c7a8c86c7c359233c16795f8aa05f07cf268ea`; expires 11 December 2026. Debug validation APK only; not production-signed. The 52-point physical checklist remains scheduled for the owner's single 24:00 IST session; any subsequent commit must pass a fresh full Android workflow before replacing this candidate.


## Latest validated candidate — Run #346 — 5 December 2026

Run #346 (`47312469470`) passed all 19 substantive Android Gate 0 stages on exact SHA `e111f25d0d0c89ea4a7691faf86435bbbfbf7231`. Artifact `15829203369`, 28,416,009 bytes; archive SHA-256 `be750935d094ac3dcc7851d174127a14607c9d4ce94757513319b4b6e589f3e3`; expires 11 December 2026. The exported manifest passed package, SDK, game classification, landscape, launcher and no-INTERNET assertions. Debug validation APK only; not production-signed. [Run #346](https://github.com/ErTapanJatakia/Eternia/actions/runs/47312469470) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47312469470/artifacts/15829203369).

The owner’s comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 5 December 2026. Any subsequent source change requires a fresh full Android workflow before that commit becomes the acceptance candidate.


## Latest validated candidate — Run #347 — 5 December 2026

Run #347 (`47499100946`) passed all 19 substantive Android Gate 0 stages on exact SHA `db7b50cdae7d64e472acab3dddb7abdba3f14c00`. Artifact `15923916517`, 28,417,350 bytes; archive SHA-256 `4282758014c0f5a22f7771dcded27e2011eb782e17ce9c44752056e3e4f14a17`; expires 12 December 2026. The validated creative/audio tests include regional music PCM format/loop boundaries, region-specific waveform distinction, all seven SFX waveform profiles and mute suppression. Exported manifest and offline/privacy policy checks passed. Debug validation APK only; not production-signed. [Run #347](https://github.com/ErTapanJatakia/Eternia/actions/runs/47499100946) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47499100946/artifacts/15923916517).

The owner’s comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 5 December 2026. Any subsequent source change requires a fresh full Android workflow before that commit becomes the acceptance candidate.


## Latest validated candidate — Run #355 — 6 December 2026

Run #355 (`47527149077`) passed all 19 substantive Android Gate 0 stages on exact PR #8 HEAD `8eee424c84748f108c6cdd3be4cb4f4e806757ff`. This includes runtime-to-save-validator coverage for fresh, active and cleared encounters in all five regions, and the valid pre-dialogue stage-0/all-enemies-defeated save case.

- Artifact `15935412837`, 28,419,637 bytes; archive SHA-256 `64747ae386d90ecaa51102a207d531fda3398d8db53bca1dd9261448babade29`; expires 12 December 2026.
- Debug validation APK only; not production-signed.
- [Run #355](https://github.com/ErTapanJatakia/Eternia/actions/runs/47527149077) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47527149077/artifacts/15935412837).

The owner’s comprehensive 52-point phone/tablet acceptance is scheduled for 24:00 IST on 6 December 2026. This is the current candidate unless a subsequent code change is made; any later source change must pass a fresh full Android workflow before it becomes the acceptance candidate.


## Latest validated physical-acceptance candidate — Run #357 — 6 December 2026

Run #357 (`47589072751`) passed all 19 substantive Android Gate 0 stages on exact PR #8 HEAD `1db3c5abc7e0e9aabbe8c34de9015792f2534166`. This supersedes the older candidate references above.

- Artifact `15961992079`, 28,420,070 bytes; archive SHA-256 `2b5f7bc2e060e6fbe22a338aee42dccdeb661bb853eb6ba505c9d9edae506b69`; expires 13 December 2026.
- Debug validation APK only; not production-signed.
- [Run #357](https://github.com/ErTapanJatakia/Eternia/actions/runs/47589072751) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47589072751/artifacts/15961992079).
- The validated regression restores the stage-0/all-enemies-defeated pre-dialogue state through the gameplay runtime in all five regions.

The owner's single comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 6 December 2026. PR #8 remains open and unmerged until acceptance, defect closure and a fresh full Android Gate 0 run on any final corrected candidate.
