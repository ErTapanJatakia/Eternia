# ETERNIA v1 — Consolidated Physical Acceptance Checklist

**Target session:** 24:00 IST, 4 December 2026  
**Candidate:** PR #8 — `v1/regional-world-environments`  
**Current code validation:** Run #237 passed the complete Android Gate 0 workflow on workflow/source commit `d1b33b995fd72979239f4bb335a873a80e8643bb`; explicit min SDK 24 and target SDK 36 manifest assertions passed. Candidate debug APK artifact is listed below.  
**Acceptance status:** Not yet owner-accepted. Automated CI is not a substitute for this device session.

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
| APK artifact / checksum | Run #237 artifact 15793483549; APK SHA-256 `db47b40d8385f45aef8e50710c8df52ce7affe060bbd57a464e632cb8b49d486`; archive SHA-256 `08b37b32410194fa0244026f0df9ad3aae2d4e2247c49deedabe208a74566624`; artifact expires 11 Dec 2026. |
| Date/time (IST) | |
| Passed items | |
| Failed items | |
| Not applicable | |
| Overall decision | Pending |
| Notes / defect references | |

**Merge rule:** PR #8 remains open and unmerged until this checklist is completed, all failures are resolved, and a fresh Android workflow passes on the final candidate commit. Production signing, store assets, legal approval and RuStore submission remain separate release gates.


## Candidate refresh — Run #237 — 4 December 2026

The current debug validation candidate is Run #237 (`47246696876`), tested on `d1b33b995fd72979239f4bb335a873a80e8643bb`. The exported APK passed explicit minimum SDK 24 and target SDK 36 assertions, game classification, landscape orientation, launcher/intent/icon checks and no-INTERNET-permission audit. APK SHA-256: `db47b40d8385f45aef8e50710c8df52ce7affe060bbd57a464e632cb8b49d486`. Artifact 15793483549 archive SHA-256: `08b37b32410194fa0244026f0df9ad3aae2d4e2247c49deedabe208a74566624`. Debug-only; not production-signed. The tested SHA is older than the current documentation-only PR head; a fresh full workflow will be required after any later gameplay/source change.
