# ETERNIA v1 — Delivery Register

**Baseline:** `main` at `fa07a13ee297b9ac05d9c7be56acdcb61493b736` (PR #5 inventory and quest journal merged; physical acceptance 9/9)  
**Delivery branches:** `v1/full-delivery`, `v1/survival-combat-loop`, `v1/equipment-crafting`, `v1/inventory-quest-journal` (merged); `v1/regional-world-environments` (PR #8 open/unmerged)  
**Policy:** free-only / INR 0; no local builds; GitHub is the source of truth; offline, single-player Android game; English (India) and Russian; no network permission, accounts, analytics, advertising, or paid services.

**Current candidate (6 December 2026):** PR #8 remains open and unmerged on `v1/regional-world-environments` against `main`. Owner-confirmed Android package ID: `com.eternia.game`. Current HEAD `0ff7f7d6815de6464e9f38b4bf6a34a301bf1b1f`; Android Gate 0 Run #377 (`47627665339`) passed all 19 substantive stages on that exact SHA. Artifact ID `15978650974` (28,428,517 bytes; archive SHA-256 `af4e0c3538c920bad38f1c60caa5b721b31ecf2cb1fe51be1f157ee497fb4b2a`; expires 13 December 2026). Debug validation APK only, not production-signed. PR #8 remains held for the single comprehensive physical acceptance at **24:00 IST on 6 December 2026**; no interim physical device acceptance is requested.

This register distinguishes implementation work from owner-controlled release gates. A task is not complete merely because a placeholder or document exists. Code tasks require integration and automated validation; device/store tasks require the corresponding real-world evidence.

## Delivery principles

1. Deliver complete vertical slices: gameplay, content, persistence, accessibility, QA, then release.
2. Keep runtime offline and all player data local.
3. Use procedural/original assets and permissively usable materials only; record provenance. Do not copy third-party game assets.
4. Keep debug builds separate from production-signed release builds.
5. No license selection, signing secret, store submission, legal attestation, or public release without the owner's required input/action.
6. Prefer one integrated PR per meaningful milestone; avoid CI churn. Run Android CI on gameplay/build-affecting integration.
7. Maintain backward-compatible, versioned saves and provide safe recovery for invalid data.

## Complete v1 task register

Status values: **Done** = evidenced; **In progress** = active implementation; **Pending** = not yet implemented/verified; **Owner input** = requires the repository owner or physical/store environment.

| ID | Deliverable | Current status | Completion evidence / dependency |
|---|---|---|---|
| E-001 | Repository and project foundation | Done | Public GitHub repo, Godot project, Gate 0 merged |
| E-002 | Godot Android export pipeline | Operational; latest Run #355 passed all 19 substantive stages on exact SHA `8eee424c84748f108c6cdd3be4cb4f4e806757ff` | Android export, package/launcher/icon/permission audit, min SDK 24 and target SDK 36 assertions passed; artifact `15935412837` is debug-only |
| E-003 | Landscape orientation | Explicit game category and landscape orientation verified in exported APK through Run #248 | Workflow confirms Android `appCategory=game`, `isGame=true` and `screenOrientation=landscape`; physical tablet orientation acceptance pending |
| E-004 | Touch movement controls | Done (Gate 0) | Analog 360° joystick, normalized diagonal, placement/persistence physically confirmed |
| E-005 | Android package identity verification | Done — owner confirmed `com.eternia.game` | Exact package identity confirmed by owner and independently verified in exported APK manifest; store listing identity remains tracked under E-030/E-032 |
| E-006 | Device compatibility and tablet layouts | PR #5 phone/tablet acceptance passed; compact 915×412 automation passed Runs #178/#180; Android 16 game-category orientation guard passed Run #196; consolidated physical acceptance pending | Exact compact geometry, localized control fit, joystick separation and game-category/landscape manifest verified; physical phone/tablet session remains scheduled for 24:00 IST |
| E-007 | English (India) localization | Done (automated); parity, compact sizing, unsupported-locale fallback, missing-key fallback and locale-toggle regressions passed Run #338 | English/Russian parity, non-empty values, placeholders, two-column CSV parsing, compact labels and runtime fallback/toggle assertions passed Run #338 on exact SHA `ecdb2194657d15e2d336fdf6df6e0d1819e8781a` |
| E-008 | Russian localization | Done (automated); parity, compact sizing and runtime locale-toggle loading passed Run #338 | Key parity, non-empty values, placeholders, CSV parsing, compact labels and English↔Russian runtime toggle assertions passed Run #338 on exact SHA `ecdb2194657d15e2d336fdf6df6e0d1819e8781a` |
| E-009 | Offline-only verification | Automated source/runtime checks and debug manifest audit passed Run #336; production artifact recheck pending | Offline/privacy runtime policy stage passed; exported manifest contains no INTERNET permission; repeat against final production-signed APK before publication |
| E-010 | Save/load and local persistence | Gameplay schema v4; recovery, progression integrity, complete enemy records, five-region runtime snapshots and modal/lifecycle save handling validated through Run #377 | Runs #373/#375/#377 validate pre-modal save, fail-closed modal entry and visible lifecycle save failure/recovery over an already-open overlay; prior backup and timestamp regressions retained |
| E-011 | Core game loop and player controller | Integrated; movement/bounds and immediate saved-position clamp passed Run #184; physical acceptance pending | Five-region progression, movement, combat, progression, local saves and mobile lifecycle integrated; final gameplay polish and physical acceptance remain |
| E-012 | World map and exploration | Five-region exploration integrated; physical acceptance pending | Distinct procedural regional environments and encounter placement in Verdant, Frostveil, Ashen, Drowned and Celestial; full regression passed Run #196 |
| E-013 | Original world regions and environments | Procedural environment treatments integrated; original art/animation pending | Woodland, frozen river, volcanic fissures, drowned causeways and celestial sky-isles are procedural; final original art and animation remain |
| E-014 | NPCs and interaction system | Five regional guides integrated; proximity-aware gaze and interaction cues validated Run #285; deeper behaviour pending | Guide faces the player and displays a pulsing interaction cue within the 105-unit interaction radius; boundary regression passed Run #285; schedules and richer dialogue behaviour remain |
| E-015 | Dialogue and narrative system | 15 localized regional dialogue variants per language integrated; branching pending | Each region has introduction, hunt reminder and completion dialogue; choices and branching narrative remain |
| E-016 | Combat mechanics | Core melee combat, range, cooldown, damage and armour mitigation integrated | Gameplay regression covers attack cadence, damage, defeat rewards and equipment effects; animation/balance polish remains |
| E-017 | Enemy behaviours and encounters | Three-enemy regional encounters and pursuit/contact damage integrated; enemy pursuit is clamped to regional world bounds (Run #213 passed) | Aggro range, idle behaviour, cooldown recovery, regional rewards, respawn, four-direction pursuit-boundary tests and regional spawn-bound tests; distinct archetypes/advanced AI remain |
| E-018 | Character progression and abilities | XP, levels, thresholds and level-up ration rewards integrated; abilities pending | Automated gameplay tests cover multiple level-ups and reward thresholds; ability unlocks remain |
| E-019 | Inventory and equipment | Inventory/equipment UI physically accepted in PR #5; upgrade economy integrated | PR #5 9/9 acceptance; tiered weapon/armour costs, deductions, maximum tiers and effects covered by automated tests |
| E-020 | Quests and objectives | Quest Journal UI accepted; regional quest loop integrated; richer chains pending | Journal UI accepted in PR #5; regional guide → hunt → gate progression and portal gating integrated; branching/multi-stage quests remain |
| E-021 | Items, resources and economy | Core resource and upgrade economy integrated; broader economy pending | Continuum Dust, Shard Fragments, Field Rations, XP rewards and tiered upgrades implemented; trading/crafting breadth remains |
| E-022 | Audio, music and sound effects | Original offline procedural audio, five regional themes and seven sound events; lifecycle, PCM format, looping, regional waveform distinction and mute suppression passed Run #347 | Run #347 validated 22.05 kHz mono music/effects, full-frame forward loop, distinct regional music and seven distinct sound-effect profiles; runtime audio implementation remains unchanged |
| E-023 | Original art, animation and visual identity | Original procedural Wayfarer, guide/enemy actors, five regional visual treatments and transient effects passed Run #283; proximity-aware guide cue passed Run #285 | Procedural art, idle/walk/attack/hit/interact states, animated NPC/enemies, regional ambience, shards/portal, combat impact rings and proximity-aware guide gaze/cues integrated |
| E-024 | Menus, settings, accessibility and feedback | Core menus/settings, modal navigation, focus restoration, responsive controls and save-failure feedback passed through Run #248 | Escape/Android Back, focus return, pause isolation, settings persistence, exact 915×412 geometry, English/Russian localized sizing and save-failure recovery passed |
| E-025 | Performance and memory optimization | Source-level redraw optimization integrated; device profiling pending | Change-driven procedural world redraw avoids redundant redraws when enemy positions are unchanged; representative Android FPS/memory profiling remains part of final physical acceptance |
| E-026 | Crash handling and save integrity | Automated regression validated through Run #377; physical acceptance pending | Runs #370–#371 cover malformed enemy health/alive consistency and invalid coordinates/health; Runs #373/#375/#377 cover modal persistence, fail-closed save errors and lifecycle failure visibility; five-region runtime round-trip coverage retained |
| E-027 | Security and privacy review | Automated offline/manifest gates and supply-chain hardening passed through Run #343; final production release review pending | Recursive case-insensitive runtime-script scan, prohibited network/process/platform APIs and tracking markers, no INTERNET permission, package/launcher/icon, min SDK 24, target SDK 36, game category and landscape verified; bilingual privacy draft prepared |
| E-028 | Full regression and device testing | Full Android Gate 0 passed Run #377 on exact SHA `0ff7f7d6815de6464e9f38b4bf6a34a301bf1b1f`; 52-point physical acceptance pending | All 19 substantive stages passed, including save recovery, progression, gameplay, responsive UI, creative/audio, localization, offline/privacy, export and manifest audit; one comprehensive physical acceptance is scheduled for 24:00 IST, 6 December 2026 |
| E-029 | Release signing and version management | Deferred until release-signing stage | Production keystore/password custody and final version approval; no action required during current engineering iteration |
| E-030 | App icon, screenshots and store assets | Interim icon registered and packaged; RuStore screenshot capture plan prepared; final store icon and actual phone/tablet screenshots pending | Run #211 packaged icon resource verified; RuStore requires 512×512 PNG/JPG icon and at least three phone screenshots; capture plan is in `docs/RUSTORE-METADATA-DRAFT.md` |
| E-031 | Privacy policy and store documentation | Bilingual technical privacy-policy draft prepared; owner/legal review and publisher contact details pending | `docs/PRIVACY-POLICY-DRAFT.md` describes offline/local-save data practices in English and Russian; placeholders intentionally remain for legal publisher identity, contact and effective date |
| E-032 | RuStore submission and compliance | Bilingual listing metadata, verified requirements and factual age-rating questionnaire notes prepared; account, final rating/content labels, content rights and submission remain owner-controlled | `docs/RUSTORE-METADATA-DRAFT.md` contains English/Russian descriptions, asset/signing/contact requirements and content notes; no age rating or legal identity invented |
| E-033 | Final release build and publication | Owner input | Release signing, store review, owner publication action |
| E-034 | GitVerse downstream mirror | Owner input | Owner supplies/authorizes destination and access; then configure one-way mirror |

## Execution plan

### Track A — Game foundation
E-011, E-012, E-013, E-014, E-015, E-020. Build the region/world model, reusable scene composition, NPC interactions, localized dialogue, quest state and save integration.

### Track B — Player systems
E-016, E-017, E-018, E-019, E-021. Implement combat, enemy encounters, progression, inventory/equipment, item/resource loop and balanced rewards.

### Track C — Production quality
E-022, E-023, E-024, E-025, E-026, E-027. Create original visual/audio identity, accessible/responsive UI, robust persistence, security/privacy hardening and performance evidence.

### Track D — Release engineering
E-002, E-006, E-028, E-029, E-030, E-031, E-032, E-033, E-034. Retain the working debug pipeline, add release-safe validation, complete compatibility and regression evidence, and hand off owner-controlled steps explicitly.

Tracks can overlap where dependencies permit. No production publication is considered complete until the owner-controlled gates are satisfied.

## Owner-input queue (do not guess)

The following are intentionally held rather than fabricated:
- Production signing keystore and secret custody (deferred until release-signing stage).
- Production signing keystore and secret custody.
- Actual target-device/tablet physical regression and acceptance.
- Publisher/store account access, legal/publisher contact details, legal attestations and final store submission.
- Final brand approval and any required third-party asset/licence decisions.
- GitVerse destination and access authorization.
- Software license selection.

## Integration process tracker

| Stage | Status |
|---|---|
| GitHub source of truth | Operational |
| Godot 4.7.2 Android debug export | PR #8 Run #70 passed on commit `5c43fa0`; Run #74 passed gameplay-state bounds, malformed-data fallback and APK export |
| Gate 0 gameplay slice | Integrated |
| English/Russian Gate 0 localization | Physically passed |
| Local persistence | Gameplay schema v4 physically accepted; schema v3 migration verified by owner |
| Gate 0 offline behaviour | Physically passed |
| Gate 0 physical acceptance | Passed by owner |
| PR #1 integration | Squash-merged to main |
| v1 delivery branch | Created |
| PR #6 regional-environments PR | Closed as superseded by consolidated PR #8; its Run #59 source build passed |
| Consolidated PR #8 | Open/unmerged against main; Runs #168, #172 and #175 passed all 17 substantive stages; Run #176 validates compact viewport fixture precision; physical acceptance scheduled for 24:00 IST on 4 December 2026 |
| Full v1 systems implementation | In progress; RPG, survival/combat, equipment, inventory and journal UI integrated; regional environments and guide narrative on PR #8 consolidated candidate |
| Automated v1 regression | Runs #168, #172 and #175 passed all 17 substantive stages, including gameplay-schema-aware backup recovery, failed-primary-replacement cleanup, compact landscape UI, localization, offline policy, APK export and manifest audit; Run #176 pending exact viewport fixture assertions |
| Integrated RPG, survival/combat, equipment, inventory and journal physical acceptance | PR #4 12/12 and PR #5 9/9 confirmed; PR #8 comprehensive physical acceptance remains reserved for the owner's single 24:00 IST session |
| Production signing/store publication | Owner input |
| GitVerse mirror | Owner input |

## Full Android Gate 0 evidence — Run #338 — 4 December 2026

- Run #338 (`47297153758`) passed all 19 substantive stages on exact PR-head SHA `ecdb2194657d15e2d336fdf6df6e0d1819e8781a`.
- Localization regressions verified unsupported `fr-FR` fallback to English (India), non-empty fallback strings, missing-key fallback, English-to-Russian loading and Russian-to-English return.
- Android manifest audit passed package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game category, landscape orientation, exported launcher alias, MAIN/LAUNCHER intent, packaged icon and no INTERNET permission.
- Artifact `15821084982`, 28,414,289 bytes; archive SHA-256 `dbdf3ed2d0b61b5f41759afbf64616d0d24cb216847e3a036c92c9eb35f1f047`; APK SHA-256 `faa2e26626c39c6d3915eab69dc2ff2575460fbdb97ddf153b571b7cc86085c1`; expires 11 December 2026. Debug validation APK only, not production-signed.
- [Run #338](https://github.com/ErTapanJatakia/Eternia/actions/runs/47297153758) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47297153758/artifacts/15821084982).

Integration milestone 243 — unsupported-locale fallback, non-empty fallback strings, missing-key fallback and English/Russian toggle transitions — **passed Run #338**.

## Release decision rule

The v1 release state remains **Not ready** until all implementation tasks are evidenced, automated checks pass, final physical regression is accepted, and owner-controlled store/signing/legal gates are complete.

## Merged survival/combat integration batch (PR #3)

The merged branch `v1/survival-combat-loop` added local enemy pursuit and contact attacks, player health, a recovery point after defeat, attack cadence, Field Ration healing, and persistence schema v3. The owner confirmed all physical acceptance checks; PR #3 was squash-merged as `65d9869b110bdcf57645e6bbd8ad7736ff4529d2`.


## Merged equipment-crafting integration batch (PR #4)

The branch `v1/equipment-crafting` added tiered weapon and armour upgrades funded by Continuum Dust and Shard Fragments. Weapon tiers increase damage; armour tiers reduce incoming damage. Both cap at tier 3 with escalating costs and localized feedback. Gameplay save schema v4 persists equipment tiers while retaining schema v2/v3 loading defaults. A quest-journal data projection is exposed for a future journal UI. Run #50 passed automated validation, and the owner confirmed 12/12 physical acceptance checks. PR #4 was squash-merged into `main` as `dbbca27a8bb23202d9414e9292921ded95d44497`.


## Merged inventory and quest journal integration batch (PR #5)

Branch `v1/inventory-quest-journal` adds dedicated localized Inventory and Quest Journal overlays. Inventory displays all current resource counts, Field Rations, weapon/armour tiers, next upgrade costs and upgrade effects. The journal displays current region/objective, living enemies, total defeats, regional progress and shard recovery. Existing gameplay save schema v4 is unchanged; the new interface reads the existing local state and quest-journal projection. Run #56 passed Android import, startup smoke test, APK export and artifact/checksum upload. The owner confirmed all nine physical acceptance checks on phone/tablet. PR #5 was squash-merged into `main` as `ee032e067fc0d4083cf768abf54e8ffe3969592f`. Main post-merge Android workflow Run #57 passed on 3 Dec 2026.


## Consolidated regional environments and guide narrative batch (PR #8 candidate)

Branch `v1/regional-world-environments` consolidates the five procedural regional treatments, distinct enemy placement patterns, localized guide names and 15 region-specific dialogue lines per language. It preserves existing controls and gameplay save schema v4, and uses no external assets or services. Earlier PR #6 Run #59 passed the Android import/startup/APK export pipeline; the consolidated PR #8 requires its own CI run and the owner's single comprehensive physical acceptance before merge. Final original art, animation and collision-aware terrain remain broader v1 tasks.


## Regional guide narrative integration batch (PR #8 candidate)

Branch `v1/regional-world-environments` consolidates PR #6's five procedural regional environments and distinct enemy placements with localized guide names, 15 region-specific dialogue lines, and primary/backup save validation hardening. It reuses the existing quest stages and gameplay save schema v4; the outer save envelope remains v2. No migration, new dependency, online service or additional runtime permission is introduced. PR #6 was closed as superseded, not merged; its Run #59 passed on the original environment source. Run #70 passed on commit `5c43fa0`; Run #71 passed the repeated backup-rotation and malformed envelope tests. Gameplay-state loading now validates types and clamps progression, inventory and enemy fields. Run #74 passed a dedicated gameplay-state harness alongside the save regression suite. The owner's single physical acceptance remains scheduled for 24:00 IST on 4 December 2026.


### Save integrity hardening (PR #8 candidate)

The save manager validates primary and backup envelopes consistently before returning data to gameplay. It rejects unsupported envelope versions, malformed player coordinates, invalid shard arrays and non-dictionary gameplay payloads; invalid primary saves fall back only to a valid backup. Legacy envelope v1 continues to initialize an empty gameplay state. Run #70 passed the initial expanded suite. Run #71 passed repeated backup-rotation and malformed-coordinate/shard/gameplay-payload recovery cases. A second headless harness now exercises malformed gameplay-state fields, numeric bounds and valid-state preservation; Run #74 is validating it. The implementation does not rewrite or delete existing user data.


## Offline security and privacy baseline (PR #8 candidate)

A first engineering security/privacy review is documented in `docs/SECURITY-PRIVACY-REVIEW.md`. It records the offline runtime boundary, local data inventory, save validation controls, known residual risks and release gates. A headless offline/privacy policy test checks the Android Internet permission, package identity, landscape/arm64 export settings, absence of autoload services, and prohibited network/analytics/advertising API markers in runtime scripts. Run #76 passed this guard with the full Android export pipeline. Follow-up hardening rejects non-finite player coordinates and non-integral/string schema versions. CSV fields containing commas are now quoted to prevent runtime translation truncation; a regression harness checks exact two-column parsing, key parity and placeholder counts. Run #85 completed successfully with the expanded save/localization suite and Android APK export. Run #86 adds rejection of fractional gameplay-state schema versions. Final release-manifest and dependency review remain open.


## Additional save and localization regression coverage (PR #8 candidate)

The save manager now refuses to persist player coordinates containing positive/negative infinity or NaN, and its shared numeric validator rejects non-finite values when reading primary/backup envelopes. The save regression harness covers finite-number acceptance, non-finite rejection and verifies rejected input does not create a save file. A localization harness now verifies both supported CSV headers, unique keys, matching English/Russian key sets, non-empty translations and matching format-placeholder counts. Run #80 is validating these additions together with the complete Android export pipeline.


## Save-envelope and localization correctness follow-up (PR #8 candidate)

Save-envelope schema versions are now required to be finite integral numeric values; strings, fractional values and unsupported versions are rejected. The save regression suite covers these cases and confirms NaN/infinite coordinates cannot create a save. Both locale CSV files now quote comma-containing values so Godot's CSV parser preserves the complete translation in the second column. The localization harness rejects malformed extra columns and verifies unique keys, locale parity, non-empty values and matching placeholder counts. Run #85 passed the latest combined save/localization candidate tests and uploaded the APK. Run #86 validates strict gameplay-state schema version handling.


Run #85 completed successfully, including post-job cleanup. Artifact: `eternia-gate0-debug-apk`, ID `15693474172`, size 28,093,165 bytes, SHA-256 `690fdda65f71f638627f4fe37b2ec81034a955ca04b03edafe7bf1d2a1fca658`, expires 10 December 2026.

Run #87 completed successfully on commit `8b501734eff4052d618aff245860d5ae97d54122`. All 17 workflow steps passed, including Godot import/startup, save-manager regression, gameplay-state validation, localization parity/CSV parsing, offline/privacy policy, Android debug APK export and artifact upload. Artifact ID `15694428207`, size 28,093,284 bytes, SHA-256 `3febb55d4c08a7d4c77fc120bae1df031d4639f589bd75c41980be219d7baa1f`, expires 10 December 2026.


## Gameplay schema version strictness follow-up (PR #8 candidate)

Gameplay-state loading now rejects fractional schema versions as well as nonnumeric/non-finite versions, rather than truncating them to an integer. The gameplay-state regression harness includes a fractional-version fixture. Run #86 validates this additional hardening with the Android build pipeline.


## Strict integer gameplay-state validation follow-up (PR #8 candidate)

Gameplay-state integer fields (level, XP, XP threshold, health, quest stage, defeat count, equipment tiers, inventory quantities and enemy health) now reject fractional numeric values and fall back safely instead of silently truncating them. The gameplay-state regression harness adds fractional fixtures across progression, equipment, inventory and enemy health. Code commits: `ae99664b58dbab4ca63f6d5e64455c0c15b3712f` and `28ca9d50ecb88c2171cb18bbbc12e2e6d2b96a35`. Run #89 and Run #90 were cancelled by newer commits under workflow concurrency; neither cancellation is a code failure. Run #95 is validating the complete latest source and regression-test candidate, including fractional integer fields, shard-list integrity and save-file size limits; its result is pending.


## Local save envelope resource and identifier bounds (PR #8 candidate)

The save reader now rejects local JSON save files larger than 256 KiB before parsing. The collected-shard list is limited to the five shard IDs defined by the current game, rejects duplicate/unknown IDs and retains backup recovery for invalid primary payloads. Regression fixtures cover oversized payloads, unknown identifiers, duplicates and over-limit shard arrays. The final code candidate is commit `734bdda435e7f7cc7f6dffb33b89bc594969245a`; Run #95 is in progress.


## Run #95 and follow-up save-write validation — 3 December 2026

Run #95 (`47057987158`) completed successfully against candidate `734bdda435e7f7cc7f6dffb33b89bc594969245a`. All 17 workflow steps passed, including Godot import/startup, save-manager regression, gameplay-state regression, en-IN/ru-RU localization checks, offline/privacy policy, Android debug APK export and artifact upload.

Artifact: `eternia-gate0-debug-apk`, ID `15696355626`, size 28,095,408 bytes, SHA-256 `00fce33bb92dbedc38abe642c4efc05af0f2d1eb7c854c060d24bdef79eaad3a`, expires 10 December 2026.

After Run #95, save-write validation was tightened further: invalid shard identifiers and duplicate shard entries are rejected before touching the temporary or primary save; serialized payloads larger than 256 KiB are rejected before writing. Regression cases verify that invalid shard input and oversized gameplay payloads leave the existing primary save byte-for-byte unchanged. These follow-up commits are `ec6bfd3eda74f8183f3780857308a6c5d61cd1b8` and `1790c4d3858e632286351be7ec3a3d7bcfc4d88b`. A new workflow run for these latest writes has not yet been observed; these additions are implemented but not yet CI-validated.


## Engineering continuation — 3 December 2026 (current candidate)

The follow-up save-write safeguards are now CI-validated. Run #97 (`47063275108`) completed successfully on commit `1790c4d3858e632286351be7ec3a3d7bcfc4d88b`: all workflow steps passed, including Godot import/startup, save-manager recovery and invalid-write preservation tests, gameplay-state validation, English/Russian localization, offline/privacy policy, Android debug APK export and artifact upload. Artifact ID `15697966631`, size 28,096,048 bytes, SHA-256 `013403b4d947c56f358b71e23248aa3681d5b18f20f0ff5801bca6c2e8bd0d47`, expires 10 December 2026.

The gameplay candidate then gained a 10-second active-play autosave interval and save requests on Android application pause, window close and scene exit. Existing event-triggered saves remain in place. The security/privacy review now documents the autosave behaviour and the residual possibility of losing progress created after the last successful save if the process or device terminates unexpectedly.

A new headless main-UI regression harness checks right-side joystick/control separation, viewport bounds, inventory and journal modal pause/resume, and joystick input suppression while a modal is open. The joystick direction handler explicitly rejects input when gameplay is inactive, paused or an overlay is visible. The Android workflow now includes this test as a separate step.

Runs #100–#102 were cancelled by newer commits under the branch's concurrency policy; they are not test failures. Run #103 (`47083078539`) is the current validation attempt on commit `75a9441a3dba3fbca63d154ce893ae5e22a437fb`. Its workflow includes the new main-UI test and the full Android export sequence. Do not treat this candidate as CI-passed until Run #103 completes successfully.

The PR remains open and unmerged. The owner's one comprehensive phone/tablet acceptance remains scheduled for 24:00 IST; no interim physical acceptance is requested.


## Main UI harness correction — 3 December 2026

Run #103 (`47083078539`) exposed a test-harness API mistake, not a runtime gameplay defect: the test script extends SceneTree, which does not provide Node.get_tree(). The four pause assertions were corrected to use SceneTree's built-in `paused` property in commit `ed2b7918b37c75073e761521fb8fc76cad09876f`. All earlier Run #103 stages passed through the gameplay-state harness; the responsive-controls/modal test stopped the workflow before localization, offline-policy and APK export stages. Run #104 (`47083310680`) is now validating the corrected harness and full workflow. The PR remains open and unmerged pending that result and the scheduled 24:00 IST physical acceptance.


## Run #104 success and expanded persistence regression — 3 December 2026

Run #104 (`47083310680`) completed successfully on code commit `ed2b7918b37c75073e761521fb8fc76cad09876f`. All 17 substantive workflow steps passed, including project import/startup, save recovery and write-preservation tests, gameplay-state validation, responsive controls/modal overlay tests, English/Russian localization, offline/privacy policy, Android debug APK export and artifact upload. Artifact ID `15706119248`, size 28,102,878 bytes, SHA-256 `fe24bedb1bcf06b9784068801fcc267aed050c38fd4f2ba76145c4052c778cf2`, expires 10 December 2026.

The main UI regression harness has now been extended to exercise the 10-second active-play autosave threshold and Android application-pause save notification, in addition to joystick/control separation, viewport bounds, inventory/journal modal pause/resume and joystick input suppression. These additional tests are committed in `6f2eec92276041835738c187dd6b77fc3899b32c`; a fresh workflow run is required before claiming these new assertions pass.

PR #8 remains open and unmerged. The current code and UI harness remain subject to the single comprehensive phone/tablet acceptance scheduled for 24:00 IST.


## Run #106 success and mobile lifecycle input hardening — 3 December 2026

Run #106 (`47107311378`) completed successfully on commit `6f2eec92276041835738c187dd6b77fc3899b32c`. All 17 substantive workflow steps passed, including the expanded UI regression for active-play autosave and Android application-pause persistence, save recovery/write guards, gameplay validation, localization parity, offline/privacy policy and Android debug APK export. Artifact ID `15719692067`, size 28,103,755 bytes, SHA-256 `512f3af3cca116d8ff154c28e9c54885861ebe06e74bf8b2a4350458f7b03f28`, expires 10 December 2026.

A further lifecycle edge case was addressed after Run #106: Android may suspend the app while a touch pointer remains active. The main scene now clears player movement on application pause and resume; the joystick clears its active touch/mouse pointer and recentres when the app pauses or the window loses focus. The UI regression now simulates stale pointer state and verifies that pause/resume cannot leave movement stuck. These follow-up changes are committed in `f52481709b9968513b932a23829f5058b4789c2c`, `6a847615578d4174e8d9b912b2d125503be40469` and `8fd68a635dc0cb171d3c8e4b71c7640f11ea737a`; a fresh workflow run is required to validate them.


## Run #109 success — mobile lifecycle regression validated

Run #109 (`47107624880`) completed successfully on code commit `8fd68a635dc0cb171d3c8e4b71c7640f11ea737a`. All 17 substantive workflow steps passed, including the new tests for:
- 10-second active-play autosave and recovery of the saved state.
- Android application-pause save of the latest player coordinates.
- Clearing player movement on application pause and resume.
- Clearing stale joystick touch/mouse pointer state and recentering the stick on pause.
- Existing responsive control separation, modal pause/resume and joystick suppression.

Localization parity, offline/privacy policy, Android debug export and artifact upload also passed. Artifact ID `15720247176`, size 28,104,695 bytes, SHA-256 `d46e5e401e6d3324ade6d10af4db103a73c2336d887648c7f0516f3be8f60506`, expires 10 December 2026.

This validates the mobile lifecycle follow-up code candidate. The subsequent documentation-only updates do not alter runtime code. PR #8 remains open and unmerged pending tonight's comprehensive physical acceptance.


## Gameplay economy regression expansion — 3 December 2026

The gameplay-state test harness has been expanded to cover XP threshold progression and level-up ration rewards, weapon/armour upgrade eligibility and material deductions, insufficient-material rejection, field-ration healing, full-health no-waste behaviour and empty-inventory rejection. These are regression-only additions in commit `638e2441552c02fb46aa43700de975375a61febe`; their first CI result is pending. Existing combat, enemy pursuit, regional quest loop and save-validation coverage remains in place.


## Gameplay economy harness correction — 3 December 2026

Run #110 (`47107981846`) reached the gameplay regression harness after project import, startup and save-manager tests passed. It exposed a duplicate local variable declaration (`armor_systems`) in the newly added economy tests. The test-only naming collision was corrected in commit `766ce676fff2df46f403ddfdf9bca2c5a031e707`. Run #110 did not validate the new economy assertions and stopped before UI, localization, offline-policy and APK export steps. The corrected test is awaiting a fresh CI run.


## Run #111 success — gameplay economy regression validated

Run #111 (`47108254797`) completed successfully on code commit `766ce676fff2df46f403ddfdf9bca2c5a031e707`. All 17 substantive workflow steps passed, including the corrected gameplay economy regression harness, project import/startup, save recovery and write-preservation tests, responsive controls/modal/mobile lifecycle tests, English/Russian localization parity, offline/privacy policy, Android debug APK export and artifact upload.

Artifact ID `15720082924`, size 28,106,291 bytes, SHA-256 `fc86ef6842220ad2dbe37e0d2f9d33cc274cb302e339d2d4de60fb74791a3bfb`, expires 10 December 2026.

The validated economy assertions include XP threshold progression and level-up ration rewards, weapon/armour upgrade eligibility and material deductions, insufficient-material rejection, field-ration healing, full-health ration preservation and empty-ration rejection.

A further test-only expansion now covers maximum equipment-tier rejection, armour material deductions, multiple level-ups from one XP grant, and enemy defeat rewards (XP, Continuum Dust, Shard Fragments and defeat counter). These additions are committed in `748e888d11eb97de31b0a61869754b423e57905f` and await a fresh workflow run.


## Further economy and dual-side joystick regression expansion — 3 December 2026

After Run #111 passed, additional gameplay assertions were added for maximum weapon/armour tier rejection, exact armour material deductions, multi-level XP awards, and enemy defeat rewards (XP, crafting materials and defeat count) in commit `748e888d11eb97de31b0a61869754b423e57905f`.

The main UI regression now also checks the left-side joystick layout for viewport bounds and separation from attack, interaction and ration controls, then restores the right-side configuration for the remaining tests. This addition is committed in `081059083d67d8791e8807643b998b7214866335`.

Both follow-up test expansions require fresh CI validation. No runtime gameplay changes were made in this test-only batch.


## Run #113 success — economy and dual-side controls regression

Run #113 (`47108810553`) completed successfully on commit `081059083d67d8791e8807643b998b7214866335`. All substantive workflow stages passed: Godot import/startup, save recovery and gameplay-state validation, responsive controls/modal overlays, English/Russian localization, offline/privacy policy, Android debug APK export and artifact upload.

Artifact ID `15718984178`, size 28,107,231 bytes, SHA-256 `849d629832f8682444bc1be08a2440a9b8f28c08e3f2372458c48825b80fecdc`, expires 10 December 2026.

The test expansion verified maximum equipment-tier rejection, exact armour material deductions, multi-level XP awards, enemy defeat rewards and defeat counter, plus left-side joystick viewport bounds and separation from attack/interact/ration controls. Existing right-side checks remain in place.

A further test-only batch now covers portal sealing before the encounter is cleared, region-scaled Frostveil enemy rewards, and minimum one-point enemy contact damage at maximum armour tier. Commit: `622fcc327ee5d331c915ef2009ab2de529d4b769`. Fresh CI validation is pending.


## Additional movement and interaction regression coverage — 3 December 2026

The gameplay regression harness now additionally checks that the portal remains sealed until the regional encounter is cleared, Frostveil enemy defeat rewards scale correctly, and maximum armour still respects the minimum one-point contact-damage rule. These assertions are committed in `622fcc327ee5d331c915ef2009ab2de529d4b769` and are awaiting Run #114.

The main UI regression now checks that diagonal virtual movement is normalized to the configured 250-unit player speed, preventing diagonal movement from being faster than cardinal movement. Commit: `f8424847ddc35a99d59c84b561bba654bdcc6b09`. This test-only change awaits a fresh workflow run.


## Engineering checkpoint — 3 December 2026

PR #8 remains the consolidated v1 candidate and is intentionally unmerged pending the single owner physical acceptance session at 24:00 IST. The most recent fully successful complete Android workflow remains Run #120 (47112742255); it validated the staged-save flush/read-back and cleanup work, but predates the exact staged-payload comparison and world-boundary regression additions. Run #126 (47115109160) failed at a whole-Dictionary read-back assertion after successful project import and startup; the assertion was corrected to validate the envelope schema, coordinates, shard identifiers, gameplay state and timestamp as separate fields in commit 40fc5fb778abf48f6a1efc2672f7cc2aefb14a98. A fresh full Android workflow is in progress for that correction. Do not treat Run #126 as a pass, and do not merge PR #8 until the fresh workflow and physical acceptance both pass.


## Fresh CI and accessibility checkpoint — 3 December 2026

Run #126 (47115759018) completed successfully on source commit 40fc5fb778abf48f6a1efc2672f7cc2aefb14a98. All 17 substantive workflow stages passed, including save recovery/legacy compatibility, gameplay validation and bounds, responsive UI/modal regression, localization parity, offline/privacy checks, Android APK export, manifest audit and artifact upload. Artifact ID 15725891110 (28,110,287 bytes), SHA-256 28a17129a68f1b1dac6405030bf045d1e09c83e52888a5c39736c7dc13535621, expires 10 December 2026.

After that successful run, accessibility improvements were committed to PR #8: Escape/Back closes inventory/journal overlays, toggles the pause menu, and restores focus to the appropriate HUD/menu control; the main controller remains input-responsive while the scene tree is paused. The corresponding UI tests were added. Latest branch head is b3ef62f485a3cfef93bdad840891ab0e6c5c3cd8. No workflow run is currently associated with this head, so these latest changes remain unvalidated by CI. PR #8 remains open and unmerged pending fresh CI and the scheduled 24:00 IST physical acceptance.


The accessibility follow-up was further hardened after code review: because the main controller now processes input while paused, its gameplay update explicitly returns whenever the SceneTree is paused. The UI regression also verifies that enemy simulation does not advance while an overlay is open. This correction is committed on the candidate branch, but—as with the keyboard-navigation work—it remains pending a fresh workflow run.


## Accessibility CI and focus-restoration follow-up — 3 December 2026

Run #133 (`47116657547`) completed successfully on commit `a319c2e21ef110c039f014a1582e03e6b39960ea`. All workflow steps passed: Godot import/startup, save recovery and legacy compatibility, gameplay validation/bounds, responsive controls and modal pause simulation, English/Russian localization, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload. Artifact ID `15725987893`, size 28,112,014 bytes, archive digest `sha256:b1652b319e3f3cb99e5e0c5af6c3bb982f480f124c675c00cb238f9ba78bbd66`, expires 10 December 2026.

The latest passing run includes the keyboard Escape handling, focus movement to modal/pause controls, focus restoration logic and the paused-gameplay simulation guard. It predates the additional explicit focus-owner assertions committed in `4f32ed9b6e7faa8c6d38a07c12fc60c243bb3b0a`. A fresh workflow run for that test-only expansion is pending. PR #8 remains open and unmerged pending fresh CI for the current head and the single comprehensive phone/tablet acceptance at 24:00 IST.


## Focus restoration CI result — 3 December 2026

Run #134 (`47117354783`) completed successfully on commit `4f32ed9b6e7faa8c6d38a07c12fc60c243bb3b0a`. All 17 substantive workflow stages passed, including Godot import/startup, save recovery and legacy compatibility, gameplay validation/bounds, responsive controls and modal overlays, English/Russian localization, offline/privacy policy, Android debug APK export, APK manifest audit and artifact upload.

The expanded UI test explicitly asserted focus ownership when inventory/journal overlays open and close, when Escape dismisses either overlay, when the pause menu opens, and when Escape resumes gameplay. Artifact ID `15727027153`, size 28,112,654 bytes, archive digest `sha256:fcf42a54bbebc1c7efaa0ddca7666e5da62755a1fea5174bdbc266482155043b`, expires 10 December 2026.

The tested commit precedes two documentation-only commits on the PR branch. Current PR head is `6a136ea61071c6978781fa83794353e73920bade`; no runtime or test source changed after the successful run. PR #8 remains open and unmerged pending the single comprehensive 24:00 IST on 4 December 2026 physical acceptance.


## Android Back navigation regression follow-up — 3 December 2026

After Run #134 passed the Escape/focus-owner assertions, the UI regression suite was extended to exercise the Android Back key explicitly: Back closes the inventory overlay and restores focus to its opener; Back during gameplay opens the pause menu and focuses Resume; Back from the pause menu resumes gameplay and restores focus to the pause HUD control. Test commit `cc7157224c3c74fcb967484e1b7f81741af589ea`. GitHub Actions Run #135 (`47118608936`) was observed queued for this exact commit. Its result is pending; no validation claim is made yet.


## Run #137 success — Android Back title-screen guard — 3 December 2026

Run #137 (`47121264419`) completed successfully on commit `a788b17ea889bc3205313962143b27c40aaff01c`. All 17 substantive workflow stages passed: Godot import/startup, save recovery and legacy compatibility, gameplay-state validation and world bounds, responsive controls and modal overlays, English/Russian localization parity, offline/privacy policy, Android debug APK export, packaged APK manifest audit and artifact upload. The added UI regression verifies that Android Back on the title screen does not enter gameplay, set pause state or open an overlay. Artifact `15731686465`, size 28,113,729 bytes, archive digest `sha256:3b896a1333ca673922902323e4f0c1151c5166c1fb682f5fbb2083618c2a39df`, expires 10 December 2026. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the single comprehensive physical acceptance at 24:00 IST.


## Title-screen save preservation hardening — 3 December 2026

Source review identified that application-pause and window-close lifecycle notifications could invoke the save routine while the title screen was active. Because the in-memory player/gameplay objects still existed, this could replace an existing journey save with title-screen state. The save routine now returns unless a journey is active; new-journey startup activates gameplay before writing the initial save. The UI regression harness seeds a distinct existing save, simulates application pause on the title screen, and asserts byte-for-byte preservation, then verifies that starting a new journey persists its initial state. Runtime commit `7eff471450441ea8db7f7f0923ff504aac9a550d`; test commit `3e714fef4cede2bdc6201dd3b9eeb4e998711378`. Fresh Android workflow validation is pending; no pass is claimed. PR #8 remains open and unmerged pending CI and the scheduled 24:00 IST physical acceptance.


## Paused-overlay joystick input isolation — 3 December 2026

Follow-up mobile-input review found that the joystick's global input callback relied on visibility and the main controller's direction guard; an input pointer could still be acquired while an inventory/journal modal was active. The joystick now explicitly rejects input while the SceneTree is paused and clears touch/mouse pointer state and its visual offset. Regression coverage injects touch and mouse input while the inventory overlay is paused and asserts no pointer remains active and the knob stays centered. Runtime commit `a505ecb69be475cd4f3691ccd6f6aacbae5eb54c`; test commit `196cf3c1212f1b6363756f642d6d8e1b5cc01b5c`. Fresh CI validation is pending. PR #8 remains open and unmerged pending full CI and 24:00 IST physical acceptance.


## Run #141 — title-screen save preservation and paused-overlay joystick isolation passed — 3 December 2026

Run #141 (`47126837232`) completed successfully on code/test commit `196cf3c1212f1b6363756f642d6d8e1b5cc01b5c`. All 17 substantive workflow stages passed, including Godot import/startup, save recovery and legacy compatibility, gameplay-state validation and bounds, responsive controls/modal overlays, English/Russian localization parity, offline/privacy policy, Android debug APK export, packaged APK manifest audit and artifact upload. The UI regression validates that title-screen application pause preserves an existing save byte-for-byte, that a new journey writes its initial state, and that touch/mouse joystick pointer state is rejected/cleared while an overlay pauses gameplay. Run #140 (`47126636099`) was cancelled by the newer run and is not a failure. Artifact `15733061048`, 28,115,098 bytes, archive digest `sha256:f580b724417b94ae057fe6fa1a4cd3d7208663096a1cdf9395ecec4bdd0041ec`, expires 10 December 2026. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the single comprehensive physical acceptance at 24:00 IST.


## Run #142 — title-screen idle-save preservation passed — 3 December 2026

Run #142 (`47127856634`) completed successfully on test commit `6694005a0966943b7b4d17848cd31cd038a09bd9`. All 17 substantive workflow stages passed, including the full save/gameplay/UI/localization/offline-policy regression suite, Android debug APK export and packaged manifest audit. The added test simulates 30 seconds of title-screen idle processing followed by an explicit save request and confirms the existing journey save remains byte-for-byte unchanged. This complements the Run #141 application-pause preservation and initial-new-journey persistence checks. Artifact `15733611821`, size 28,115,318 bytes, archive digest `sha256:136c8d09e9846c5bec63f5f39fdf3204037481bdfa68dccd1262bffdd4c7bd68`, expires 10 December 2026. This remains a debug validation APK, not a production-signed release.


## Run #143 — settings regression exposed a localized control-layout defect — 3 December 2026

Run #143 (`47128623601`) failed at the main UI test stage. Import/startup, save recovery and gameplay-state validation passed. The failure was specifically the right-side joystick horizontal-clearance assertions for the interaction and ration controls after the test selected Russian locale. The longer localized button labels expanded the controls beyond the assumed fixed horizontal gap; this is a genuine UI layout defect, not a settings persistence failure. Subsequent localization, offline-policy, APK export and manifest stages were skipped because the UI stage failed. No APK artifact was produced.

Corrective implementation: right-side control-column X position is now calculated from the maximum measured width of the attack, interaction and ration controls, leaving an 18 px gap before the joystick. Added explicit rectangle-intersection assertions for all three controls against the joystick hit area. Commits: runtime `681100c0c7d9ed997719e429850991b11c715414`; test `552a560ac3d84ac9afe0a77b72637c2c331b19f4`. Fresh CI validation is pending; no pass is claimed for this correction yet.


## Localized control sizing follow-up — 3 December 2026

The first Run #143 correction used the current button rectangle width, which did not explicitly guarantee that a translated label's combined minimum width was represented in the layout calculation. The implementation was strengthened: each right-side action button now sizes itself to the maximum of its configured minimum and `get_combined_minimum_size().x`; the control column is positioned using the widest measured button and retains an 18 px clearance from the right-side joystick. Regression assertions now verify non-intersection, label-fit sizing, and viewport boundaries in both English and Russian. Runtime commit `d6830cb6eb08f532677e33400a38d4810333d8ca`; test commit `19aeec6301d885f38195e55fa8aa74abd13dc454`.

Fresh full workflow Run #148 (`47130244055`) was automatically created by the source push on the updated test commit. At documentation update time it was in progress during Android SDK setup; no result or artifact is claimed yet. The run includes settings fallback/persistence, both-locale right-side control geometry, save/gameplay/UI/localization/offline checks, Android export and manifest audit. PR #8 remains open and unmerged pending completed CI and the scheduled 24:00 IST physical acceptance.


## Run #148 harness correction and HUD layout regression — 3 December 2026

Run #148 (`47130244055`) validated project import/startup, save recovery and gameplay-state checks, then failed during UI-test script parsing because a helper on the `SceneTree` test runner called `get_viewport()` (a `Node` method). This was a test-harness API error introduced by the new viewport-boundary assertion; it was not a game runtime failure. The helper now resolves the viewport through `get_root().get_viewport()` in commit `eb6b273dbd279489bd352d94c4920a41db409b4a`.

A separate HUD source review found the Pause button sharing the same right-side area as progress/objective information. The Pause control is now positioned beside the language control on the left, and the objective panel is shifted down to maintain an 8 px vertical gap below progress. Added regression assertions for non-overlap among language, Pause, progress and objective controls, plus Pause viewport containment. Runtime commit `6d04b0f64f14f804b86ee0262891b11fc30debef`; test commit `64de86b004b13f878d4e373c0c9c1edcfefb740c`.

Run #149 (`47130578042`) was cancelled by the newer source/test push during Android SDK setup; it is not a code failure. Run #150 was superseded/cancelled by the subsequent test-harness correction. Fresh Run #151 (`47130637914`) is now in progress on the corrected test commit `eb6b273dbd279489bd352d94c4920a41db409b4a`. At last check, checkout and Java setup passed and Android SDK setup was in progress. No full pass or APK artifact is claimed yet.


## Run #151 — localized control and HUD regressions passed; Android debug artifact produced — 3 December 2026

Run #151 (`47130637914`) completed successfully on source/test commit `eb6b273dbd279489bd352d94c4920a41db409b4a`. All 17 substantive workflow stages passed: Android toolchain setup, Godot import/startup, save recovery/legacy compatibility, gameplay-state validation, responsive controls/modal UI, settings fallback and persistence, English/Russian layout and localization parity, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload.

The UI suite now verifies that right-side localized attack/interaction/ration controls are sized to their combined minimum width, do not intersect the joystick hit area, and remain inside viewport boundaries in both supported locales. It also verifies non-overlap between HUD language, Pause, progress and objective controls. Runtime changes: `d6830cb6eb08f532677e33400a38d4810333d8ca`, `6d04b0f64f14f804b86ee0262891b11fc30debef`; tests: `19aeec6301d885f38195e55fa8aa74abd13dc454`, `64de86b004b13f878d4e373c0c9c1edcfefb740c`, and SceneTree viewport helper correction `eb6b273dbd279489bd352d94c4920a41db409b4a`.

Artifact `15733624167` (`eternia-gate0-debug-apk`), size 28,118,018 bytes, archive digest `sha256:e41356e172919d28bd2b70a69e18ad12c641b67c31685000b30a6b3b7a1a9d4c`; expires 10 December 2026. The packaged APK manifest audit passed: application ID `com.eternia.game` and label `ETERNIA` verified, `android.permission.INTERNET` absent. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the 24:00 IST comprehensive physical acceptance and final release gates.



## Engineering update — 3 December 2026

### Run #154 — passed
- Run ID: `47134881010`; tested source/test commit: `fb5eabae955b4ae671fa5c6568b73c3a7f7ef9af`.
- All 17 substantive Android workflow stages passed, including the new deterministic save backup-finalization failure regression.
- The test verified safe rejection when the backup destination cannot be replaced, byte-for-byte preservation of the existing primary save, and cleanup of both staged temporary files.
- Artifact: `15739956887`, 28,118,951 bytes; archive digest `sha256:db8765901d2f753c5ba86ac9303e0afb83a23ec0fd0dc6e37dc81f14c1df2dc5`; expires 10 December 2026.
- Packaged manifest audit verified `com.eternia.game`, label `ETERNIA`, and absence of `android.permission.INTERNET`. Debug validation artifact only; not production-signed.

### Interim project icon
- Added original vector project icon `project/assets/eternia_icon.svg` and registered it through `config/icon` in `project/project.godot`.
- Offline/privacy regression now asserts icon registration and bundled SVG presence.
- This is an interim engineering icon to remove the missing-project-icon export warning. Final store branding, adaptive/launcher icon review and screenshots remain pending.

### Run #156 — current validation
- Run ID: `47135539516`; source/test commit: `ca9f9a96228f281f2f1baea1ec842f30e3fd8969`.
- Fresh Android workflow triggered for icon import, project initialization, policy assertion and APK export validation.
- Status at this update: in progress during Android export-component installation. No pass or artifact is claimed for Run #156 until it completes.

### Merge and physical acceptance guard
- PR #8 remains open and unmerged.
- The one comprehensive phone/tablet physical acceptance remains scheduled for 24:00 IST. Do not request interim device acceptance.



## Run #156 — project icon and full Android gate passed — 3 December 2026

Run #156 (`47135539516`) completed successfully on source/test commit `ca9f9a96228f281f2f1baea1ec842f30e3fd8969`. All 17 substantive workflow stages passed, including project import, startup smoke test, save recovery/legacy compatibility, gameplay-state validation, responsive/modal UI, English/Russian localization parity, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload.

The newly registered vector project icon imported successfully. The exported APK contains generated launcher icon resources, and the manifest identifies `ETERNIA` with package `com.eternia.game`. The packaged audit again verified that `android.permission.INTERNET` is absent. No missing-project-icon warning was observed in the successful export log. This validates the interim engineering icon, not final store-branding acceptance.

Artifact: `15738864080` (`eternia-gate0-debug-apk`), 28,358,936 bytes; archive digest `sha256:904f59287d7ab36982cf7ee9eb03aca431794895b73a532061687d9bdd4f73a8`; expires 10 December 2026. Debug validation APK only; not production-signed.

PR #8 remains open and unmerged pending the single 24:00 IST on 4 December 2026 physical acceptance and remaining release gates.


## Run #157 — packaged launcher-icon assertion passed — 3 December 2026

Run #157 (`47136612138`) completed successfully on workflow commit `7db1c9bb7ce3816170a7068fe7d337fbf7b661a6`. All 17 substantive Android workflow stages passed, including Godot import/startup, save recovery and legacy compatibility, gameplay-state validation, responsive controls/modal UI, English/Russian localization, offline/privacy policy, Android debug APK export, packaged APK manifest audit and artifact upload. The manifest audit now additionally requires at least one `application-icon` resource in `aapt dump badging` output; the exported APK satisfied that assertion.

Artifact `15738773526` (`eternia-gate0-debug-apk`), 28,358,940 bytes; archive digest `sha256:ad45bd9ee10ca75d551472ad02dcb6f6cac5f823ef4743b8675319d9418d4ca0`; expires 10 December 2026. This is a debug validation APK, not a production-signed release and not final store-branding approval. PR #8 remains open and unmerged pending the owner's single comprehensive 24:00 IST physical acceptance and remaining release gates.


## Android launcher manifest verification — 3 December 2026

Run #158 (`47137741099`) completed with a failure isolated to an `aapt dump badging` assumption: the Godot APK exposed its launcher entry through an `activity-alias`, so badging did not print `launchable-activity:`. APK export and all preceding source/test stages passed. The manifest was inspected directly. Run #159 (`47138584203`) passed all 17 substantive stages on commit `9b9a88334e22eb2c3bdc53ee1c31d08e87d7a1d6`. The packaged manifest confirmed an exported launcher alias targeting `com.godot.game.GodotApp` with MAIN and LAUNCHER intents; package `com.eternia.game`, label `ETERNIA`, icon resources and absence of INTERNET permission were also verified. APK SHA-256: `9505e7bf3e31763db126bd8466e9ef92ce8cd0687cc5f70761270f4a57546648`. Artifact ID `15744510072`; archive SHA-256 `1d8a47a56dca7b67ef73af02bbf0c2f730adafda286a0609c4c9dee8fb7bdb5e`; expires 10 December 2026. This remains a debug validation build, not a production-signed release.

A further regression guard now checks that the launcher `activity-alias` itself is exported and targets the Godot application activity, in addition to requiring MAIN/LAUNCHER intents. Run #160 (`47139101286`) is validating this precision assertion; no result is claimed until completion. PR #8 remains open and unmerged pending the single 24:00 IST physical acceptance and release gates.


## Run #160 — exported Godot launcher-alias assertion passed — 3 December 2026

Run #160 (`47139101286`) passed all 17 substantive workflow stages on commit `a43004be58b54a37adf8e2484b8cc6b5b2bbb9d5`. The Android manifest audit now structurally verifies that the Godot launcher `activity-alias` is exported, targets `com.godot.game.GodotApp`, and carries MAIN/LAUNCHER intents. It also verifies application ID `com.eternia.game`, label `ETERNIA`, packaged launcher icon resources and absence of INTERNET permission. Save recovery, gameplay validation, UI/modal controls, localization and offline/privacy suites all passed; Android debug APK export and artifact upload succeeded.

APK SHA-256: `6c573a7612eccc6e8bb12efd4eb631ae705dd41c11b96e01dcaed4e2241780ab`. Artifact ID `15742960692`, size 28,358,944 bytes; archive SHA-256 `866e143044b30ae5ada93abea3f81f29fb49af22f896576f102020d6dd1b144a`; expires 10 December 2026. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the owner's 24:00 IST physical acceptance and remaining release gates.

## Run #164 — pause isolation, player bounds and Android release-surface validation passed — 3 December 2026

Run #164 (`47141494133`) completed successfully against PR #8 head `7ab47905f43c53a6b93261a79b7ab6f4c356acbe`. All 17 substantive workflow stages passed: Android toolchain setup, Godot project import/startup, save recovery and legacy compatibility, gameplay-state validation and world bounds, responsive controls/modal overlays, English/Russian localization, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload.

The latest runtime correction explicitly sets the player node to `Node.PROCESS_MODE_PAUSABLE` while the root input controller remains `PROCESS_MODE_ALWAYS`, preserving Escape/Back handling without allowing player simulation to advance while the SceneTree is paused. The regression suite also validates the right/bottom boundary fixture using a correct near-boundary starting coordinate. Run #164 therefore closes the previously pending automated validation for the pause-mode and boundary correction. Physical device acceptance remains outstanding and is reserved for the owner's single 24:00 IST session.

The packaged manifest audit verified application ID `com.eternia.game`, label `ETERNIA`, the exported Godot launcher activity-alias targeting `com.godot.game.GodotApp`, MAIN and LAUNCHER intents, a packaged launcher icon resource, and absence of `android.permission.INTERNET`.

Artifact: `15744568443` (`eternia-gate0-debug-apk`), 28,359,794 bytes; archive SHA-256 `aae8b29227574ae8fe7442e39ebd972cf34727b4a0599ad0b2b5faf1e242d6f2`; expires 10 December 2026. This is a debug validation APK, not production-signed. PR #8 remains open and unmerged pending the single comprehensive physical acceptance and remaining release gates.

## Integration tracker update — milestone 99 — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 99 | Run #164 pause-mode/player-boundary regression and Android manifest validation | Passed — all 17 substantive workflow stages; artifact `15744568443`; PR #8 remains unmerged pending the single 24:00 IST physical acceptance |

The three documentation-only commits following the tested source/test head record Run #164 evidence and lifecycle architecture. They do not change runtime code or tests. The last runtime/test commit remains `7ab47905f43c53a6b93261a79b7ab6f4c356acbe`; the preceding documentation tip was `65497f91c07e5b7086218f720eb26ee5ef3f57da`; this tracker update is committed as `aa265784c75a5b1723ccadfad806793c6d876846`.

## Integration tracker update — milestone 100 — gameplay save payload validation — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 100 | Reject malformed gameplay save payloads before staging writes | <badge>Run #166 passed</badge> — all automated validation and APK export stages succeeded |

The save manager now rejects non-empty gameplay payloads unless their schema version is a finite integer in the supported range 2–4. A recursive JSON-safety check rejects non-finite floating-point values, non-string dictionary keys and non-JSON Variant types before serialization or any temporary-file/backup operation. Empty gameplay dictionaries remain accepted for legacy/default call compatibility. New tests cover string, fractional and unsupported future schema versions, nested NaN, byte-for-byte preservation of the existing primary save, and absence of staged files after rejection. This change does not migrate, rewrite or delete existing saves.

## Run #166 — gameplay save payload integrity validation passed — 3 December 2026

Run #166 (`47145676411`) passed all 17 substantive Android workflow stages on source/test commit `95e284eb19e7e64b1436bf4b007cf80ae8772ec3`. In particular, the save-manager recovery/legacy suite passed with new regressions for string, fractional and unsupported future gameplay schema versions, nested NaN, byte-for-byte primary-save preservation and absence of staged files after rejected writes. Project import/startup, gameplay validation, responsive/modal UI, localization parity, offline/privacy checks, Android APK export and packaged manifest audit also passed.

Artifact `15747200784`, 28,361,433 bytes; archive SHA-256 `9d901a31e804af950526f58d007f69ad6a0a45c1a566d856ef7e62b41dca0ad9`; expires 10 December 2026. Debug validation APK only; not production-signed. Manifest checks verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource, and no INTERNET permission. Physical device acceptance remains scheduled for 24:00 IST; PR #8 remains open and unmerged.

## Integration tracker update — milestone 101 — gameplay-schema-aware backup recovery — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 101 | Reject primary save envelopes with malformed/unsupported gameplay-state schema and recover valid backup | Passed — Run #168 completed all 17 substantive workflow stages |

Source commit `7a2cea3797376d5dd719075c4fe92a381dae0219` applies the pre-write gameplay-state validator during save-file reads as well. This closes a recovery gap where a structurally valid envelope containing an unsupported gameplay schema could be accepted as primary, preventing fallback to a valid backup. Regression commit `e7dd87ff42d216245ae3b7157ebd0ae0ed6c6ef1` verifies that an unsupported gameplay schema in the primary causes recovery from the valid backup. Run #167 was automatically cancelled/superseded; Run #168 (`47146184462`) is the fresh validation run.


## Run #168 — gameplay-schema-aware backup recovery passed — 3 December 2026

Run #168 (`47146184462`) completed successfully against test commit `e7dd87ff42d216245ae3b7157ebd0ae0ed6c6ef1`. All 17 substantive Android workflow stages passed, including the regression that rejects a structurally valid primary envelope containing unsupported gameplay schema version 99 and recovers the valid backup. Project import/startup, save recovery and legacy compatibility, gameplay validation/bounds, responsive/modal UI, English/Russian localization, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload all passed.

Artifact `15747955436`, size 28,361,758 bytes; archive SHA-256 `a48f99b3e27e190100885ed8b49646e72762757c5ec6713daaaf8620ee788c19`; expires 10 December 2026. Manifest checks verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.

## Integration tracker update — milestone 102 — primary replacement failure cleanup — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 102 | Remove staged save temp file when final primary replacement fails; deterministic failure-injection regression | Passed — Run #172 completed all 17 substantive workflow stages |

Runtime commit `58c3be36619e07469c63a555aee320c1eccd6f36` now removes the staged primary temp file when the final atomic rename fails. Regression commits `39cd381632196446a3fb78094c6467a7d54a362d`, `93a8cdc5bb6b11d332ca1ac7dfc43bb5e35d27ef`, and `4702c742dcd4bb950bde741473a2e303482ffd37` simulate a blocked primary destination, verify that the staged temp file is removed and the destination blocker remains untouched, restore the original primary byte-for-byte, and harden test fixture cleanup. Fresh workflow Run #172 (`47153088243`) is pending; no validation pass is claimed.


## Run #172 — failed primary replacement cleanup passed — 3 December 2026

Run #172 (`47153088243`) completed successfully on test commit `4702c742dcd4bb950bde741473a2e303482ffd37`. All 17 substantive Android workflow stages passed. The new deterministic failure-injection test forced the final primary save replacement to fail by occupying the destination with a directory. The save was rejected, the staged `.tmp` file was removed, the blocker remained untouched, and the original save was restored and verified byte-for-byte. Existing save recovery, gameplay, UI, localization, offline/privacy, APK export and manifest audit stages also passed.

Artifact `15750960785`, size 28,362,696 bytes; archive SHA-256 `04745009bf46123d22ec3007d1bb8d5502c302b50dde8bdc7ff069131d7e1d14`; expires 10 December 2026. Debug validation APK only, not production-signed. The packaged manifest gate passed as part of the workflow.

## Integration tracker update — milestone 103 — compact landscape layout — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 103 | Keep title-menu controls visible and separate top utility controls from joystick at 915×412 landscape viewport | Passed — Run #178 validates the compact layout with an isolated 915×412 SubViewport |

Source commit `3a0c7e88a225c4ab689cf6d39cd42714610b0f48` now adapts title-menu vertical spacing to viewport height and shifts the top utility-control cluster away from a left-side joystick on compact landscape layouts. Regression commit `4a0679fb4292eb24cc119f43a7c219e6085e18e6` exercises a 915×412 viewport, all four title-menu controls, both joystick sides, utility-control intersections and viewport containment. Run #174 (`47153735964`) is in progress; no pass is claimed yet.


## Run #174 — compact-layout test harness correction — 3 December 2026

Run #174 (`47153735964`) passed project import/startup, save recovery, gameplay validation and bounds, then stopped at the responsive UI test because GDScript could not infer the type of `original_viewport_size` from the root viewport property. This was a test-harness parse error; the new layout assertions did not execute and no compact-layout pass is claimed. Corrected by explicitly declaring the saved viewport dimensions as `Vector2i` in test commit `257bdb2cfc2ef12ba9bb52bac3f13b489533ca51`. Run #175 (`47154033879`) is the fresh full Android workflow for this correction.


## Run #175 — compact landscape UI regression passed — 3 December 2026

Run #175 (`47154033879`) completed successfully on test commit `257bdb2cfc2ef12ba9bb52bac3f13b489533ca51`. All 17 substantive Android workflow stages passed. The responsive UI suite now includes a 915×412 compact landscape viewport, verifies all four title-menu controls remain within the viewport, and checks top utility-control separation from both left- and right-side joystick hit areas. Save recovery, gameplay/bounds, modal UI, English/Russian localization, offline/privacy, Android debug export and packaged manifest audit also passed.

Artifact `15751331161`, size 28,364,407 bytes; archive SHA-256 `a588c8b1816983d2a2cd35b2bf5d5d050ed361e3be8a103d624d74c3f7af695f`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 104 — compact viewport fixture precision — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 104 | Assert that the automated compact-layout fixture actually applies 915×412 dimensions and verify utility-control containment for both joystick sides | Passed — Run #178 exact-dimension assertion, title-menu non-overlap and left/right utility-control bounds passed |


## Integration tracker update — milestone 104 — compact viewport fixture precision — 3 December 2026

The compact landscape test now asserts the root viewport actually reports exactly 915×412 after resize, checks all title-menu controls against one another for overlap, and verifies right-side utility controls remain horizontally inside the viewport. Test commit `5ea15a13905394238b4b4cc3530d671ed0a7a04f`. Fresh Android workflow Run #176 (`47154491771`) is pending; no pass is claimed yet.


## Run #176 — compact viewport fixture correction — 3 December 2026

Run #176 (`47154491771`) passed import/startup, save recovery, gameplay validation and bounds, then failed the new exact 915×412 assertion. The headless test environment did not apply the requested size change through the root `Viewport.size` property. This exposed a false-positive risk in Run #175: its earlier layout assertions passed, but the viewport remained at its default dimensions, so Run #175 does not validate the compact-phone geometry. The test now resizes the root `Window.size` directly and checks the resulting visible viewport. Test commit `5cd33c8b1f8651d2014e010c588147f6ab7953e4`; Run #177 (`47154938210`) also failed the exact viewport assertion because headless root-window resizing did not change the viewport. The fixture now uses an isolated 915×412 SubViewport in test commit `51abafdd9addc3c16ae2347f9759d04e6244136a`; Run #178 (`47155322805`) is the fresh validation. No 915×412 pass is claimed until Run #178 succeeds.


## Run #177 — root-window resize unsupported in headless test environment — 3 December 2026

Run #177 (`47154938210`) passed project import/startup, save recovery, gameplay validation and bounds, then failed the exact 915×412 assertion because changing the root `Window.size` also did not resize the headless viewport. The test now creates an isolated `SubViewport` with an explicitly assigned 915×412 size and runs a separate main-scene instance against it. This avoids relying on root-window resizing and isolates the geometry checks. Test commit `51abafdd9addc3c16ae2347f9759d04e6244136a`; fresh Android workflow pending. Compact-phone validation remains open.


## Run #178 — compact landscape layout and full Android gate passed — 3 December 2026

Run #178 (`47155322805`) completed successfully on test commit `51abafdd9addc3c16ae2347f9759d04e6244136a`. All 17 substantive Android workflow stages passed. The responsive UI suite now uses a dedicated `SubViewport` and confirms its actual visible dimensions are exactly 915×412. It verifies all four title-menu controls remain within the viewport and do not overlap, top utility controls remain inside the viewport, and neither left- nor right-side joystick hit areas intersect those controls. This closes the headless root-window resize false-positive encountered in Runs #176/#177.

Save recovery/legacy compatibility, gameplay validation/bounds, responsive/modal controls, English/Russian localization, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload all passed.

Artifact `15749858757`, size 28,364,870 bytes; archive SHA-256 `2ba5169c3b058507cad1f29b2a3e7b94e94d2ef6d22b73e35377c35526d31bae`; expires 10 December 2026. Manifest checks verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 105 — localized compact control sizing — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 105 | Size title, utility and action controls to localized minimum widths in English/Russian for both joystick placements | Passed — Run #180 all 17 substantive workflow stages succeeded, including localized label-fit and layout assertions |

Runtime commit `a1627883bea07bcf7dc9eef09c2c3d6db6304803` measures localized minimum widths for title-menu, utility and action controls on both joystick sides. The left-joystick action row is now right-anchored with explicit spacing; the right-joystick action column remains separated from the joystick hit area. Test commit `2268a44d97fbf09d0ba6cb1cefb6f4df782ee09d` checks English/Russian label fit, viewport containment and control/joystick non-overlap in the exact 915×412 SubViewport. Run #180 (`47156039222`) is pending; no pass is claimed yet.


## E-031 — bilingual privacy policy engineering draft prepared — 3 December 2026

Created `docs/PRIVACY-POLICY-DRAFT.md` with English and Russian drafts describing the current offline-only architecture, local gameplay/preferences data, absence of accounts/analytics/advertising/cloud sync, local retention/deletion controls and save-integrity safeguards. It cites the Run #178 debug APK's no-INTERNET-permission manifest evidence while explicitly requiring a final production APK re-audit. Publisher legal identity, privacy contact, postal address if required, effective date, target audience and applicable legal review remain unresolved placeholders. This draft is not approved for publication or RuStore submission. Commit `55d4915fb7b03dc091019fab5cbc817847a4ec40`.


## Run #180 — localized compact controls and full Android gate passed — 3 December 2026

Run #180 (`47156039222`) completed successfully on test commit `2268a44d97fbf09d0ba6cb1cefb6f4df782ee09d`. All 17 substantive Android workflow stages passed. The responsive UI regression exercised the exact 915×412 SubViewport in both English and Russian and with both left- and right-side joystick placements. Title, utility and action button labels met their measured minimum widths; utility/action controls remained within viewport bounds and separate from joystick hit areas; utility controls did not overlap one another. Runtime sizing changes are in `a1627883bea07bcf7dc9eef09c2c3d6db6304803`.

Save recovery/legacy compatibility, gameplay validation/bounds, responsive/modal controls, localization parity, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload all passed.

Artifact `15751677609`, size 28,365,928 bytes; archive SHA-256 `389f094c4cad027c3eba21149b2c9490f1de6dac088c6976c24043b1adc4a723`; expires 10 December 2026. Manifest checks verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 106 — bilingual privacy policy engineering draft — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 106 | Prepare technical privacy policy in English and Russian, grounded in current offline implementation | Draft prepared at `docs/PRIVACY-POLICY-DRAFT.md`; publisher/legal review, contact details and production artifact re-audit pending |

The draft is deliberately not publication-ready and retains placeholders for the legal publisher identity, privacy contact, effective date and any required postal address. No legal claim or publisher identity has been invented.


## Integration tracker update — milestone 107 — consolidated physical acceptance checklist — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 107 | Prepare one comprehensive owner-run phone/tablet acceptance session for consolidated PR #8 | 52-point checklist prepared at `docs/PHYSICAL-ACCEPTANCE-CHECKLIST.md`; session scheduled for 24:00 IST; not yet owner-accepted |

The checklist covers regional environments, guide dialogue, progression, combat/economy, save continuity/recovery, lifecycle/accessibility, compact/localized controls and offline/release sanity. It explicitly keeps PR #8 unmerged until acceptance and fresh CI pass.


## Integration tracker update — milestone 108 — clamp restored player position before gameplay resumes — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 108 | Immediately clamp a finite but out-of-world saved player position when continuing a journey | Passed — Run #184 all 17 substantive stages succeeded, including the immediate Continue-position clamp regression |

Player script commit `a42f0eb7b5da5937b05e3cedb66f63e286afefc1` exposes a shared `clamp_to_world_bounds()` method used by the normal movement loop. Main-scene commit `6e5b0150debb06585b3d81dac0ae60426a5d3578` invokes it immediately after restoring player coordinates, before gameplay resumes. Regression commit `a7b5b925eb230eb70579d2f8a3367e2a2e444893` loads a controlled save with finite out-of-world coordinates and asserts the player is already clamped on return from Continue. Run #184 (`47157146617`) is pending; no validation pass is claimed yet.


## Run #184 — immediate saved-position clamp and full Android gate passed — 3 December 2026

Run #184 (`47157146617`) completed successfully on test commit `a7b5b925eb230eb70579d2f8a3367e2a2e444893`. All 17 substantive Android workflow stages passed. The new regression writes a controlled finite but out-of-world player position, calls Continue Journey, and verifies the player is clamped to the playable X/Y bounds immediately before gameplay resumes. The player controller and movement-boundary tests also passed.

Save recovery/legacy compatibility, gameplay validation, responsive/modal controls, exact compact 915×412 SubViewport and English/Russian localized control sizing, localization parity, offline/privacy, Android debug APK export, packaged manifest audit and artifact upload all passed.

Artifact `15750979019`, size 28,366,285 bytes; archive SHA-256 `a1ee1818423fad3b04f45128f11867dee9fef524c3c23b97162d3505a71773c1`; expires 10 December 2026. Manifest verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 109 — save failure feedback and retry-safe pause menu — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 109 | Prevent Save & Return from silently leaving gameplay when persistence fails; display localized retry feedback | Passed — Run #188 all 17 substantive stages succeeded, including failure injection, original-save restoration and successful retry |

Main-scene commit `5173e7256bb56b6a58883994746758e54f423c42` makes `_save_game()` return the save manager result. Pause entry displays a localized save failure if its automatic save fails; Save & Return now remains in the paused journey and shows a retry message rather than returning to title when persistence fails. English/Russian strings were added in `2d8f37c35d39376100a43eb5ce8756f1b1751ab3` and `ebcb7a4471cb7f43c6ea36760d5de3d8de98a825`. Test commit `63c81180214e501f07bba746aedc9ae537b17050` injects a blocked save destination, verifies the active journey remains paused and recoverable, restores the original save, and verifies a successful retry returns to title. Run #188 (`47157636000`) is pending; no pass is claimed yet.


## Integration tracker update — milestone 110 — bilingual RuStore metadata draft — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 110 | Prepare factual English/Russian RuStore listing text and identify remaining owner-controlled fields | Draft prepared at `docs/RUSTORE-METADATA-DRAFT.md`; owner confirmation, store taxonomy/limits, screenshots, legal identity, age rating and submission remain pending |

The draft describes only implemented features and explicitly leaves publisher identity, support contact, privacy-policy URL, package/version confirmation, age rating, content rights and store account actions to the owner.


## Run #188 — retry-safe Save & Return and full Android gate passed — 3 December 2026

Run #188 (`47157636000`) completed successfully on test commit `ebcb7a4471cb7f43c6ea36760d5de3d8de98a825`. All 17 substantive Android workflow stages passed. The new failure-injection UI test blocks the primary save destination, confirms the pause menu displays the localized save-failure message, verifies Save & Return leaves the journey paused/open and retryable, restores the original primary save byte-for-byte, and confirms a subsequent successful retry returns safely to the title screen with a recoverable save.

Save recovery/legacy compatibility, gameplay validation and immediate saved-position clamping, compact 915×412 UI, English/Russian localized control sizing and localization parity, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload all passed.

Artifact `15752305997`, size 28,368,066 bytes; archive SHA-256 `d97a1c0d1e9ea9c5ca88830a423dcef6faf353e1c8ae0b7ffa5f92353b371096`; expires 10 December 2026. Manifest verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 111 — surface all save failures — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 111 | Surface save failures during active play as well as in the pause menu, without discarding progress | Passed — Run #190 all 17 substantive stages succeeded, including active-play notice, paused retry, byte-preserved restoration and successful retry |

Runtime commit `c495c3b1ad179ff2f7363000f87d517b48c31485` centralizes save-result handling: a failed save while paused updates the pause title; a failed save during active play updates the HUD notice. Test commit `77a4de3170112cb141bcf48c9aee21454da9f5b1` extends the blocked-destination regression to verify the active-play notice before exercising pause/retry behavior. Run #190 (`47158207436`) is queued; no pass is claimed yet.


## Run #190 — active-play save failure feedback and full Android gate passed — 3 December 2026

Run #190 (`47158207436`) completed successfully on test commit `77a4de3170112cb141bcf48c9aee21454da9f5b1`. All 17 substantive Android workflow stages passed. The regression blocked the primary save destination during active play and verified a localized HUD failure notice; it then verified pause-save failure feedback, Save & Return remaining paused/open, restoration of the original primary bytes, and a successful retry back to title with a recoverable save.

Save recovery/legacy compatibility, gameplay validation and immediate saved-position clamping, compact 915×412 SubViewport, English/Russian localized control sizing and localization parity, offline/privacy, Android debug export, packaged manifest audit and artifact upload all passed.

Artifact `15751078981`, size 28,368,595 bytes; archive SHA-256 `e37f10981b99922ebfdf9ae4ade0385021a7bc9a37c86c2f0d5698035a273afa`; expires 10 December 2026. Manifest verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 112 — clear stale save error after recovery — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 112 | Clear the active-play save-failure notice after a subsequent successful save | Passed — Run #192 all 17 substantive stages succeeded, including successful-retry notice reset |

Runtime commit `96cf20a482fd76fb3e25d6f0c3ac2c5f48e4f752` clears the localized HUD error when a later save succeeds. Regression commit `3d7a303982e247195f67a00d14f49e5e2737e239` restores the blocked save destination, resumes the journey, performs a successful save, and asserts the stale error is cleared before Save & Return. Run #191 was cancelled by the newer commit under workflow concurrency; it is not a code failure. Run #192 (`47158899537`) is in progress.


## Integration tracker update — milestone 113 — RuStore listing requirements verified — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 113 | Check current official RuStore listing, asset, signing, contact and moderation requirements | Completed against official RuStore developer documentation; requirements recorded in `docs/RUSTORE-METADATA-DRAFT.md`; final Console recheck still required at submission |

Verified limits include a 30-character app name, 80-character short description, 4,000-character detailed description, up to five optional search tags, 512×512 PNG/JPG icon up to 3 MB, and at least three phone screenshots. Separate tablet screenshots require at least three if supplied. APK signing, matching signature/package for updates, a monotonically increasing version, at least one developer contact method and data-safety/sensitive-permission declarations are also required. Age rating and game content labels remain owner-controlled; moderation timing should be planned with up to seven days of review allowance.


## Run #192 — stale save-error reset and full Android gate passed — 3 December 2026

Run #192 (`47158899537`) completed successfully on test commit `3d7a303982e247195f67a00d14f49e5e2737e239`. All 17 substantive Android workflow stages and both post-job cleanup steps passed. The regression restored the blocked save destination, resumed the journey, verified a subsequent successful save cleared the stale localized HUD failure notice, then re-paused and completed Save & Return successfully.

The complete save/gameplay/UI/localization/offline/privacy suite passed; compact 915×412 SubViewport geometry and English/Russian localized control sizing remained green. Android debug APK export, manifest audit and artifact upload passed.

Artifact `15753166252`, size 28,368,895 bytes; archive SHA-256 `a43afc4ee0432b8658adfc5ded270257a7b83a65d6e555a257259bd5af6c1faf`; expires 10 December 2026. Manifest verified package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 114 — Android SDK compatibility assertion — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 114 | Assert the exported APK declares the validated minimum SDK 24 and target SDK 36 | Passed — Run #193 manifest audit confirmed sdkVersion 24 and targetSdkVersion 36 |

Run #190 manifest output showed `sdkVersion:'24'` and `targetSdkVersion:'36'`. The Android workflow manifest audit now explicitly requires both, in addition to package identity, exported launcher alias, icon resource and no INTERNET permission. This keeps the minimum Android version visible to RuStore and guards future template changes. Run #193 is the first full validation of the new assertions.


## Run #193 — Android SDK compatibility manifest gate and full Android build passed — 3 December 2026

Run #193 (`47159457173`) completed successfully: all 17 substantive Android workflow stages and post-job cleanup passed on workflow commit `2d146bb5834bead81a7e6c3d71b34e612c97fb6e`. The new APK manifest assertions confirmed `sdkVersion:'24'` and `targetSdkVersion:'36'`, alongside package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged launcher icon and absence of INTERNET permission. All save, gameplay, responsive/localized UI, offline/privacy tests and APK export passed.

Artifact `15752024454`, size 28,368,889 bytes; archive SHA-256 `58aef4a6b6a1bdefdac74ae0582ca57a7ffa59b82ed0310aa1cc1f7c584859e7`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 115 — RuStore screenshot capture plan — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 115 | Define real landscape phone/tablet screenshot set for RuStore | Capture plan prepared in `docs/RUSTORE-METADATA-DRAFT.md`; actual screenshots deferred until physical acceptance and final candidate confirmation |

The plan requires at least three real phone screenshots, with optional separate tablet set of at least three. Proposed scenes cover Verdant Reach, active combat in a distinct region, Celestial Divide, Inventory and Quest Journal. No fabricated or mock gameplay imagery will be submitted.


## Integration tracker update — milestone 116 — Android game classification and large-screen orientation — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 116 | Explicitly classify ETERNIA as an Android game and assert the manifest preserves landscape orientation on Android 16 large screens | Passed — Run #196 manifest audit verified `appCategory=game`, `isGame=true` and landscape `screenOrientation` |

Godot's Android export option `package/app_category` uses `APP_CATEGORY_GAME=2`; the exporter maps this to Android manifest `android:appCategory=game` (compiled enum value 0) and `android:isGame=true`. The Android 16 large-screen compatibility change exempts games classified through `android:appCategory` from the orientation/resizability override. ETERNIA now sets the category explicitly and the APK workflow asserts game category, `isGame=true` and landscape `screenOrientation` in the packaged manifest. Run #196 (`47160600784`) is pending.


## Run #196 — Android game classification, landscape and full Android gate passed — 3 December 2026

Run #196 (`47160600784`) completed successfully: all 17 substantive Android workflow stages and post-job cleanup passed on test commit `f02fc72e3dcd6920b3e2f95e6e2bb35dedc3d9ef`. The exported APK manifest audit verified Android `appCategory=game`, `isGame=true` and landscape `screenOrientation`, in addition to min SDK 24, target SDK 36, package `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias, MAIN/LAUNCHER intents, icon resource and no INTERNET permission. All save, gameplay, responsive/localized UI, localization and offline/privacy suites passed.

Artifact `15754420295`, size 28,368,950 bytes; archive SHA-256 `15634906f2f394a2bfe28b795c678017def355d95a7c767dd9230372eada0724`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Integration tracker update — milestone 117 — age-rating fact sheet prepared — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 117 | Prepare factual content notes for RuStore's age-rating questionnaire without selecting a rating | Completed in `docs/RUSTORE-METADATA-DRAFT.md`; owner must review the final visual/audio build and choose the rating/content labels |


## Integration tracker update — milestone 118 — absent-primary save recovery regression — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 118 | Verify that a valid backup is recovered when the primary save file is absent (not merely corrupt) | Passed in Run #200 |


## Integration tracker update — milestone 119 — recoverable primary-save repair — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 119 | Permit a fully validated staged save to repair an invalid primary only when a separately validated backup exists; preserve that backup unchanged | Passed in Run #200 |


## Run #200 — safe save recovery repair and full Android gate passed — 3 December 2026

Run #200 (`47162593317`) completed successfully: all 17 substantive workflow stages and post-job cleanup passed on test commit `9779a5cb0b669e3a642646a5ddeed1959e83de0d`.

The save regression verified:
- A valid backup is recovered when the primary save is absent.
- A valid backup recovers from a corrupt primary.
- A fully staged/read-back-validated new save repairs the corrupt primary.
- The previously valid backup remains unchanged after repair.
- No temporary staging files remain after successful repair.
- Repair is rejected when both primary and backup are invalid; the existing primary remains untouched.

The full gate also passed project import/startup, gameplay validation/bounds, responsive/modal UI, English/Russian localization, offline/privacy policy, Android debug export and packaged manifest audit. Manifest verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game category, `isGame=true`, landscape orientation, exported launcher alias, packaged icon and no INTERNET permission.

Artifact `15754723039`, size 28,369,544 bytes; archive SHA-256 `8b956b0ed5dbf6971edd3b8ddd2188db7845b0dcf5a77593805bec8e6e35be85`; APK SHA-256 `e92d592dfc5225316abbbba4c58906ec8951d22f84e41fb1b256691ddd6246ba`; expires 10 December 2026. Debug validation APK only; not the production release.


## Integration tracker update — milestones 118–120 — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 120 | Reject primary repair when no valid backup exists; preserve existing files and clean staging files | Passed in Run #200 |


## Integration tracker update — milestone 121 — gameplay save field validation — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 121 | Validate present gameplay save fields semantically before accepting or writing: bounded integer progression/equipment, inventory dictionary/counts, enemy health/alive types and saved enemy coordinates | Implemented and passed in Run #205; expanded negative/recovery coverage passed in Run #208 |


## Integration tracker update — milestone 124 — semantic-invalid gameplay primary fallback — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 122 | Validate region-index type and range before integer conversion, avoiding unsafe Variant conversion | Runtime fix `1c14efa6cdeb92bb87b5599ef345d2d7a3368e50`; passed in Run #205 |


## Run #205 — semantic gameplay-save validation and full Android gate passed — 3 December 2026

Run #205 (`47164252764`) completed successfully: all 17 substantive Android workflow stages and post-job cleanup passed on source/test commit `9071228724b39d13fb92ffcf764ec0d640a7cb28`.

The save validation regression verified:
- Known gameplay fields are validated semantically, not only for JSON serializability.
- Integer/range checks reject fractional or out-of-range region/progression/health/quest/equipment values.
- Inventory payloads must be dictionaries with bounded integer item counts.
- Enemy payloads must have a bounded array size, dictionary entries, valid health and boolean alive state.
- Saved enemy coordinates are checked against world bounds for schema v3+.
- String/array region-index values are rejected before numeric conversion.
- A structurally valid primary envelope with semantically invalid gameplay fields is rejected and a valid backup is recovered.
- Rejected writes preserve the existing primary bytes.

Full project import/startup, save recovery/legacy compatibility, gameplay validation/bounds, responsive/modal UI, English/Russian localization, offline/privacy checks, Android debug export and manifest audit passed.

Manifest verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game category, `isGame=true`, landscape orientation, exported launcher alias, packaged icon and no INTERNET permission.

Artifact `15756205407`, size 28,371,985 bytes; archive SHA-256 `3a1acdad5d7b90bd8b959a032000da2d2298e00d51f1f1dd156539aeb8898213`; APK SHA-256 `6d70e2080f75bba184318bee1168268953b75a26523609e8152f26b19975a9cb`; expires 10 December 2026. Debug validation APK only; not production-signed.

## Integration tracker update — milestone 125 — semantic gameplay-save validation — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 123 | Reject malformed string/array region-index values and preserve existing primary save bytes | Regression `bf00bba33c1dc7516618d7a99c33c8a77e79da6a`; passed in Run #205 |


## Integration tracker update — milestone 126 — malformed inventory/enemy fallback coverage — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 124 | Reject a structurally valid envelope whose gameplay fields are semantically invalid and recover the validated backup | Regression `9071228724b39d13fb92ffcf764ec0d640a7cb28`; passed in Run #205 |


## Integration tracker update — milestone 127 — cross-field progression invariants — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 125 | Semantic gameplay-field validation, malformed region-index rejection and backup fallback from a structurally valid but semantically invalid primary | Full Android regression passed in Run #205 |


## Run #208 — expanded semantic save recovery and progression invariants passed — 3 December 2026

Run #208 (`47165434939`) completed successfully on source/test commit `16aa574034caf39fa02129da0e689cbcda59bb20`. GitHub reports all 17 substantive workflow stages and post-job cleanup successful.

The added regression coverage verifies backup fallback when the primary contains:
- An inventory value with an invalid non-dictionary shape.
- A non-boolean enemy alive flag.
- Enemy health above the region-specific maximum.
- An enemy coordinate outside the supported world bounds.
- An internally inconsistent level/XP threshold.
- XP equal to or exceeding the next-level threshold.

The write-path tests also verify rejection of inconsistent progression payloads without replacing existing primary bytes. Existing gameplay, save recovery/legacy compatibility, responsive/modal UI, English/Russian localization, offline/privacy, Android export and manifest checks passed.

Artifact `15755422169`, size 28,373,147 bytes; archive SHA-256 `23612da27c09a178ff95609ed7c9379394ef1004ed93af86f598c92fb3dbf09e`; expires 10 December 2026. Debug validation APK only; not production-signed. APK-level checksum was not recoverable from the available run-log response, so it is intentionally not asserted here.


## Integration tracker update — milestone 128 — expanded semantic save recovery and progression invariants — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 126 | Recover a valid backup for malformed inventory/enemy subfields | Tests from `5ad8e038718515992c4ba1f4f89a2c779673e22c` included and passed in Run #208 |


## Integration tracker update — milestone 129 — enemy alive/health consistency — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 127 | Require canonical XP threshold for saved level and XP below the threshold; reject inconsistent progression and recover valid backup | Runtime `7e332f0d192a8464f73ef039ba9fb57e61f3fa01`; tests `16aa574034caf39fa02129da0e689cbcda59bb20`; passed in Run #208 |


## Run #210 — enemy health/alive consistency and full Android gate passed — 3 December 2026

Run #210 (`47166264570`) completed successfully: all 17 substantive Android workflow stages and post-job cleanup passed on source/test commit `d7e287ae5d77a2e5aaf71a7a1e74dccca93af672`.

The new save-integrity regression verified:
- Enemy records with health zero and alive=true are rejected.
- Enemy records with positive health and alive=false are rejected.
- Rejected writes preserve the existing primary save byte-for-byte.
- Structurally valid primary envelopes with either contradictory enemy state are rejected and the known-good backup is recovered.

All previous save recovery, semantic gameplay validation, gameplay/bounds, responsive/modal UI, English/Russian localization, offline/privacy, Android export and manifest suites passed.

Manifest verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game category, `isGame=true`, landscape orientation, exported launcher alias, packaged icon and no INTERNET permission.

Artifact `15756586821`, size 28,373,436 bytes; archive SHA-256 `6b7aaea350983453f389c8dbbf80ea98a066ab418c2ef966ecc5849257025997`; APK SHA-256 `1f023c862b99fcd38b929443e94c349487d257d2250eee91d3b768226c17b5f7`; expires 10 December 2026. Debug validation APK only; not production-signed.

## Integration tracker update — milestone 130 — enemy health/alive consistency — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 128 | Recover known-good backup for invalid inventory/enemy subfields and reject internally inconsistent level/XP progression values | Passed in Run #208 |
| 129 | Reject enemy records where health and alive state contradict each other; verify valid-backup fallback and byte-preserving write rejection | Runtime `43506ec077cd25494abe3028033f4d19fc634727`; tests `d7e287ae5d77a2e5aaf71a7a1e74dccca93af672`; passed in Run #210 |
| 130 | Latest full Android gate, packaged manifest audit and artifact integrity evidence | Passed in Run #210; artifact `15756586821`; APK SHA-256 `1f023c862b99fcd38b929443e94c349487d257d2250eee91d3b768226c17b5f7` |


## Integration tracker update — milestone 131 — positive semantic-save acceptance — 3 December 2026

| # | Milestone | Status |
|---:|---|---|
| 131 | Confirm semantic validation accepts a canonical level-12 progression state with formula-consistent XP threshold and valid live/defeated enemy records | Passed in Run #211 (`47167108741`) on test commit `78391825d2fac9afbd2a3f19ff1a256eb612558f` |


## Run #211 — positive semantic-save acceptance and full Android gate passed — 3 December 2026

Run #211 (`47167108741`) completed successfully: all 17 substantive Android workflow stages and post-job cleanup passed on test commit `78391825d2fac9afbd2a3f19ff1a256eb612558f`.

The positive semantic-save fixture passed for a canonical level-12 state (`xp=25`, `xp_to_next=650`), bounded player/equipment/inventory fields, one live enemy with positive health and one defeated enemy with zero health. This confirms the stricter cross-field validator rejects malformed states without rejecting a representative valid gameplay snapshot.

All save recovery, semantic validation, gameplay/bounds, responsive/modal UI, English/Russian localization, offline/privacy, Android export and manifest stages passed. Manifest again verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, game category, `isGame=true`, landscape orientation, launcher alias/icon and no INTERNET permission.

Artifact `15757241761`, size 28,374,041 bytes; archive SHA-256 `58108742f9456903549212c85f66eff7690b6ed972235f6ff11157e69ce2295f`; APK SHA-256 `bf8d73ccad0da48033a209546e7672bf79bb0ca4138eacb5f5cbf5490eb69a61`; expires 10 December 2026. Debug validation APK only; not production-signed.

## Documentation alignment — 4 December 2026

The consolidated acceptance checklist is the authoritative 52-point owner-run phone/tablet session plan and is scheduled for **24:00 IST on 4 December 2026**. This delivery plan has been reconciled to the same date. No interim physical acceptance is requested.

The latest passing Android workflow remains Run #211 (`47167108741`) on gameplay/test commit `78391825d2fac9afbd2a3f19ff1a256eb612558f`. The latest PR head is documentation-only commit `73c44cc7d602bb667a8557c4f75579e8003835f9`; it has no associated Android workflow run. Do not conflate the tested gameplay commit with the later documentation commit.

## Integration tracker update — milestone 132 — release-date documentation alignment

| # | Milestone | Status |
|---:|---|---|
| 132 | Reconcile the v1 delivery plan with the authoritative 4 December 2026, 24:00 IST physical acceptance checklist and accurately identify Run #211 versus the later documentation-only PR head | Updated on PR #8; documentation-only change; no Android workflow validation claimed |

## Integration tracker update — milestone 133 — delivery register evidence refresh

| # | Milestone | Status |
|---:|---|---|
| 133 | Refresh E-002, E-009 and E-026 register evidence to identify Run #211 as the latest full Android validation and align the physical acceptance date throughout the delivery plan | Updated; documentation-only; Run #211 remains the latest verified workflow evidence |

## Integration tracker update — milestone 134 — final PR-head evidence refresh

| # | Milestone | Status |
|---:|---|---|
| 134 | Record the final documentation-only PR head after the acceptance-date and CI-evidence reconciliation | Commit `c9228f29c095abd947809e588d0df87157c7a3ac`; no Android workflow run expected for documentation-only changes |

## Integration tracker update — milestone 135 — register validation scope refresh

| # | Milestone | Status |
|---:|---|---|
| 135 | Align register evidence for landscape/game classification, localization, accessibility, privacy and packaged icon checks with the latest full passing Android run | Updated to Run #211 where that run executes the same regression and APK manifest gates; no new runtime code introduced |


## Integration tracker update — milestone 136 — enemy pursuit world-boundary safety — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 136 | Clamp active enemy pursuit to the same regional coordinate bounds used by save validation; add regression coverage for all four world edges | Passed — gameplay fix `00387ddabac29aa625e454b41e484b9b9f9c2117` and four-edge tests `fcc7a0d02fb01f9d6dd6a3dc29d44a439d718878`; full Android Run #213 (`47233773550`) passed all 17 substantive stages and cleanup |


## Run #213 — enemy pursuit boundary regression and full Android gate passed — 4 December 2026

Run #213 (`47233773550`) completed successfully on gameplay/test commit `fcc7a0d02fb01f9d6dd6a3dc29d44a439d718878`. All 17 substantive Android workflow stages and post-job cleanup passed.

The gameplay regression verifies pursuing enemies are clamped at the left, right, top and bottom regional world limits. This keeps live simulation coordinates consistent with the coordinate bounds already enforced by save validation.

The full gate also passed project import, startup smoke test, save backup recovery/legacy compatibility, gameplay validation and bounds, responsive controls/modal overlays, English/Russian localization parity, offline/privacy policy, Android debug APK export, manifest audit and artifact upload.

Artifact `15788610227`, size 28,374,691 bytes; archive SHA-256 `5940b438a813481290ac4a125a53d7b491ab4b83f29a4d236811d2ff48a3cc74`; expires 11 December 2026. Debug validation APK only; not production-signed. The available artifact metadata exposes the archive digest; no separate APK checksum is asserted here.


## Integration tracker update — milestone 137 — regional enemy spawn-bound audit — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 137 | Assert every authored enemy spawn point in all five regions is inside the same simulation/save coordinate bounds | Test added in `4786fca153af37b9219bcb1d25d064bb659b68e0`; full Android workflow has not yet been observed for this commit, so validation remains pending |



## Integration tracker update — milestone 138 — level-cap and XP overflow safety — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 138 | Prevent progression from exceeding the save validator's supported level-99 ceiling; keep terminal XP below the canonical threshold and add overflow regression coverage | Implemented in runtime commit `0d5c3a4c09ea455340affe5efcaccfa08b2b4b70` and test commit `f2de18b5a4817a325d3609a9819939f17de9465a`; full Android workflow pending |

The `_add_xp` progression loop now stops at level 99, rejects non-positive awards and clamps residual XP below the level-99 threshold. This prevents a level-100 state that the existing semantic save validator would reject. The regression covers a large XP award near the cap and verifies subsequent awards cannot mutate capped progression. The initial fixture had a GDScript type-inference parse error, identified by Run #216 and corrected in test commit `e2c95c2`; Run #217 is the fresh validation attempt.


## Integration tracker update — milestone 139 — GDScript test fixture correction — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 139 | Correct the level-cap regression fixture's inferred XP snapshot type after Run #216 exposed a GDScript parse error | Corrected in test commit `e2c95c2020b76ba52e1daeeb32fdffdf710af472`; full Android Run #217 (`47236458218`) is in progress |

Run #216 completed with failure at the gameplay test stage. Its log identified `capped_xp_before` as an untyped inferred variable whose source is a dynamically typed gameplay property. The regression now explicitly declares the snapshot as `int`. Project import, startup and save-manager recovery had passed in Run #216; downstream UI, localization, privacy and APK stages were skipped. Run #217 is testing the corrected source/test commit. No passing claim is made until it completes.

## Run #217 — level-cap regression and full Android gate passed — 4 December 2026

Run #217 (`47236458218`) completed successfully on test commit `e2c95c2020b76ba52e1daeeb32fdffdf710af472`. The corrected level-cap test fixture parsed and the gameplay validation stage passed. The complete workflow log confirms project import, startup smoke test, save backup recovery/legacy compatibility, gameplay state validation and bounds, responsive controls/modal overlays, English/Russian localization parity, offline/privacy runtime policy, Android debug APK export, exported APK manifest audit and artifact upload all passed. The final manifest audit explicitly verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, game category, `isGame=true`, landscape orientation, exported launcher alias, MAIN/LAUNCHER intents, packaged icon resource and absence of INTERNET permission.

Artifact `15787953439`, size 28,375,369 bytes; archive SHA-256 `c585976977973b66769bca7c04f4d08b6473b281d678766135d2aa10c8f7e2f3`; expires 11 December 2026. This is a debug validation APK, not production-signed. The artifact digest is the uploaded archive digest; no APK-level checksum is claimed without a verified checksum value.

The tested commit `e2c95c2020b76ba52e1daeeb32fdffdf710af472` is an ancestor of the current PR head. The current PR head remains documentation-only relative to that tested commit; Run #217 must not be described as testing a later documentation-only commit. PR #8 remains open and unmerged pending the single comprehensive 24:00 IST physical acceptance, defect resolution if needed, and a fresh full Android workflow on the final candidate.

## Integration tracker update — milestones 140–141 — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 140 | Validate the level-99 progression ceiling and XP-overflow regression after correcting the test fixture's explicit integer type | Passed in full Android Run #217 (`47236458218`) on `e2c95c2020b76ba52e1daeeb32fdffdf710af472` |
| 141 | Confirm all-five-region enemy spawn-bound audit, level-cap runtime/test changes, complete offline Android export and final APK manifest audit together | Passed in Run #217; artifact `15787953439`; debug validation only |

## Documentation alignment — latest automated evidence

The latest completed full Android workflow is Run #217, superseding Run #213 as the latest passing evidence. Run #217 tested `e2c95c2`; the branch head is later and documentation-only. Keep the distinction explicit in release evidence. No interim physical acceptance is requested before the owner's single comprehensive session at **24:00 IST on 4 December 2026**.

## Integration tracker update — milestone 142 — runtime-to-save terminal progression contract — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 142 | Add cross-module regression proving a large runtime XP award produces a level-99 gameplay snapshot accepted by semantic save validation, while further XP cannot mutate that terminal snapshot and threshold-equal XP is rejected | Test committed in `99050c5042a9c5b43d64c008ac314a8f23de8421`; awaiting a fresh full Android workflow result |

The new test in `project/tests/save_manager_test.gd` exercises the actual `GAMEPLAY.to_dict()` output after progression from level 98 with a large XP award. It verifies the terminal level and threshold, confirms the XP remains below the threshold, passes the resulting runtime snapshot to `SAVE_MANAGER._is_valid_gameplay_state()`, verifies subsequent XP leaves the terminal snapshot unchanged, and confirms the validator rejects a terminal XP value equal to its threshold. This is cross-module regression coverage; no runtime behaviour or save schema was changed.

Run #217 remains the latest completed full Android workflow and passed on `e2c95c2`. The new test commit `99050c5` is now the PR head; GitHub currently reports no workflow run or commit status for this commit. Do not claim the new cross-module test has passed until a run explicitly tests this commit. PR #8 remains open and mergeable, and stays unmerged pending final acceptance and final-candidate validation.

## Integration tracker update — milestone 143 — terminal progression persistence round-trip — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 143 | Persist the actual runtime-generated level-99 progression snapshot through the save manager, read it back, and assert exact gameplay-state equality | Test committed in `e78f9199c1179e9827badfd9244dcbe426d21242`; automated validation pending |

The save-manager regression now uses the runtime-generated level-99 state as the initial save payload and verifies the exact gameplay dictionary survives the save/load round-trip. This extends milestone 142 from validator acceptance to persistence round-trip coverage. It changes test fixtures only; no runtime logic or save schema is changed.

The latest completed full Android run remains Run #217 (`47236458218`) on `e2c95c2`. The current branch includes later test and documentation commits; Run #217 does not validate those later commits. GitHub Actions has not yet reported a run for the additional test commits, so milestones 142–143 remain pending automated execution.

## Check-run snapshot update — Run #218 — 4 December 2026

GitHub Actions created Run #218 (`47237753142`) for commit `99050c5042a9c5b43d64c008ac314a8f23de8421` at 00:39:07Z. The run was reported `in_progress` at the latest status check. This run includes milestone 142's runtime-to-save-validator regression, but it does not include the later save/load round-trip test commit `e78f9199c1179e9827badfd9244dcbe426d21242`, authored at 00:39:42Z. The latest PR head is documentation commit `d19dbb414e868cfbe58fdc2ba598c45885627f2b`, authored at 00:40:16Z. No run for `e78f919` or `d19dbb4` was visible in the Actions run list at this check. Do not attribute either later commit to Run #218. Run #217 remains the latest completed passing full Android workflow.

## Rendering defect remediation — milestones 144–145 — 4 December 2026

Run #218 (`47237753142`) completed successfully on `99050c5042a9c5b43d64c008ac314a8f23de8421`. It executed the milestone-142 runtime-to-save-validator regression and completed all Android export and manifest checks. Artifact `15789547668`, 28,375,970 bytes; uploaded archive SHA-256 `2527332c327f9fae9fcc5b0e7de935dc19af1f1286888f96462d173f106a5988`; expires 11 December 2026. Debug validation artifact only.

The Run #218 job log also exposed a renderer error in the compact SubViewport UI test: `Invalid polygon data, triangulation failed` at `main.gd:767` while drawing the Verdant Reach trail. The workflow had not treated that renderer error as a failure, so the run was green despite the visual defect.

| # | Milestone | Status |
|---:|---|---|
| 144 | Scale all authored regional environment geometry from its 1280×720 design space to the current viewport and restore the canvas transform before HUD/grid/entity drawing | Implemented in `a6459a38b1bb5759e7ed1fa46bf065af0884836e`; pending full Android validation |
| 145 | Make the Android UI regression step fail on Godot polygon triangulation errors, script errors or parse errors | Implemented in `e5043362532a89b686dd3a06b22701d9a2d701fe`; pending full Android validation |

The new workflow log guard captures the UI test output and rejects `ERROR: Invalid polygon data`, `SCRIPT ERROR:` or `Parse Error:`. This prevents the previously observed renderer failure from being silently accepted by a green job.

Run #219 (`47238236657`) started on `e78f9199c1179e9827badfd9244dcbe426d21242`, adding the exact level-99 save/load round-trip regression. It predates milestones 144–145 and cannot validate the rendering fix or log guard. A fresh workflow on the later runtime/workflow commit is required; do not attribute those fixes to Run #219.

## Regression follow-up — Run #219 and round-trip assertion correction — 4 December 2026

Run #219 (`47238236657`) completed with failure on test commit `e78f9199c1179e9827badfd9244dcbe426d21242`. The failure was isolated to the new test's direct whole-dictionary equality assertion after JSON save/load: the semantic save validator accepted the runtime-generated capped state, but serialized numeric representation made strict Variant/Dictionary equality too brittle. No evidence from this failure indicates a save write or validator rejection.

The assertion has been replaced in `24a7851c7e659bc4635188504d4cb5f004dadd68` with explicit semantic comparisons for progression fields, all three inventory counters, enemy count, enemy health/alive flags and approximate enemy coordinates. The new round-trip test therefore checks persisted gameplay meaning rather than serialization representation.

| # | Milestone | Status |
|---:|---|---|
| 142 | Runtime-generated level-99 state accepted by semantic save validation | Passed Run #218 |
| 143 | Save/load round-trip preserves terminal progression, inventory and enemy state | Corrected semantic assertion committed in `24a7851`; pending fresh CI |
| 144 | Scale regional environment geometry to compact viewport | Implemented in `a6459a3`; pending fresh CI |
| 145 | Fail UI workflow on polygon triangulation/script/parse errors | Implemented in `e504336`; pending fresh CI |
| 146 | Replace brittle serialized-dictionary equality with field-aware progression round-trip comparison | Implemented in `24a7851`; pending fresh CI |

Run #218 remains the latest completed passing full Android workflow. Run #219 is a recorded failed test run and must remain visible in the validation history. The next successful full workflow must include the later commits to validate milestones 143–146 together.

## CI failure analysis and polygon coordinate correction — 4 December 2026

| Run | Commit | Result | Root cause |
|---|---|---|---|
| #219 | `e78f919` | Failed | Initial round-trip regression used strict whole-dictionary equality after JSON serialization |
| #220 | `a6459a3` | Cancelled | Superseded by the next push under the branch concurrency group |
| #221 | `e504336` | Failed | This run still contained the pre-correction save-manager assertion from its tested commit; it is not evidence against the later semantic comparator |
| #222 | `24a7851` | Failed | Save-manager and gameplay tests passed; the strengthened UI log guard correctly failed on two remaining polygon triangulation errors in `_draw_region_environment()` at `main.gd:771` |

Run #222 established that the first viewport scaling change was incomplete. Although the canvas was scaled from 1280×720 design space to the current viewport, several polygon vertices still used `bounds.x` (the compact viewport width) as if it were a design-space coordinate. That mixed coordinate systems and produced invalid polygon geometry.

Commit `5baba38d87510d0348ea3a24484d02cc1428900f` replaces every `bounds.x` and `bounds.y` reference inside `_draw_region_environment()` with the corresponding fixed design-space edge (1280 and 720). The routine has no remaining viewport-bound references in its authored environment geometry, and its canvas transform is restored before subsequent drawing.

| # | Milestone | Status |
|---:|---|---|
| 143 | Terminal progression save/load semantic round-trip | Save-manager test passed in Run #222 |
| 144 | Scale regional environment geometry to compact viewport | Initial scaling incomplete; coordinate-space correction committed in `5baba38`; pending full Android validation |
| 145 | Fail UI workflow on polygon triangulation/script/parse errors | Guard is working as intended; it exposed the remaining polygon defect in Run #222 |
| 146 | Compare persisted progression state semantically | Test passed in Run #222 |

The latest completed passing full Android workflow remains Run #218 on `99050c5`. Run #222 did not reach Android export because the UI gate correctly stopped the workflow. The new source commit `5baba38` requires a fresh full workflow before any claim of recovery. No production or physical-device acceptance is inferred from these CI runs.

## Follow-up rendering correction — milestones 147–148 — 4 December 2026

A further source review found that the transform introduced for the compact viewport was still effectively identity-scaled (1280/1280, 720/720). Although the mixed-coordinate polygon defect had been corrected, the environment did not actually scale to the active viewport. This is now corrected without changing authored 1280×720 geometry:

| # | Milestone | Status |
|---:|---|---|
| 147 | Derive regional environment canvas scale from the actual viewport dimensions, with a non-zero guard, while retaining 1280×720 design-space polygon coordinates and restoring the canvas transform after environment drawing | Implemented in `0c399abba1102043b5579e18d8c01413bedcc8d3`; pending CI |
| 148 | Add compact 915×412 regression assertions for the exact horizontal and vertical environment scale factors | Implemented in `6eb903a88c9bf9e8e2a230941f2eae69d97cbdb0`; pending CI |

The expected compact factors are `915/1280` horizontally and `412/720` vertically. The existing UI regression still renders the compact SubViewport and fails on polygon triangulation, script or parse errors. The new assertions verify the transform calculation itself. No claim of rendering or Android-export validation is made until a workflow run tests these commits.

Latest source/test sequence:
- `5baba38d87510d0348ea3a24484d02cc1428900f` — all regional polygon vertices remain in authored design coordinates.
- `0c399abba1102043b5579e18d8c01413bedcc8d3` — viewport-derived environment scaling.
- `6eb903a88c9bf9e8e2a230941f2eae69d97cbdb0` — compact-viewport scale regression assertions.

PR #8 remains open and unmerged. Run #222 still tests the earlier commit `24a7851`; it does not validate these later changes. The latest completed passing full Android workflow remains Run #218 on `99050c5`. A fresh full workflow on the latest code is required before merging.
## Whole-world compact viewport alignment — supersedes background-only scaling — 4 December 2026

Review of the simulation coordinate model showed that scaling only the regional background was insufficient: player/enemy positions, shards, guide and gate are authored in canonical 1280×720 coordinates. A compact viewport could clip world entities and make the eastern gate unreachable if the player were clamped to physical viewport dimensions. The implementation now applies one transform at the world-root Node2D, leaving the CanvasLayer HUD independent:

| Deliverable | Status / evidence |
|---|---|
| World-root viewport transform | Implemented in `bc7e21bf705b4baf628e19c365620b6bac2d4eef`; derives X/Y scale from viewport dimensions and applies it to all world drawing and child entities |
| Canonical player movement bounds | Implemented in `6b8b79117b6febde8a11909a3cce023897754db5`; player remains clamped to 28–1252 X and 155–692 Y in design coordinates |
| Compact viewport regression | Implemented in `e9d1350eb9b1cbff2696c6c3bf87a68c35313d89`; checks 915×412 root scale and canonical player boundary behaviour |
| HUD isolation | CanvasLayer remains outside the Node2D world transform; responsive UI layout remains governed by `_layout_interface()` |

The earlier background-only scaling helper and its assertions were superseded by this world-root implementation. The renderer error guard remains active in the Android UI test. These changes are pending a fresh workflow; prior Run #222 did not test them and did not reach Android export.

Current source/test sequence after the polygon coordinate correction:
- `0c399abba1102043b5579e18d8c01413bedcc8d3` — intermediate viewport-derived background scale; superseded by whole-world transform.
- `bc7e21bf705b4baf628e19c365620b6bac2d4eef` — single world-root transform for the canonical coordinate space.
- `6b8b79117b6febde8a11909a3cce023897754db5` — canonical player world bounds.
- `e9d1350eb9b1cbff2696c6c3bf87a68c35313d89` — compact viewport and player-bound regression coverage.

PR #8 remains open and unmerged. The latest completed passing full Android workflow remains Run #218 on `99050c5`; Run #222 failed at the UI rendering gate on its earlier source. A new full Android workflow must validate the current branch head before merge.
## Five-region compact rendering regression — 4 December 2026

The compact SubViewport regression now iterates through all five region indices, queues a redraw for each environment, and yields a frame before continuing. The existing workflow log guard rejects any polygon triangulation, script or parse error emitted during these renders.

- Test commit: `5a93cc6daaabde1a92e23e413dba415cee65bdd6`.
- Scope: all five procedural regional environments at 915×412, shared world-root scale, canonical player bounds, and independent responsive HUD.
- Status: committed; pending CI execution. The source-level assertions are not a substitute for a passing Godot render test.
## Integration process tracker — milestones 147–151 — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 147 | Derive regional background scale from compact viewport dimensions | Implemented initially, then superseded; background-only scaling did not align entities or simulation bounds |
| 148 | Apply one viewport transform to the canonical 1280×720 world root while keeping the CanvasLayer HUD independent | Implemented in `bc7e21bf705b4baf628e19c365620b6bac2d4eef`; pending CI |
| 149 | Keep player movement clamping in canonical 1280×720 world coordinates so the gate remains reachable on compact screens | Implemented in `6b8b79117b6febde8a11909a3cce023897754db5`; pending CI |
| 150 | Exercise all five regional environment renders at 915×412 and retain polygon/script/parse error rejection | Implemented in `5a93cc6daaabde1a92e23e413dba415cee65bdd6`; pending CI |
| 151 | Update v1 delivery evidence and keep all validation claims tied to the exact tested SHA | Recorded in `ec51964eea48c8a7fba15461a19cfc87d8cde7ee`; pending workflow evidence |

Milestones 148–150 are not marked passed until a full workflow executes the current code and test commits. The prior latest full pass is Run #218 on `99050c5`; Run #222 is the latest completed attempt and failed at the UI gate on older source.
## Aspect-ratio preservation follow-up — 4 December 2026

A further compact-layout review identified that independently scaling X and Y to fill a 915×412 viewport would distort the authored world (for example, circular characters/portals and environmental details would become elliptical). The world-root transform now uses a uniform fit scale and centers the 1280×720 world horizontally, preserving the original 16:9 geometry without vertical cropping. The viewport-relative CanvasLayer HUD remains independent.

- Runtime fix: `aa2369c51b9015e22cf0f2c944cb4d2340c9c5a9`.
- Regression update: `d621f733b9979c847dfc20964e27b9bef6e77799`.
- At 915×412, expected uniform scale is `412/720`; horizontal letterbox offset is `(915 - 1280 × (412/720))/2`; vertical offset is zero.
- Player movement remains in canonical world coordinates, so the eastern gate remains reachable and the player is not clamped to the physical viewport dimensions.
- The five-region compact render regression remains in place.

This supersedes the earlier non-uniform X/Y world-root scaling recorded under milestones 148–150. The corrected aspect-preserving implementation and updated regression are committed but still require a fresh workflow. No render, export or physical-device pass is claimed.
## Integration tracker update — milestone 152 — preserve world geometry aspect ratio — 4 December 2026

| # | Milestone | Status |
|---:|---|---|
| 152 | Replace non-uniform world scaling with a uniform fit scale, center the canonical 1280×720 world in the compact viewport, and add explicit scale/offset assertions | Implemented in `aa2369c51b9015e22cf0f2c944cb4d2340c9c5a9`; regression updated in `d621f733b9979c847dfc20964e27b9bef6e77799`; pending CI |

At 915×412, the world uses a uniform `412/720` scale and a horizontal letterbox offset of approximately 91.5 logical pixels on each side. This prevents distortion of circular characters, portals and environment details. The viewport-relative CanvasLayer HUD remains independent. This supersedes the earlier non-uniform X/Y scaling in the first whole-world implementation.

Latest implementation chain:
- `bc7e21b` — whole-world root transform (initially non-uniform; superseded).
- `6b8b791` — canonical player bounds.
- `5a93cc6` — five-region compact render regression.
- `aa2369c` — aspect-preserving uniform fit and centered letterboxing.
- `d621f73` — tests for uniform scale and centering.
- `d221742` — delivery-plan evidence update.

All current rendering and compact-layout changes remain pending a fresh full Android workflow. No previous check-run validates these commits.
## Performance hardening — milestone 153 — change-driven world redraw — 4 December 2026

Source review found that the main scene requested a complete redraw on every active gameplay frame, even though the procedural region background, portal, guide and static shard positions do not change every frame. This repeatedly executes the five-region drawing code unnecessarily. The main loop now snapshots the small enemy-position set and requests a world redraw only when enemy positions actually change; existing event-driven redraws remain for region transitions, attacks, shard collection and player recovery. The player remains a separate child CanvasItem and continues to redraw itself when moving.

- Runtime optimization: `9bcc71e87da73de1770c0a1d2d5c516e884f1b76`.
- Regression coverage: `4d8f780929f72e544298549c72f83252a9c7f7c6` checks that unchanged enemy positions do not request a redraw and changed positions do.
- Status: implemented; pending Godot UI regression and full Android workflow. No FPS or memory improvement is claimed without profiling on target hardware.
### Redraw regression follow-up

Static source review of milestone 153 caught a missing `queue_redraw()` statement in the enemy-movement branch before CI execution. The branch now explicitly queues a redraw when dictionary-backed enemy positions change; unchanged positions do not redraw. Corrective commit: `1b66bcb321a98e82b163b9504881e4e23ecbdbee`. The regression test remains in `4d8f780`. This fix is pending the first full workflow on the updated source.

### Milestone 157 — compact viewport assertion type correction (4 December 2026)

Run #235 (47244105178) reached the responsive UI test and caught two GDScript parse errors: inferred types could not be resolved for the derived compact gate and world-right-edge screen coordinates. This was a test-fixture typing issue, not a gameplay/runtime failure. Commit 45a3e27a18f165a229674921dcfa2a2f4700b2c2 now declares both derived values explicitly as float. A fresh full Android workflow is running as Run #236 (47244989893) against that exact SHA. Until it completes, the compact-world geometry, five-region render, redraw regression, Android export and manifest audit remain unvalidated on the current candidate. PR #8 remains open and unmerged.


## Full compact-world and redraw validation — Run #236 — 4 December 2026

GitHub Actions Run #236 completed successfully on source/test commit `45a3e27a18f165a229674921dcfa2a2f4700b2c2` (workflow run `47244989893`). This is the first successful full Android Gate 0 run after the uniform world-fit, five-region compact render, redraw invalidation and compact boundary/gate assertions were integrated.

Verified from the completed job log:
- Godot project import and headless startup completed without a reported script/parse error.
- Save-manager recovery/legacy compatibility tests completed.
- Gameplay-state validation and bounds tests completed.
- Responsive UI test completed, including the compact viewport render path; the workflow's polygon triangulation, script and parse error guard did not trigger.
- English/Russian localization parity tests completed.
- Offline/privacy policy tests completed.
- Android debug APK export completed.
- Exported manifest audit passed for package `com.eternia.game`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported Godot launcher alias, MAIN/LAUNCHER intent, packaged launcher icon resource and absence of INTERNET permission.
- Artifact `15794611378` (`eternia-gate0-debug-apk`) uploaded; archive size 28,379,476 bytes; archive SHA-256 `a569e11a9e6388758718450471f45edbd2fd6f85bd135c45c4e2dc9fb39af52e`; expires 11 December 2026. This is a debug validation artifact, not a production-signed release APK.

| # | Milestone | Status / evidence |
|---:|---|---|
| 158 | Validate uniform compact world fit, centered letterboxing, canonical player bounds, eastern gate visibility and all five regional compact renders | Passed Run #236 on `45a3e27` |
| 159 | Validate change-driven redraw invalidation and ensure enemy movement explicitly queues redraw | Passed with the responsive UI test in Run #236 on `45a3e27` |
| 160 | Complete full Android Gate 0 after the compact-world and redraw changes, including offline policy, export and APK manifest audit | Passed Run #236 (`47244989893`) |

The prior pending statements for milestones 152–157 are superseded by this evidence. Run #236 tests `45a3e27`; the documentation-only PR head may be later and is not misrepresented as the tested SHA. PR #8 remains open and unmerged pending the owner's single 52-point physical acceptance session at 24:00 IST on 4 December 2026 and resolution of any resulting defects.


## Android manifest audit hardening — milestone 161 — 4 December 2026

A post-pass review compared the manifest-audit workflow assertions with its success message and found that the log claimed min SDK 24 / target SDK 36 verification without explicitly asserting the two values in `aapt dump badging`. The audit now has explicit fail-closed checks for `sdkVersion:'24'` and `targetSdkVersion:'36'`, in addition to package, app label, game classification, landscape orientation, launcher alias, icon resource and INTERNET-permission checks.

- Workflow change: `d1b33b995fd72979239f4bb335a873a80e8643bb`.
- Status: implemented; requires the next Android Gate 0 run to prove the new assertions against the exported APK.
- Run #236 remains a valid successful run for the prior workflow revision; it does not validate this new audit assertion.

| # | Milestone | Status |
|---:|---|---|
| 161 | Make Android APK manifest audit explicitly assert min SDK 24 and target SDK 36 rather than only reporting those values in the success message | Implemented in `d1b33b9`; pending CI |


## Android manifest assertion verification — Run #237 — 4 December 2026

GitHub Actions Run #237 completed successfully:
- Run ID: `47246696876`
- Tested workflow/source commit: `d1b33b995fd72979239f4bb335a873a80e8643bb`
- Job: `Build offline Android debug APK` — completed / success.
- Godot import/startup, save-manager recovery, gameplay-state validation, responsive UI/render guard, localization parity, offline/privacy checks, Android debug export and artifact upload all completed.
- The exported APK manifest audit explicitly executed and passed both new fail-closed checks: `sdkVersion:'24'` and `targetSdkVersion:'36'`.
- The same audit verified package `com.eternia.game`, minimum SDK 24, target SDK 36, game classification, landscape orientation, launcher alias/MAIN/LAUNCHER/icon and absence of INTERNET permission.
- APK SHA-256: `db47b40d8385f45aef8e50710c8df52ce7affe060bbd57a464e632cb8b49d486`.
- Artifact ID `15793483549`, `eternia-gate0-debug-apk`, 28,379,467 bytes; archive SHA-256 `08b37b32410194fa0244026f0df9ad3aae2d4e2247c49deedabe208a74566624`; expires 11 December 2026.
- This remains a debug validation artifact, not a production-signed release APK.

| # | Milestone | Status / evidence |
|---:|---|---|
| 161 | Make the APK manifest audit explicitly assert minimum SDK 24 and target SDK 36 | Passed Run #237 on `d1b33b9`; log confirms both grep assertions and observed manifest values |
| 162 | Complete full Android Gate 0 with the hardened manifest audit and archive the validated debug candidate | Passed Run #237 (`47246696876`) on `d1b33b9` |

The current PR head at documentation refresh is `419b6ec32a154d24098593597bc5224e458bb5bf`; Run #237 tested `d1b33b995fd72979239f4bb335a873a80e8643bb`. Do not conflate the later documentation-only head with the tested workflow/source SHA. PR #8 remains open and unmerged pending the owner's single 52-point physical acceptance at 24:00 IST and any defect remediation.


## Offline policy scan coverage hardening — 4 December 2026

The offline/privacy regression previously enumerated a fixed list of runtime scripts. This could miss a newly added GDScript file under `project/scripts/`. Commit `a55e18f66eba9a1d308e11e5d3a5f979021d53ce` changes the test to recursively discover every `.gd` file under `res://scripts`, sort the discovered paths, verify the six required core scripts are present, and apply the existing forbidden network API and third-party tracking/advertising marker checks to every discovered runtime script.

| # | Milestone | Status / evidence |
|---:|---|---|
| 163 | Make offline/privacy static policy scan cover every runtime GDScript, including future nested scripts | Passed Run #238 (`47247745730`) on `a55e18f` |

## Recursive offline-policy scan verification — Run #238 — 4 December 2026

GitHub Actions Run #238 completed successfully:
- Run ID: `47247745730`; workflow: ETERNIA — Gate 0 Android APK; job `Build offline Android debug APK` completed / success.
- Exact tested source/test SHA: `a55e18f66eba9a1d308e11e5d3a5f979021d53ce`.
- The offline/privacy test completed with `ETERNIA offline and privacy policy tests completed.`; recursive discovery, required-core-script assertions and forbidden network/service marker checks all ran before the workflow advanced.
- Godot startup, save-manager tests, gameplay validation, responsive UI/render guard, localization parity, Android export and artifact upload completed successfully.
- APK manifest audit observed and asserted minimum SDK 24 (`sdkVersion:'24'`) and target SDK 36 (`targetSdkVersion:'36'`), package `com.eternia.game`, game classification, landscape orientation, launcher alias/MAIN/LAUNCHER/icon and absence of INTERNET permission.
- Artifact ID `15794158468`, `eternia-gate0-debug-apk`, 28,380,045 bytes; archive SHA-256 `c439f6504c5a5f875e655fade51e9b1c1e380bbaa29da8463b4e3105c784a41b`; expires 11 December 2026.
- This is a debug validation APK, not a production-signed release APK.

| # | Milestone | Status / evidence |
|---:|---|---|
| 163 | Make offline/privacy static policy scan cover every runtime GDScript, including future nested scripts | Passed Run #238 (`47247745730`) on `a55e18f` |

Run #238 validates `a55e18f`, not the later documentation-only PR head `eee6be67c4c9c0213a55c6ab30f45766bfede8a9`. PR #8 remains open and unmerged pending the owner's single 52-point physical acceptance at 24:00 IST on 4 December 2026, defect remediation if needed, and final full validation on the release candidate.


## Case-insensitive offline-policy marker detection — milestone 164 — 4 December 2026

The recursive scanner now normalizes both runtime source and forbidden markers to lowercase before matching. This closes a straightforward evasion gap where a forbidden API or service identifier written with different capitalization could evade the previous case-sensitive substring check. Two detector fixtures explicitly exercise lowercase `httpclient` and mixed-case `aDmOb` inputs.

- Implementation and regression commit: `64715d2d4d23ac4e726ab9b0bb0ffd5e75b6a99f`.
- Status: implemented; fresh Android Gate 0 validation pending.
- Run #238 validates the preceding recursive-discovery change on `a55e18f`; it does not validate milestone 164.
- The workflow is configured to run on pushes affecting `project/tests/**`; no run is currently associated with this commit, so no validation is claimed.

| # | Milestone | Status / evidence |
|---:|---|---|
| 164 | Make forbidden network/service marker matching case-insensitive and add lowercase/mixed-case detector fixtures | Implemented in `64715d2`; pending CI |


## Case-insensitive offline-policy verification — Run #239 — 4 December 2026

GitHub Actions Run #239 completed successfully:
- Run ID: `47249091163`; job `Build offline Android debug APK` completed / success.
- Exact tested source/test SHA: `64715d2d4d23ac4e726ab9b0bb0ffd5e75b6a99f`.
- The offline/privacy test completed with `ETERNIA offline and privacy policy tests completed.`; recursive discovery and lowercase/mixed-case detector fixtures passed.
- Godot startup, save-manager tests, gameplay validation, responsive UI/render guard, localization parity, Android export and artifact upload completed successfully.
- Exported APK manifest assertions passed: minimum SDK 24, target SDK 36, package `com.eternia.game`, Android game classification, landscape orientation, launcher alias/MAIN/LAUNCHER/icon, and no INTERNET permission.
- Artifact ID `15797715829`, `eternia-gate0-debug-apk`, 28,380,286 bytes; archive SHA-256 `2de4966c5544c4af0d8a8ab25da1633c6fdb4623f84e3d268790b7e40e21b899`; expires 11 December 2026.
- Debug validation APK only; not production-signed.

| # | Milestone | Status / evidence |
|---:|---|---|
| 164 | Make forbidden network/service marker matching case-insensitive and add lowercase/mixed-case detector fixtures | Passed Run #239 (`47249091163`) on `64715d2` |



## Additional offline execution-surface hardening — milestone 165 — 4 December 2026

Expanded the case-insensitive offline-policy denylist beyond network transport classes to cover script-level process execution and dynamic platform access:
- `OS.execute`
- `JavaClassWrapper`
- `ClassDB.instantiate`
- `Engine.get_singleton`

Added mixed-case process-execution and Java bridge detector fixtures. This is a preventative static policy control for an offline-only game; it does not imply any such API was present or exploited.

- Source/test commit: `34421cfea613ce490d47708e5cf434e7dc72ac9b`.
- Status: implemented; Run #240 is in progress.
- Run #239 validates milestone 164 on `64715d2`, not this expanded denylist.

| # | Milestone | Status / evidence |
|---:|---|---|
| 165 | Expand offline-policy denylist to process execution and dynamic platform bridge APIs, with detector fixtures | Implemented in `34421cf`; Run #240 pending |


## Current candidate verification and integration milestones 167–171 — 4 December 2026

The progression-integrity hardening and corrected title-screen save fixture are now covered by three consecutive successful full Android Gate 0 runs. Exact tested SHAs are recorded separately; a run is never attributed to a later commit.

| # | Milestone | Status / evidence |
|---:|---|---|
| 167 | Require the complete `level` / `xp` / `xp_to_next` progression tuple whenever any member is present | Passed Run #245 test stage; full corrected candidate subsequently passed Run #246 |
| 168 | Add regression coverage for schema-only compatibility, valid tuple, partial tuple rejection and inconsistent tuple rejection | Passed Run #245 and repeated Runs #246–#248 |
| 169 | Include progression-integrity regression in full Android workflow | Passed Runs #246–#248 |
| 170 | Repair title-screen save-preservation fixture without weakening production validation | Passed Run #246; repeated Runs #247–#248 |
| 171 | Complete full Android Gate 0 on corrected candidate, including UI, localization, offline policy, export and manifest audit | Passed Run #246 and repeated on later heads by Runs #247–#248 |

### Latest completed full Android runs

| Run | Run ID | Exact tested SHA | Result | Artifact ID |
|---:|---|---|---|---|
| 246 | 47256639221 | `c9285754260f03828ab5811539f3d8219e49fafc` | Passed | 15805790078 |
| 247 | 47257778084 | `fbfa596bd535fd921905e89b0bf171bbd215b8b5` | Passed | 15805867091 |
| 248 | 47259504267 | `21b721b5d89e8c3fa3940ab65f2cfac0e8e3e6c6` | Passed | 15804219765 |

Run #248 artifact `eternia-gate0-debug-apk` is 28,382,378 bytes; archive SHA-256 `1e5a3e7fbdcafe3d8bf3ac710df4babfc569b3c852023ba7ade8cf5f71aa0717`; APK SHA-256 `f3cb8970b38ff4bdb27cfd016fffdc4ae2928c29f3fb3e834122953a597a967e`; expires 11 December 2026. This is a CI validation APK, not the final RuStore production release.

Run #248 reconfirmed package `com.eternia.game`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported launcher alias, MAIN/LAUNCHER intent, launcher icon resource and absence of INTERNET permission. The single owner physical acceptance remains scheduled for 24:00 IST; PR #8 remains open and unmerged until acceptance, defect closure and final candidate validation.



## Latest candidate and CI action-runtime verification — 4 December 2026

**Current PR head at this register update:** `1a214e007332a94797875efd51a10c0dd3bbe005`.

Full Android Gate 0 Run #249 (`47259772177`) completed successfully against that exact SHA after updating the workflow to Node.js 24-compatible action majors:

- `actions/checkout@v7`
- `actions/setup-java@v6`
- `android-actions/setup-android@v4`
- `actions/upload-artifact@v6`

All 18 substantive stages passed, including Godot import/startup, save recovery and progression tuple integrity, gameplay state/bounds, responsive UI/modal overlays, English/Russian localization, offline/privacy policy, Android debug APK export, manifest audit and artifact upload. Java remains Temurin 17; Android SDK package selection and artifact retention were not changed.

Run #249 reconfirmed package `com.eternia.game`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported Godot launcher alias, MAIN/LAUNCHER intent, launcher icon resource and no INTERNET permission. Its job log contains no Node.js 20 deprecation warning and no `punycode` / `url.parse()` dependency deprecation warnings.

Artifact `eternia-gate0-debug-apk`, ID `15804934854`, size 28,382,382 bytes; artifact archive SHA-256 `86fa99d2e5615e837b0181ee6f74c15c2c7d1372f4a654dd1a5c1b9ded5f2ce6`; APK SHA-256 `06e22bb809972be29aa9102efe9630156c7cbff2dfb54654a1509cb8edb74b2e`; expires 11 December 2026. This remains a CI validation debug APK, not the final RuStore production release.

- [Run #249](https://github.com/ErTapanJatakia/Eternia/actions/runs/47259772177)
- [Run #249 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47259772177/artifacts/15804934854)

### Integration milestone 172

| # | Milestone | Status / evidence |
|---:|---|---|
| 172 | Upgrade Android Gate 0 actions to Node.js 24-compatible majors and verify the complete workflow | Passed Run #249 on exact source SHA `1a214e007332a94797875efd51a10c0dd3bbe005`; all 18 stages successful, no prior Node.js 20/dependency deprecation warnings observed |

PR #8 remains open and unmerged pending the owner's one comprehensive physical phone/tablet acceptance at **24:00 IST on 4 December 2026**, closure of any defects reported, and final full Android validation on the final candidate.


## Latest full Android Gate 0 validation — Run #250 — 4 December 2026

Run #250 (`47260948134`) completed successfully against exact PR source SHA `685cd86fb26781585899f6bab74f809cc6b74ac1`. All 18 substantive stages passed: checkout, Java 17, Android SDK/export components, Godot 4.7.2 and matching templates, project import, startup/script-error guard, save recovery/legacy compatibility, progression tuple integrity, gameplay state/bounds, responsive controls/modal overlays, English/Russian localization, offline/privacy policy, Android debug export, manifest audit and artifact upload.

The Node.js 24-compatible action versions (`checkout@v7`, `setup-java@v6`, `setup-android@v4`, `upload-artifact@v6`) were exercised again successfully. No Node.js 20 deprecation or `punycode` / `url.parse()` warnings were observed. Java 17 and Android SDK package selection remain unchanged.

Manifest assertions passed: package `com.eternia.game`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported Godot launcher alias, MAIN/LAUNCHER intent, launcher icon resource and no INTERNET permission.

Artifact `eternia-gate0-debug-apk`, ID `15807410157`, size 28,382,379 bytes; archive SHA-256 `07240c2af34e1c980dbf04be17648ca5852339aae84bd34690e3a7e5867a4d4c`; APK SHA-256 `27a2253fc76cf2ddcbd8982a0d2690ea888aab21222b5b42a7cad843f646a5a0`; expires 11 December 2026. This is a CI debug validation artifact, not the production-signed RuStore release.

[Run #250](https://github.com/ErTapanJatakia/Eternia/actions/runs/47260948134) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47260948134/artifacts/15807410157)

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 173 | Re-run the complete Android gate on the PR head after Node.js 24 action migration; verify manifest and artifact integrity | Passed Run #250 on exact SHA `685cd86fb26781585899f6bab74f809cc6b74ac1`; all 18 substantive stages successful |

PR #8 remains open and unmerged pending the one comprehensive physical acceptance at **24:00 IST on 4 December 2026**, defect remediation if needed, and final full Android validation.


## Latest full Android Gate 0 validation — Run #256 — 4 December 2026

Run #256 (`47263865630`) completed successfully against exact PR source SHA `85fb5b79dc7eb7e504472ad23827d26441669b00`. All 18 substantive stages passed, including project import/startup, save recovery and legacy compatibility, progression tuple integrity, gameplay state/bounds, responsive controls and modal overlays, English/Russian localization, offline/privacy policy, Android debug APK export, manifest audit and artifact upload.

This run validates the correction to the responsive UI test fixture: the window-focus notification constant is now explicitly qualified as `Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT`. The existing joystick reset implementation clears both touch and mouse ownership, resets the knob, emits a zero direction and requests redraw. The responsive UI regression stage passed on this exact source SHA.

Artifact `eternia-gate0-debug-apk`, ID `15806634759`, size 28,385,087 bytes; archive SHA-256 `38f121cc386d3d9cc69901c94d2868bdda36545e79115a932fabf5f166ccc6da`; expires 11 December 2026. This is a CI validation debug APK, not a production-signed release.

- [Run #256](https://github.com/ErTapanJatakia/Eternia/actions/runs/47263865630)
- [Run #256 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47263865630/artifacts/15806634759)

### Integration milestones 174–176

| # | Milestone | Status / evidence |
|---:|---|---|
| 174 | Multi-touch joystick ownership and pointer-release regression | Passed Run #252 on exact SHA `6d932d90e83fe21f0975b143e3f881b2cab53a8b` |
| 175 | Clear stale joystick ownership on reset; verify fresh pointer reacquisition | Implementation present in `joystick.gd`; full Android gate passed Run #256 on exact SHA `85fb5b79dc7eb7e504472ad23827d26441669b00` |
| 176 | Correct the UI test's window-focus notification constant reference | Passed Run #256 on exact SHA `85fb5b79dc7eb7e504472ad23827d26441669b00`; all 18 substantive stages successful |

Run #255 (`47263096232`) failed at the responsive UI test fixture because the notification constant was unqualified; it did not reach Android export. The fixture correction was committed as `85fb5b79` and validated by the successful full Run #256. This distinction is retained in the CI history; Run #255 is not represented as a passing run.

The latest completed full Android validation is Run #256. PR #8 remains open and unmerged pending the owner's single comprehensive physical phone/tablet acceptance at **24:00 IST on 4 December 2026**, remediation of any reported defects, and final full Android validation on the final candidate.


## Latest full Android Gate 0 validation — Run #257 — 4 December 2026

Run #257 (`47264163493`) completed successfully on exact PR-head source SHA `1fb9e2ee2447c22eef58ffc3804fa9286f31cd6e`. All 18 substantive stages passed: checkout, Java 17, Android SDK/export components, Godot and matching templates, project import, startup/script-error guard, save recovery and legacy compatibility, progression tuple integrity, gameplay validation/bounds, responsive controls/modal overlays, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload.

The APK manifest audit and upload stages passed. Artifact `eternia-gate0-debug-apk`, ID `15807523593`, size 28,385,086 bytes; archive SHA-256 `d4c1d9809999f4182877085a07b4212c76c98b5e9daef23c4049cfb69ae1b309`; expires 11 December 2026. Debug validation APK only; not production-signed.

- [Run #257](https://github.com/ErTapanJatakia/Eternia/actions/runs/47264163493)
- [Run #257 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47264163493/artifacts/15807523593)

### Integration milestones 177–180

| # | Milestone | Status / evidence |
|---:|---|---|
| 177 | Record Run #256 full Android evidence in the delivery register | Recorded in PR evidence update; exact tested SHA `85fb5b79dc7eb7e504472ad23827d26441669b00` |
| 178 | Refresh PR #8 description with Run #256 evidence and merge/physical-acceptance gate | Updated; PR #8 remains open/unmerged |
| 179 | Run the complete Android Gate 0 against the documentation-updated candidate | Passed Run #257 on exact SHA `1fb9e2ee2447c22eef58ffc3804fa9286f31cd6e`; all 18 substantive stages successful |
| 180 | Refresh the v1 delivery register with Run #257 exact-SHA and artifact evidence | In progress in this documentation commit; full Android validation will run on the resulting commit |

Run #257 is the latest completed passing full Android gate and tests the current PR head. This new register refresh is documentation-only; its commit SHA must not be described as tested until the next workflow completes. PR #8 remains open and unmerged pending the owner's one comprehensive 52-point phone/tablet physical acceptance at **24:00 IST on 4 December 2026**, remediation of any reported defects, and final full Android validation on the final candidate.


## Latest full Android Gate 0 validation — Run #258 — 4 December 2026

Run #258 (`47264585860`) completed successfully on exact PR-head SHA `ef11ce676742b718c5b03847913a2cf64bccf430`. All 18 substantive stages passed, including checkout, Java 17, Android SDK/export components, Godot and matching templates, project import, startup/script-error guard, save backup recovery and legacy compatibility, progression tuple integrity, gameplay validation/bounds, responsive controls/modal overlays, English/Russian localization, offline/privacy policy, Android debug APK export, APK manifest audit and artifact upload.

Artifact `eternia-gate0-debug-apk`, ID `15808172319`, size 28,385,095 bytes; archive SHA-256 `f0202a361f19fe4332936e6a5a895862fe9b90350b75b2136fc8485781294e30`; expires 11 December 2026. This is a CI debug validation APK, not a production-signed release.

- [Run #258](https://github.com/ErTapanJatakia/Eternia/actions/runs/47264585860)
- [Run #258 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47264585860/artifacts/15808172319)

### Integration milestone 180

| # | Milestone | Status / evidence |
|---:|---|---|
| 180 | Refresh the v1 delivery register with Run #257 exact-SHA and artifact evidence | Completed in commit `ef11ce6`; that exact commit then passed all 18 substantive stages in Run #258 |

Run #258 validates the current PR head `ef11ce6`. This latest update to the delivery register is documentation-only and will require its own validation if the register is edited again. PR #8 remains open and unmerged pending the owner's single comprehensive 52-point phone/tablet physical acceptance at **24:00 IST on 4 December 2026**, remediation of any reported defects, and final full Android validation on the final candidate.

## Original art, animation and audio integration — 4 December 2026

The original creative foundation is integrated directly into the Godot project without paid asset packs, external runtime downloads, network access or additional dependencies:
- `player.gd` draws the original Wayfarer character and animates idle, walking, attack, hit and interaction states.
- `world_fx.gd` draws five distinct regional ambience treatments, original regional guides, enemy actors, collectible shards and animated portal treatments.
- `audio_manager.gd` synthesizes five region-specific looped music themes and seven original sound-event profiles locally at runtime; title/HUD mute controls persist in `user://eternia_settings.cfg`.
- `creative_integration_test.gd` is part of Android Gate 0 and exercises player states, generated music/SFX, region switching and persisted mute.

### Creative integration validation — Run #274

Run #274 (`47267826177`) passed on exact tested SHA `05cbe64f496abd6256ac8adff71befee07ef3202`. All 19 substantive stages passed, including the new creative integration test, English/Russian localization, offline/privacy policy, Android debug APK export, manifest audit and artifact upload. Artifact ID `15809113233`, 28,400,882 bytes; archive SHA-256 `6cd3a5bbd56ebfa68d63a934b031793b0865778519435afb4555e4989eb324ba`; expires 11 December 2026. This is a debug validation APK, not a production-signed release.

### Creative follow-up refinements after Run #274

The following changes are on the later PR head and are not covered by Run #274:
- Correct the sound-profile data type and explicitly exercise all seven sound events.
- Verify all five regional music waveforms are distinct.
- Play hit feedback on non-lethal as well as lethal enemy impacts.
- Add short-lived animated hit, collection and portal effect rings/particles, connect them to gameplay events, and test their expiry lifecycle.

| # | Milestone | Status / evidence |
|---:|---|---|
| 184 | Original Wayfarer character art and idle/walk/attack/hit/interact animation foundation | Passed Run #274 creative regression on `05cbe64` |
| 185 | Original regional guide and enemy actor animation states | Passed Run #274 creative regression on `05cbe64` |
| 186 | Five-region procedural visual identity and animated ambient treatment | Passed Run #274 creative regression on `05cbe64` |
| 187 | Combat, shard collection and portal transient visual effects | Implemented after Run #274; next full gate pending |
| 188 | Offline procedural audio manager and sound-event integration | Passed initial Run #274; follow-up profile-type and all-event coverage pending next full gate |
| 189 | Five original regional music themes and soundscape switching | Passed initial Run #274; explicit five-waveform distinctness test pending next full gate |
| 190 | Audio settings, mute controls and persistence | Passed Run #274 creative regression on `05cbe64` |
| 191 | Full Android creative integration regression | Passed Run #274 on `05cbe64`; follow-up refinements require next full gate |
| 192 | Correct sound-event profile typing to `Dictionary` | Implemented; pending next full gate |
| 193 | Exercise all seven sound events and assert five distinct regional music waveforms | Implemented; pending next full gate |
| 194 | Play non-lethal enemy hit SFX in addition to lethal defeat SFX | Implemented; pending next full gate |
| 195 | Add bounded transient combat/collection/portal visual effects | Implemented; pending next full gate |
| 196 | Connect transient effects to gameplay and test effect lifecycle cleanup | Implemented; pending next full gate |

The current PR head is later than the Run #274 tested SHA. Do not treat the follow-up refinements as CI-accepted until the next full Android Gate 0 run passes against their exact commit.

## Latest full Android Gate 0 validation — Run #283 — 4 December 2026

Run #283 (`47270025871`) completed successfully on exact tested SHA `cf098ae24b065c8ef260f59144630a2c5447df96`. All 19 substantive stages passed: checkout, Java 17, Android SDK/export components, Godot and matching templates, project import, startup/script-error guard, save recovery and legacy compatibility, progression tuple integrity, gameplay validation/bounds, responsive controls/modal overlays, original art/animation/audio and persisted mute regression, English/Russian localization, offline/privacy policy, Android debug APK export, APK manifest audit and artifact upload.

Artifact `eternia-gate0-debug-apk`, ID `15810796434`, size 28,403,083 bytes; archive SHA-256 `08212370d7daa9d2ff259f35ec20b3f80e7482f7cd82100b4b7588438e842505`; expires 11 December 2026. Debug validation APK only; not production-signed.

- [Run #283](https://github.com/ErTapanJatakia/Eternia/actions/runs/47270025871)
- [Run #283 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47270025871/artifacts/15810796434)

## Proximity-aware regional guide interaction — Run #285 — 4 December 2026

Regional guide rendering now reacts to player proximity: guides turn their gaze towards the player, show a pulsing engagement ring and display a small interaction cue only while the player is within the existing 105-unit gameplay interaction radius. The regression test verifies the inclusive 105-unit boundary and cue removal immediately outside the boundary. This remains a presentation-only enhancement; it does not alter quest state, interaction distance, save schema or progression logic.

Run #285 (`47270347944`) completed successfully on exact tested PR-head SHA `fd49f56f20ac8dd23f19df1b766d75f69e47200e`. All 19 substantive Android Gate 0 stages passed, including project import, startup, save/progression/gameplay/UI regressions, creative integration, guide-engagement tests, localization, offline/privacy checks, Android debug export, manifest audit and artifact upload.

Artifact `eternia-gate0-debug-apk`, ID `15811061078`, size 28,403,761 bytes; archive SHA-256 `7dabc1f5f205630502f1cfefe9e8a6edc3852fa2f2e52031bd4480dc7463ab77`; expires 11 December 2026. Debug validation APK only; not production-signed.

- [Run #285](https://github.com/ErTapanJatakia/Eternia/actions/runs/47270347944)
- [Run #285 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47270347944/artifacts/15811061078)

### Integration milestones 192–199

| # | Milestone | Status / evidence |
|---:|---|---|
| 192 | Correct sound-event profile typing to named Dictionary fields | Passed Run #283 on exact SHA `cf098ae` |
| 193 | Exercise all seven sound events and assert five distinct regional music waveforms | Passed Run #283 creative regression |
| 194 | Play non-lethal enemy hit SFX in addition to lethal defeat SFX | Passed Run #283 creative regression |
| 195 | Add bounded transient combat/collection/portal visual effects | Passed Run #283 creative regression |
| 196 | Connect transient effects to gameplay and test effect lifecycle cleanup | Passed Run #283 creative regression |
| 197 | Add player-facing gaze and proximity-sensitive interaction cue for regional guides | Passed Run #285 on exact PR head `fd49f56` |
| 198 | Test guide engagement at the exact 105-unit boundary and immediately outside it | Passed Run #285 creative regression |
| 199 | Re-run complete Android Gate 0 on the guide-interaction candidate | Passed Run #285; all 19 substantive stages and artifact upload successful |

PR #8 remains open and unmerged. The latest exact PR head `fd49f56f20ac8dd23f19df1b766d75f69e47200e` has a complete passing Android Gate 0. The single comprehensive phone/tablet physical acceptance remains scheduled for **24:00 IST on 4 December 2026**; any resulting defects must be remediated and the final candidate revalidated before merge.


## Latest creative integration and Android validation — Run #288 — 4 December 2026

- Run #288 (`47275372194`) completed successfully on exact source SHA `949cd146320e9113ef738bf6e5203de9dc478171`. All 19 substantive Android Gate 0 stages passed, including Godot import/startup, save recovery and progression integrity, gameplay validation/bounds, responsive UI/modal tests, creative integration, English/Russian localization, offline/privacy checks, Android debug export, APK manifest audit and artifact upload.
- Artifact `15812719666`, 28,404,260 bytes; archive SHA-256 `c4243556b095f1c81aeff82572e86bad54e76fecd2a0e1c00e70f560cf84abf7`; expires 11 December 2026. Debug validation APK only; not production-signed.
- [Run #288](https://github.com/ErTapanJatakia/Eternia/actions/runs/47275372194) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47275372194/artifacts/15812719666).
- Milestones 201–203: timed regional guide greeting gestures, cadence/idle/regional-variation regression, and full Android validation. All passed on the exact SHA above.

## Gameplay simulation input hardening — 4 December 2026

Static review found that the public gameplay tick accepted negative, zero, or non-finite frame deltas and non-finite player coordinates. While ordinary engine frame deltas are finite and positive, malformed values supplied by a future caller or regression fixture could corrupt cooldown/timer state. The simulation now fails closed before mutating state when the frame delta is non-finite or non-positive, or the player coordinates are non-finite. Regression coverage verifies negative, zero, NaN delta and NaN player coordinate rejection, plus unchanged cooldown and enemy positions.

- `1b794d86a8041647c188ec09b1db8520625be713` — gameplay frame-input guard.
- `25fbc596f89b7e273473336538b17e930ed6036b` — invalid-frame regression tests.
- Milestones 204–205 are implemented; full Android validation on this newer head is pending. Do not attribute Run #288 to these later commits.

PR #8 remains open and unmerged pending a fresh full Android Gate 0 on the current head and the owner's single comprehensive physical acceptance at 24:00 IST on 4 December 2026, plus defect closure and final release preparation.


## Gameplay action-coordinate hardening — 4 December 2026

A follow-on review extended the finite-coordinate boundary from the simulation tick to the other public player-action entry points. attack() now rejects non-finite player coordinates before starting its cooldown or mutating an enemy; interact() returns a safe no-interaction result before guide/portal checks. Regression coverage exercises infinite attack coordinates and NaN interaction coordinates, asserting that cooldown, enemy health, quest stage and region remain unchanged.

- df9034f1ef6f2ace9b096740be82d4e4451a26f7 — reject non-finite coordinates in player interaction and attacks.
- 2fab8384269a8b6ee53942371fdf8cce0cd1f77d — add invalid-coordinate action-entry regression coverage.
- Milestones 206–207 are implemented; automated validation on these new commits is pending.

## Latest full Android Gate 0 validation — Run #291 — 4 December 2026

Run #291 (47276960815) completed successfully on exact PR-head source SHA d23a1c5476faebedf3a152a8540e0693353dfa48. All 19 substantive stages passed: checkout, Java 17, Android SDK/export components, Godot and matching templates, project import, startup/script-error guard, save backup recovery and legacy compatibility, progression tuple integrity, gameplay state/bounds, responsive controls/modal overlays, original art/animation/audio and persisted mute settings, English/Russian localization, offline/privacy runtime policy, Android debug APK export, APK manifest audit and artifact upload.

The run's gameplay validation stage therefore confirms the earlier frame-input guard and its negative/zero/NaN regression tests on the exact SHA above. The newer action-coordinate hardening commits listed in the preceding section were created after this run and are not covered by Run #291.

Artifact eternia-gate0-debug-apk, ID 15812664076, size 28,405,164 bytes; archive SHA-256 aa4eb73f50a78543b6c49d7d5af1aa2ccc0225cb8897f4ffd9c3f59b63676dad; expires 11 December 2026. This is a CI debug validation APK, not a production-signed RuStore release.

- [Run #291](https://github.com/ErTapanJatakia/Eternia/actions/runs/47276960815)
- [Run #291 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47276960815/artifacts/15812664076)

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 204 | Reject invalid gameplay frame delta and non-finite player coordinates before simulation mutation | Passed Run #291 on exact SHA d23a1c5476faebedf3a152a8540e0693353dfa48 |
| 205 | Verify invalid frame inputs preserve cooldown and enemy state; zero delta is a no-op | Passed Run #291 gameplay validation stage |
| 206 | Reject non-finite coordinates in attack and interaction entry points before state mutation | Implemented in df9034f; CI pending |
| 207 | Verify malformed attack/interaction coordinates cannot mutate cooldown, enemy health, quest or region | Implemented in 2fab838; CI pending |

PR #8 remains open and unmerged. Run #291 is the latest completed full Android pass, but it validates d23a1c5, not the later action-coordinate commits or this evidence update. A fresh full Android Gate 0 is required against the final current head before the physical acceptance/release gate.


## Full Android Gate 0 validation — Run #294 — 4 December 2026

Run #294 (47277451007) completed successfully on exact PR-head SHA 9a300db49b1db92d859f8fe2e6e02683ccffa84d. All 19 substantive stages passed, including the gameplay state validation stage. This run includes the action-coordinate guards and regression tests from commits df9034f1ef6f2ace9b096740be82d4e4451a26f7 and 2fab8384269a8b6ee53942371fdf8cce0cd1f77.

Artifact eternia-gate0-debug-apk, ID 15813253604, size 28,405,658 bytes; archive SHA-256 e1aa941fcd71505ebf6414174e83a8573f9bb72f40fe8eed89076bfd1e0ad719; expires 11 December 2026. This is a CI debug validation APK, not a production-signed RuStore release.

- [Run #294](https://github.com/ErTapanJatakia/Eternia/actions/runs/47277451007)
- [Run #294 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47277451007/artifacts/15813253604)

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 206 | Reject non-finite coordinates in attack and interaction entry points before state mutation | Passed Run #294 on exact SHA 9a300db49b1db92d859f8fe2e6e02683ccffa84d |
| 207 | Verify malformed attack/interaction coordinates cannot mutate cooldown, enemy health, quest or region | Passed Run #294 gameplay validation stage |

Run #294 supersedes the prior pending status for milestones 206–207. The next full-gate validation must still be repeated after any subsequent source changes; physical acceptance remains reserved for the agreed 2400H IST checkpoint.


## World-effects input hardening — 4 December 2026

Extended the invalid-frame and coordinate protections to the animated world-effects layer. The renderer now ignores non-finite or non-positive frame deltas before updating its animation clock or transient-effect ages. `trigger_effect()` rejects non-finite coordinates before adding an effect. Creative integration regressions verify that NaN/negative frame deltas leave the animation clock and effect age unchanged, and infinite/NaN effect coordinates do not add entries.

- e50226e6c64411faef3012b5b4ba72f8a199e643 — guard world-effects updates and effect creation.
- a2e1c00d363dcd0e20f51f3d70822d17de1dc4e0 — add creative integration regressions for invalid world-effects inputs.
- Milestones 208–209 implemented; full Android CI pending.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 208 | Reject non-finite/non-positive world-effects frame deltas and non-finite effect coordinates | Implemented in e50226e; CI pending |
| 209 | Verify invalid effects input leaves animation clock/effect ages intact and creates no malformed effect | Implemented in a2e1c00; CI pending |


## Main-loop and autosave input hardening — 4 December 2026

The active gameplay `_process()` now rejects non-finite and non-positive frame deltas before simulation, collection checks or autosave accounting. This closes the remaining cross-layer path where an invalid tick could leave the gameplay simulation unchanged but poison `autosave_elapsed`. Main UI integration coverage injects NaN and negative deltas during an active journey and verifies player position, enemy position and autosave timing remain unchanged.

- 238095c1cf4ade58d9a27c7a7276b4e81ad6ccb4 — guard the main gameplay loop before simulation and autosave processing.
- 5912c4f4f62b460f6fd9ada0d7a7090e004f8220 — add invalid-frame main-loop regression tests.
- Milestones 210–211 implemented; CI pending.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 210 | Reject invalid frame deltas before main gameplay loop and autosave timer | Implemented in 238095c; CI pending |
| 211 | Verify NaN/negative frame deltas preserve player, enemy and autosave state | Implemented in 5912c4; CI pending |


## Latest full Android Gate 0 validation — Run #302 — 4 December 2026

Run #302 (`47277870959`) passed all 19 substantive stages on exact PR-head SHA `0f19e6734ee9e783f076e4c53827363118dba8d5`. This run includes world-effects invalid-input guards and main-loop/autosave invalid-delta guards. Project import/startup, save recovery/legacy compatibility, progression integrity, gameplay state/bounds, responsive/modal UI, creative integration, English/Russian localization, offline/privacy checks, Android debug export, APK manifest audit and artifact upload all succeeded.

Artifact `eternia-gate0-debug-apk`, ID `15814202232`, size 28,406,823 bytes; archive SHA-256 `7c56e023d2b5d1dc6422a774f1453618a34674dc0c655dd0559cece471dd3365`; expires 11 December 2026. This is a CI debug validation APK, not a production-signed RuStore release.

- [Run #302](https://github.com/ErTapanJatakia/Eternia/actions/runs/47277870959)
- [Run #302 artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47277870959/artifacts/15814202232)

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 208 | Reject non-finite/non-positive world-effects frame deltas and non-finite effect coordinates | Passed Run #302 on exact SHA `0f19e673` |
| 209 | Verify invalid effects input leaves animation clock/effect ages intact and creates no malformed effect | Passed Run #302 creative integration stage |
| 210 | Reject invalid frame deltas before main gameplay loop and autosave timer | Passed Run #302 on exact SHA `0f19e673` |
| 211 | Verify NaN/negative frame deltas preserve player, enemy and autosave state | Passed Run #302 main UI integration stage |

The subsequent bounded-effect storage and event-kind validation commits are newer than Run #302 and require a fresh full Android Gate 0. PR #8 remains open and unmerged pending the single comprehensive physical acceptance at 24:00 IST on 4 December 2026, remediation of any reported defects, and final-candidate validation.

## Bounded transient visual-effect input — 4 December 2026

Transient world effects now accept only the known `hit`, `collect` and `portal` event kinds, clamp finite coordinates to the canonical 1280×720 world, and retain at most 32 active effects (dropping the oldest when a burst exceeds the cap). Creative integration coverage verifies unsupported-kind rejection, coordinate clamping and the hard storage bound under a 40-event burst.

- `6fdaf37863995fe6301ac4c76ad128899ea80099` — validate and bound transient effect creation.
- `804f993ce40a628a5018a1f34e4a39589413c15d` — add event-kind, coordinate and burst-cap regressions.
- Milestones 212–213 are implemented; fresh full Android CI is pending.


## Full Android Gate 0 validation — Run #305 — 4 December 2026

Run #305 (`47278417637`) passed all 19 substantive stages on exact PR-head SHA `82f75074fd0a02b106635b6f671814bf2b73b485`. The validation includes the bounded transient-effect event implementation and regression coverage (milestones 212–213), as well as the previously validated world-effects and main-loop invalid-input guards (milestones 208–211).

- [Run #305](https://github.com/ErTapanJatakia/Eternia/actions/runs/47278417637)
- Artifact `eternia-gate0-debug-apk`, ID `15814771229`, size 28,407,563 bytes.
- Artifact archive SHA-256: `7865fa95f54710155f000aadc0f6712eeebc732ee7e854bbc438cbe4de10be79`.
- Artifact expiry: 11 December 2026.

This is an Android debug validation APK, not a production-signed release. The candidate is now fully validated by CI on the exact PR head. Physical acceptance and final release gates remain outstanding; PR #8 remains open and unmerged.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 212 | Validate transient effect event kinds and clamp world coordinates | Passed Run #305 creative integration stage |
| 213 | Bound transient effect storage to 32 and verify burst handling | Passed Run #305 creative integration stage |


## Player-controller invalid-frame hardening — 4 December 2026

The player controller now rejects non-finite and non-positive frame deltas before changing animation time, action-animation countdown, movement or position. Creative integration coverage injects NaN and negative deltas while movement input and a hit animation are active, then verifies player position, animation clock and action duration remain unchanged.

- `78151ccca8c314dd17c7aa983a354da681cbef60` — guard player-controller frame updates.
- `c548e16abe271ac0693a7b8d8839defb1e1d1126` — add invalid player-frame regression checks.
- Milestones 215–216 implemented; full Android validation on this newer source is pending.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 214 | Refresh the delivery-plan candidate record and validate its exact source | Passed Run #306 on exact SHA `0ecb3fb56cf71d5b14a6d8cadebdf7e191e3c9e4` |
| 215 | Reject non-finite/non-positive frame deltas before player animation and movement mutation | Implemented in `78151cc`; CI pending |
| 216 | Verify invalid player deltas preserve position, animation clock and active action duration | Implemented in `c548e16`; CI pending |

## Full Android Gate 0 validation — Run #306 — 4 December 2026

Run #306 (`47278996512`) passed all 19 substantive stages on exact PR-head SHA `0ecb3fb56cf71d5b14a6d8cadebdf7e191e3c9e4`. All stages, including the creative integration suite, Android debug export, manifest audit and artifact upload, completed successfully.

- [Run #306](https://github.com/ErTapanJatakia/Eternia/actions/runs/47278996512)
- Artifact `eternia-gate0-debug-apk`, ID `15814418126`, size 28,407,556 bytes.
- Artifact archive SHA-256: `1a3d3c2e09ce590680279431e6102a917d29d2cd9c9dba82d3691d16750cdc55`.
- Artifact expiry: 11 December 2026.

Run #306 validates the source through milestone 214, not the later player-controller hardening commits. The next full Android Gate 0 must validate the exact new head before the physical acceptance/release gate. PR #8 remains open and unmerged.


## Player-controller and virtual-input hardening — 4 December 2026

The player controller now rejects non-finite/non-positive frame deltas and invalid movement speed before mutation. It also rejects a non-finite combined keyboard/virtual movement vector before advancing animation time, moving the player or consuming action-animation duration. Creative integration tests inject NaN and negative frame deltas and a NaN virtual direction, verifying that position, animation clock and active action duration remain unchanged.

- `78151ccca8c314dd17c7aa983a354da681cbef60` — reject invalid player frame deltas.
- `fe0ab73a9fad55ab41036bd835b95134bd469e8a` — validate movement speed and movement vector inputs.
- `2571ea7330a14defe9dfe1d52b21ae69a2833929` — cover invalid frame deltas and NaN virtual movement input.
- `4b2bc524ab2cdd579fbd5de2fe2bf4c80b250888` — validate movement vector before advancing animation time.

## Full Android Gate 0 validation — Run #312 — 4 December 2026

Run #312 (`47279642576`) passed all 19 substantive stages on exact PR-head SHA `4b2bc524ab2cdd579fbd5de2fe2bf4c80b250888`. The creative integration suite passed with the player-controller regressions, alongside all save, gameplay, UI, localization, offline/privacy, Android export and manifest checks.

- [Run #312](https://github.com/ErTapanJatakia/Eternia/actions/runs/47279642576)
- Artifact `eternia-gate0-debug-apk`, ID `15815440500`, size 28,408,883 bytes.
- Artifact archive SHA-256: `1a48890f5ea64a72fd0cb7ad4fa2d56db2417689444214fb03166d3377c87ec7`.
- Artifact expiry: 11 December 2026.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 214 | Refresh delivery-plan candidate evidence and validate exact candidate SHA | Passed Run #306 on `0ecb3fb56cf71d5b14a6d8cadebdf7e191e3c9e4` |
| 215 | Reject invalid/non-positive player frame deltas and invalid movement speed | Passed Run #312 creative integration stage |
| 216 | Verify invalid frame deltas preserve position, animation clock and active action duration | Passed Run #312 creative integration stage |
| 217 | Reject non-finite combined movement vectors before player-state mutation | Passed Run #312 creative integration stage |
| 218 | Verify NaN virtual movement input preserves position and animation clock | Passed Run #312 creative integration stage |

Run #312 validates the exact current player-controller candidate. This evidence refresh commit itself requires a new full workflow; do not attribute Run #312 to the following documentation-only commit. PR #8 remains open and unmerged pending the single comprehensive physical acceptance at 24:00 IST, any defect closure, and the final release gate.


## Virtual joystick pointer-geometry hardening — 4 December 2026

The virtual joystick now rejects non-finite pointer coordinates, non-finite/zero layout dimensions and non-finite pointer-vector lengths before division or direction emission. Invalid geometry resets pointer ownership and the knob to neutral. Valid large pointer offsets remain clamped to the configured joystick radius.

- `6354c0d3eb8ee6fc81996e2334ee72fe7ce0750f` — validate pointer coordinates and joystick geometry.
- `654d374dfde5358c0eb163ff9caafceb63734082` — test zero-sized controls, NaN pointer input and large finite pointer offsets.
- Milestones 219–220 implemented; full Android Gate 0 validation pending.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 219 | Reject non-finite pointer coordinates and invalid joystick geometry before calculating direction | Implemented; CI pending |
| 220 | Verify zero-size reset, NaN reset and finite radius clamping | Implemented; CI pending |

Run #313 passed on exact documentation candidate SHA `b8618a860a135cbab2a202633635515bedb3f10c` (Run ID `47279915264`). Its debug validation artifact is `15814679309`, archive SHA-256 `e2a55f091b8f0c91d4ffeaf28bd26cbd4c09df1d12c5de1bc6a2768f3e7a5ebf`. The joystick commits above are newer than Run #313 and require a fresh full Android Gate 0.


## Simulation frame and world-boundary hardening — 4 December 2026

Player, main-loop and world-simulation updates now reject frame deltas above 0.25 seconds before mutating movement, animation, autosave, enemy timers or combat state. The world simulation also rejects player coordinates outside the canonical playable bounds before processing enemy pursuit or attacks. This prevents debugger pauses, severe frame stalls or malformed coordinates from producing large movement jumps and unintended combat updates.

- `d6dc599c883b86b17ec38221252c3af21b4eb45c` — bound player-controller simulation frame deltas.
- `57685714569d7add3517d64a15b3875ba1e81900` — bound main gameplay-loop frame deltas before autosave and world updates.
- `0220507d191faabb1aa7e0042171b599dcb8bb2e` — reject oversized world frames and out-of-world player coordinates.
- `3361f4f68c9d21233f0491fb9718c6e3040cca8b` — add regression coverage for oversized frame deltas and out-of-world simulation input.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 223 | Reject oversized player-controller frame deltas before movement/animation mutation | Implemented; full Gate 0 pending |
| 224 | Reject oversized main-loop frame deltas before autosave and gameplay mutation | Implemented; full Gate 0 pending |
| 225 | Reject oversized world-simulation frames and player coordinates outside canonical world bounds | Implemented; full Gate 0 pending |
| 226 | Verify oversized frames preserve player/enemy positions, animation/action timers, enemy attack timers and health | Implemented; full Gate 0 pending |

The 0.25-second guard is a fail-closed simulation bound, not a change to normal input cadence. The next full Android Gate 0 must validate the exact candidate containing milestones 223–226.


## World-effects frame-bound hardening — 4 December 2026

The visual-effects process now rejects non-finite, non-positive and oversized frame deltas above 0.25 seconds before advancing ambient animation time or transient-effect ages. Regression coverage verifies invalid/oversized frames leave both clocks unchanged and that transient effects still expire over multiple valid bounded frames.

- Milestone 230: reject oversized world-effects frame deltas before mutating visual clocks — implemented.
- Milestone 231: verify oversized-frame no-op and bounded-frame transient-effect expiry — implemented.

Full Android Gate 0 validation is pending on the exact commit containing this change.


## Player action-request hardening — 4 December 2026

Player animation requests now accept only the supported `attack`, `hit` and `interact` states and reject non-finite, non-positive or greater-than-0.6-second durations before changing the current action state or timer. Regression coverage injects an unknown action, NaN duration, negative duration and oversized duration, then verifies the active animation state and timer remain unchanged.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 232 | Restrict player action requests to supported animation states and finite bounded durations | Implemented; exact-SHA Gate 0 pending |
| 233 | Verify malformed action requests preserve the active animation state and duration | Implemented; exact-SHA Gate 0 pending |



## Canonical player-action coordinate hardening — 4 December 2026

The public gameplay `attack()` and `interact()` entry points now reject finite coordinates outside the canonical player world bounds (x 28–1252, y 155–692), in addition to rejecting non-finite coordinates. Rejection occurs before attack cooldown, enemy health, quest stage or region state can mutate. Regression coverage tests all four out-of-bounds edges and confirms the inclusive minimum boundary remains valid for combat.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 234 | Enforce canonical bounds at public attack and interaction entry points | Implemented; exact-SHA Gate 0 pending |
| 235 | Verify out-of-bounds actions are no-ops and valid boundary coordinates remain accepted | Implemented; exact-SHA Gate 0 pending |

## Canonical player-action bounds — exact-SHA validation completed — 4 December 2026

Run #331 (`47289834172`) passed all 19 substantive Android Gate 0 stages on exact PR-head SHA `d1d2d7aaa560c7da3e171a3818f09e75114eaaea`. The gameplay-state validation stage passed the public `attack()` and `interact()` coordinate guards and their regressions: non-finite coordinates, all four finite out-of-bounds edges, no cooldown/health/quest/region mutation on rejection, and acceptance of the inclusive minimum playable boundary.

- Run: https://github.com/ErTapanJatakia/Eternia/actions/runs/47289834172
- Artifact: `eternia-gate0-debug-apk`, ID `15820002725`, size 28,413,020 bytes.
- Artifact archive SHA-256: `0f3be89169f5e7a187be8f39b70707afa10ed613f33eb2c61b1e53f924cd6641`.
- Artifact expiry: 11 December 2026.
- Artifact type: CI Android debug validation APK; not production-signed.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 234 | Enforce canonical bounds at public attack and interaction entry points | Passed Run #331 on exact SHA `d1d2d7aaa560c7da3e171a3818f09e75114eaaea` |
| 235 | Verify out-of-bounds actions are no-ops and valid boundary coordinates remain accepted | Passed Run #331 gameplay-state validation stage |

Run #331 also passed project import/startup, save backup recovery and legacy compatibility, progression tuple integrity, responsive controls/modal overlays, creative integration, English/Russian localization, offline/privacy runtime policy, Android debug export and exported APK manifest audit. All 19 substantive workflow stages completed successfully.

The candidate remains a debug validation build. Physical acceptance remains reserved for the owner's single 24:00 IST session; PR #8 remains open and unmerged pending that acceptance, defect closure if needed, and final-candidate validation.

## Local settings type validation — implementation awaiting Gate 0 — 4 December 2026

- `project/scripts/main.gd` now accepts the persisted audio-enabled preference only when its ConfigFile value is an actual boolean. Unexpected types fail safely to audio enabled rather than relying on permissive Variant-to-bool coercion.
- `project/tests/main_ui_test.gd` now injects a malformed string value (`"false"`), verifies the runtime defaults safely to enabled, and verifies the next settings write persists a real boolean.
- | # | Integration milestone | Status |
- |---:|---|---|
- | 236 | Validate persisted audio setting type and apply a safe default for malformed local configuration | Implemented; full Android Gate 0 pending |
- | 237 | Regression-test malformed audio setting fallback and typed persistence | Implemented; full Android Gate 0 pending |

Run #332 passed all 19 substantive Android Gate 0 stages on exact SHA `e8f85f72e5a50e252c633bd8903624543f6da100`, including the delivery-plan evidence update for milestones 234–235. Its debug validation artifact is ID `15820262947`, size 28,413,033 bytes, archive SHA-256 `11b57038694a5bc2f33992fded8957c85df65a085d8a8f94adfceb04a64ea88d`, expiring 11 December 2026. It is not production-signed.


## Save-envelope timestamp hardening — Run #334 — 4 December 2026

- Commit `e7ed3c62f8fb1dda8b6465ddafd060108b131275` validates the optional `saved_at_unix` field during primary/backup payload parsing.
- If present, the timestamp must be a finite numeric value and non-negative. Malformed string, boolean and negative values are rejected; an absent timestamp remains accepted for legacy-compatible envelopes.
- Regression tests verify malformed timestamp rejection, recovery from a valid backup, continued readability of the backup, and acceptance of a timestamp-absent compatible save.
- **Run #334** (`47293193182`) passed all 19 substantive Android Gate 0 stages on the exact tested SHA `e7ed3c62f8fb1dda8b6465ddafd060108b131275`, including save recovery/legacy compatibility, progression integrity, gameplay bounds, responsive UI, creative checks, localization, offline/privacy, Android debug export, APK manifest audit and artifact upload.
- Artifact `15821200966`, 28,413,729 bytes; archive SHA-256 `4946005088566352ad253d8b56119aeca43c2a81d7dcb1db8a3c9d3ecb02cafc`; expires 11 December 2026. Debug validation APK only, not production-signed.
- [Run #334](https://github.com/ErTapanJatakia/Eternia/actions/runs/47293193182) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47293193182/artifacts/15821200966).

Integration milestones 238–239: reject malformed persisted save timestamps while preserving legacy-compatible timestamp absence; verify backup recovery and valid timestamp-absent envelope acceptance. Both passed Run #334.

## Full Android Gate 0 evidence refresh — Run #335 — 4 December 2026

- **Run #335** (`47295606660`) completed successfully on the exact PR-head source SHA `7abbb491d252bfcb35846fdf352f4adc8599df1e`. All 19 substantive workflow stages passed: Java/Android toolchain setup, Godot import/startup, save recovery and legacy compatibility, progression integrity, gameplay validation/bounds, responsive UI/modal regression, original art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, exported manifest audit and artifact upload.
- The passing manifest audit verifies package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged launcher icon and no INTERNET permission.
- Artifact `15821103898`, 28,413,733 bytes; archive SHA-256 `b3710afc6c29afdb1049b4124cd38039573bc2a01cf4923e7db03d01ace2ddc9`; expires 11 December 2026. Debug validation APK only; not production-signed.
- [Run #335](https://github.com/ErTapanJatakia/Eternia/actions/runs/47295606660) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47295606660/artifacts/15821103898).
- PR #8 remains open and unmerged pending the single owner physical acceptance at 24:00 IST, defect closure if required, final candidate validation and release signing.


## Full Android Gate 0 evidence — Run #336 — 4 December 2026

- **Run #336** (`47296274743`) passed all 19 substantive stages on exact tested source SHA `64fb20bafda6e34035451dee3e71b74d99344917`. Project import/startup, save recovery and legacy compatibility, progression integrity, gameplay bounds, responsive UI/modal regression, original art/animation/audio, English/Russian localization, offline/privacy runtime policy, Android debug export, APK manifest audit and artifact upload all passed.
- Manifest audit verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported launcher alias/MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission.
- Artifact `15822295660`, 28,413,733 bytes; archive SHA-256 `c895fe62207bac47fe78add117c8e8caef4157779f2a825c634d48869842be19`; expires 11 December 2026. Debug validation APK only; not production-signed.
- [Run #336](https://github.com/ErTapanJatakia/Eternia/actions/runs/47296274743) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47296274743/artifacts/15822295660).

Integration milestone 241 — record Run #335 evidence in this delivery register and verify it with full Android Gate 0 Run #336: **passed**.


Integration milestone 243 — assert unsupported locale fallback, non-empty fallback strings, missing-key fallback and English/Russian toggle transitions: passed Run #338 on exact SHA `ecdb2194657d15e2d336fdf6df6e0d1819e8781a`.


## CI supply-chain integrity hardening — 4 December 2026

- Integration milestone 245: pin all four GitHub Actions dependencies to immutable commit SHAs — implemented.
- Integration milestone 246: verify the Godot 4.7.2 editor and export-template downloads against official release SHA-256 digests before extraction — implemented.
- Security review documents the immutable action references, official release digest provenance and remaining supply-chain assurance boundaries.
- Full Android Gate 0 validation is pending on the exact workflow/security-document commit.

## CI supply-chain integrity hardening — Run #340 — 4 December 2026

Run #340 (`47300852230`) passed all 19 substantive Android Gate 0 stages on the exact PR-head SHA `d75167d2ce589b4c5f19be5019237d477168a796`.

- All four GitHub Actions dependencies resolved and executed from immutable commit-SHA references.
- The Godot 4.7.2 Linux editor archive and matching Android export-template archive both passed strict SHA-256 verification before extraction.
- Godot project import/startup, save recovery and legacy compatibility, progression integrity, gameplay bounds, responsive UI/modal tests, original art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload all passed.
- APK manifest assertions reconfirmed package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game classification, landscape orientation, exported launcher alias with MAIN/LAUNCHER intents, packaged launcher icon and absence of INTERNET permission.
- Run: [47300852230](https://github.com/ErTapanJatakia/Eternia/actions/runs/47300852230).
- Artifact `eternia-gate0-debug-apk`, ID `15824605138`, size 28,414,291 bytes; archive SHA-256 `7cc5c74f78eb00d2724b863ece6f7b61e3a0d21b9a5e2e9f64a91bf334e7f5d0`; expires 11 December 2026.
- Artifact is a CI debug validation APK, not a production-signed RuStore release.

| # | Integration milestone | Status / evidence |
|---:|---|---|
| 245 | Pin GitHub Actions dependencies to immutable commit SHAs | Passed Run #340 on exact SHA `d75167d2ce589b4c5f19be5019237d477168a796` |
| 246 | Verify official Godot editor and export-template archive SHA-256 digests before extraction | Passed Run #340 on exact SHA `d75167d2ce589b4c5f19be5019237d477168a796` |

This run validates the supply-chain workflow changes and the full existing Gate 0 suite on the tested commit. It does not establish production signing, independent provenance attestation, physical-device performance, or store acceptance. PR #8 remains open and unmerged pending the single comprehensive 24:00 IST physical acceptance, remediation of any reported defects, and final full validation of the final candidate.


## Latest full Android Gate 0 evidence — Run #343 — 4 December 2026

Run #343 (`47306079587`) passed all 19 substantive stages on exact PR-head SHA `f95643f1bbd20ccf4959a383ef97b23db275d199`. Project import/startup, save recovery and legacy compatibility, progression integrity, gameplay validation/bounds, responsive UI/modal regression, art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload all passed. The manifest reconfirmed owner-confirmed package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game classification, landscape orientation, launcher alias/MAIN/LAUNCHER and packaged icon, with no INTERNET permission. Artifact `15826177234`, 28,414,678 bytes; archive SHA-256 `6ba0f8f08d8a3b0fd46862c79964c5160a109aa848332c5fcce8e10ef83730e4`; expires 11 December 2026. Debug validation APK only, not production-signed. [Run #343](https://github.com/ErTapanJatakia/Eternia/actions/runs/47306079587).

## Pause-aware world effects — implementation and validation

Source review identified that the main scene must remain processable while paused so its pause UI works, but its child world-effects node inherited the always-processing mode. This allowed ambient animation and transient effects to continue updating behind the pause overlay. The world-effects node now explicitly uses `PROCESS_MODE_PAUSABLE`, and the UI regression suite asserts this process-mode contract. Integration milestone 247 passed full Android Gate 0 Run #342 on exact SHA `804f1fbd96807c24c06e36408a926c9203994555`; no device acceptance is requested during this iteration.


## Integration milestone 248 — evidence and owner-confirmed package identity refresh

The delivery register, bilingual privacy-policy draft and bilingual RuStore metadata draft now record the owner's confirmation of Android package ID `com.eternia.game`. This closes E-005; it does not close publisher legal identity, store account, signing, age/content questionnaire or support-contact dependencies. The delivery register's latest candidate and full Android Gate 0 evidence were refreshed to Run #342 on exact SHA `804f1fbd96807c24c06e36408a926c9203994555`. Documentation-only consistency update; engineering source validation remains Run #342.


## Integration milestone 249 — pause-state audio and world simulation regression — pending validation

Extend the main UI regression suite to assert that the always-processing main input controller remains processable while the SceneTree is paused, while the world-effects node, regional audio manager and its inherited music/effects players cannot process. This protects pause-overlay responsiveness without allowing gameplay ambience, effects or audio to continue behind the pause state. The existing runtime process-mode configuration is unchanged; this milestone adds explicit regression coverage and will be validated by the next full Android Gate 0 run.


## Run #344 — pause-isolation regression and full Android Gate 0 passed — 4 December 2026

- Run #344 (`47306463081`) passed all 19 substantive Android Gate 0 stages on exact candidate SHA `58cb3906f90cd418f108fd2e442087ed2cfbf5e9`.
- Regression assertions verify the main scene remains processable for pause UI while world effects, audio manager and both audio players remain pause-aware. Save recovery, progression integrity, gameplay/bounds, responsive UI, creative/audio, English/Russian localization, offline/privacy, Android debug export and APK manifest audit also passed.
- Artifact `15825983445`, 28,415,206 bytes; archive SHA-256 `9a46856e45625952b1723dbe14c7a8c86c7c359233c16795f8aa05f07cf268ea`; expires 11 December 2026. Debug validation APK only; not production-signed.
- [Run #344](https://github.com/ErTapanJatakia/Eternia/actions/runs/47306463081) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47306463081/artifacts/15825983445).
- Integration milestone 249 is complete. The PR remains open and unmerged pending the owner's single comprehensive 24:00 IST physical acceptance, defect closure if needed, and final full Android validation on the final candidate.


## Integration milestone 250 — regional audio lifecycle regression — passed

Run #346 (`47312469470`) passed all 19 substantive Android Gate 0 stages on exact tested SHA `e111f25d0d0c89ea4a7691faf86435bbbfbf7231`. The regression exercises region selection/clamping, mute/region-change/unmute lifecycle, procedural collection-effect playback, and mute stopping both audio players. The APK manifest audit reconfirmed package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game classification, landscape orientation, launcher alias/MAIN/LAUNCHER and icon resource, with no INTERNET permission.

- Artifact `15829203369`, size 28,416,009 bytes; archive SHA-256 `be750935d094ac3dcc7851d174127a14607c9d4ce94757513319b4b6e589f3e3`; expires 11 December 2026.
- Debug validation APK only; not production-signed.
- [Run #346](https://github.com/ErTapanJatakia/Eternia/actions/runs/47312469470) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47312469470/artifacts/15829203369).

## Integration milestone 251 — procedural audio format, looping and regional distinction coverage — passed

Run #347 (`47499100946`) passed all 19 substantive Android Gate 0 stages on exact SHA `db7b50cdae7d64e472acab3dddb7abdba3f14c00`. Assertions confirm regional music uses 22.05 kHz mono PCM, loops across the complete PCM frame range, and generates distinct regional waveforms. All seven sound-effect profiles generate non-empty 22.05 kHz mono PCM with distinct waveforms; muted sound events cannot replace or restart the active effect stream. Runtime audio implementation unchanged.

- Artifact `15923916517`, size 28,417,350 bytes; archive SHA-256 `4282758014c0f5a22f7771dcded27e2011eb782e17ce9c44752056e3e4f14a17`; expires 12 December 2026.
- Debug validation APK only; not production-signed.
- [Run #347](https://github.com/ErTapanJatakia/Eternia/actions/runs/47499100946) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47499100946/artifacts/15923916517).

## Integration milestone 252 — refresh validated candidate evidence and physical acceptance record — pending

Update the delivery register and 52-point physical acceptance checklist to Run #347's exact source SHA, workflow ID, artifact ID, archive size and digest. Preserve PR #8 as open/unmerged until the owner completes the scheduled comprehensive device acceptance and any resulting defects are closed.


## Integration milestone 253 — schema-v4 quest/enemy snapshot integrity — pending

A targeted save-integrity review identified a cross-field consistency gap: a schema-v4 save could declare a cleared quest stage while restoring live enemies, or preserve an active hunt with no living enemies. A truncated enemy array could also cause the loader to respawn omitted enemies while retaining the saved quest stage. The validator now requires a complete three-enemy roster whenever a schema-v4 quest stage is persisted and enforces the quest-stage/enemy-liveness invariant. Regression cases cover valid fresh/active/cleared states and reject live enemies behind a cleared gate, empty active encounters, truncated rosters and missing rosters. Await exact-SHA Android Gate 0 validation before marking this milestone passed. Earlier schema versions and schema-only legacy-compatible snapshots remain on their existing compatibility path.


## Runtime serializer / save-validator contract — milestone 257

The save-progression suite now instantiates the gameplay runtime for each of the five regions and sends its actual `to_dict()` snapshots through the save manager validator. It checks fresh regional objectives, active hunts, and completed encounters after marking all three runtime enemies defeated. This cross-module regression guards against drift between runtime enemy defaults/positions and the schema-v4 persistence contract. Full Android Gate 0 validation is pending on the exact commit containing this test.

| # | Integration milestone | Status |
|---:|---|---|
| 256 | Require complete health/alive/position fields for every schema-v4 quest enemy | Passed Run #352 on exact SHA `6e3ad8dbeb9accf0665917f8ad34927bbf5687ca` |
| 257 | Validate runtime-generated fresh/active/cleared snapshots in all five regions against save validator | Implemented; exact-SHA Gate 0 pending |


## Pre-dialogue encounter completion compatibility — milestone 258

Review of the public combat and interaction flow found a legitimate order-of-play case: players can defeat all regional enemies before speaking to the guide. In that state the quest remains at stage 0 ("speak to guide"), and interacting with the guide then advances directly to the completed gate. The schema-v4 validator previously rejected this valid stage-0/all-defeated snapshot, preventing a clean autosave. The invariant is now scoped correctly: stage 1 (active hunt) must have at least one living enemy; stage 2 (cleared gate) must have none; stage 0 may have either living or defeated enemies. A regression case covers the pre-dialogue completion snapshot.

| # | Integration milestone | Status |
|---:|---|---|
| 256 | Require complete health/alive/position fields for every schema-v4 quest enemy | Passed Run #352 on exact SHA `6e3ad8dbeb9accf0665917f8ad34927bbf5687ca` |
| 257 | Validate runtime-generated fresh/active/cleared snapshots in all five regions against save validator | Implemented; exact-SHA Gate 0 pending |
| 258 | Preserve valid stage-0 save after enemies are defeated before guide interaction | Implemented; exact-SHA Gate 0 pending |


## Latest full Android Gate 0 evidence — Run #355 — 6 December 2026

- Run #355 (`47527149077`) completed successfully on exact current PR HEAD `8eee424c84748f108c6cdd3be4cb4f4e806757ff`.
- All 19 substantive stages passed: checkout/toolchain, Godot import/startup, save backup recovery and legacy compatibility, progression tuple integrity, gameplay validation/bounds, responsive controls/modal overlays, original art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload.
- This validates integration milestone 257 (runtime-generated fresh/active/cleared snapshots across all five regions against the save validator) and milestone 258 (stage-0 all-enemies-defeated pre-dialogue save compatibility) on the exact same SHA.
- Artifact `15935412837`, 28,419,637 bytes; archive SHA-256 `64747ae386d90ecaa51102a207d531fda3398d8db53bca1dd9261448babade29`; expires 12 December 2026. Debug validation APK only; not production-signed.
- [Run #355](https://github.com/ErTapanJatakia/Eternia/actions/runs/47527149077) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47527149077/artifacts/15935412837).
- PR #8 remains open and unmerged. The owner’s one comprehensive 52-point phone/tablet acceptance is scheduled for 24:00 IST on 6 December 2026; no interim physical acceptance is requested.

## Integration milestone validation — 257 and 258 — passed

| # | Integration milestone | Status |
|---:|---|---|
| 256 | Require complete health/alive/position fields for every schema-v4 quest enemy | Passed Run #352 on exact SHA `6e3ad8dbeb9accf0665917f8ad34927bbf5687ca` |
| 257 | Validate runtime-generated fresh/active/cleared snapshots in all five regions against save validator | Passed Run #355 on exact SHA `8eee424c84748f108c6cdd3be4cb4f4e806757ff` |
| 258 | Preserve valid stage-0 save after enemies are defeated before guide interaction | Passed Run #355 on exact SHA `8eee424c84748f108c6cdd3be4cb4f4e806757ff` |


## Integration milestone 259 — pre-dialogue defeated-enemy runtime restore regression — implemented

The stage-0/all-enemies-defeated case previously had validator acceptance coverage. Extend this to exercise the actual gameplay runtime restore path in every region: load a schema-v4 pre-dialogue snapshot with all three enemies defeated, serialize it again, and assert the quest stage remains 0, all enemies remain defeated, and the resulting snapshot is still accepted by the save validator. This guards against a regression in `gameplay_systems.gd::load_state()` independently of the validator's direct dictionary checks. Await exact-SHA full Android Gate 0 validation.


## Integration milestone 259 — validated on Run #357 — 6 December 2026

The actual gameplay runtime restore regression passed on exact PR #8 HEAD `1db3c5abc7e0e9aabbe8c34de9015792f2534166`. For each of the five regions, the test loads a schema-v4 stage-0 snapshot with all three enemies defeated, serializes the restored runtime state, and verifies the stage remains 0, all three enemies remain defeated, and the resulting snapshot is accepted by the save validator.

- Run #357 (`47589072751`) passed all 19 substantive Android Gate 0 stages.
- Artifact `15961992079`, 28,420,070 bytes; archive SHA-256 `2b5f7bc2e060e6fbe22a338aee42dccdeb661bb853eb6ba505c9d9edae506b69`; expires 13 December 2026.
- Debug validation APK only; not production-signed.
- [Run #357](https://github.com/ErTapanJatakia/Eternia/actions/runs/47589072751) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47589072751/artifacts/15961992079).

| # | Integration milestone | Status |
|---:|---|---|
| 257 | Validate runtime-generated fresh/active/cleared snapshots in all five regions against save validator | Passed Run #355 on exact SHA `8eee424c84748f108c6cdd3be4cb4f4e806757ff` |
| 258 | Preserve valid stage-0 save after enemies are defeated before guide interaction | Passed Run #355 on exact SHA `8eee424c84748f108c6cdd3be4cb4f4e806757ff` |
| 259 | Restore pre-dialogue defeated-enemy state through actual gameplay runtime in all five regions | Passed Run #357 on exact SHA `1db3c5abc7e0e9aabbe8c34de9015792f2534166` |

## Latest full Android Gate 0 evidence — Run #357 — 6 December 2026

Run #357 (`47589072751`) passed all 19 substantive stages on exact PR #8 HEAD `1db3c5abc7e0e9aabbe8c34de9015792f2534166`. This is the latest validated code candidate. Artifact `15961992079`, 28,420,070 bytes; archive SHA-256 `2b5f7bc2e060e6fbe22a338aee42dccdeb661bb853eb6ba505c9d9edae506b69`; expires 13 December 2026. Debug validation APK only; not production-signed. The owner’s comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 6 December 2026. PR #8 remains open and unmerged pending that acceptance and closure of any reported defects.


## Integration milestone 262 — schema-v4 quest-roster recovery invariants — passed

Commit 777281f91da29d488ecd961b339f4ed382095a7a adds direct save-manager regression coverage for valid stage-0/all-defeated, stage-1/at-least-one-living, and stage-2/all-defeated snapshots. Recovery fixtures also reject an active quest with no living enemies, a cleared quest with a living enemy, a truncated enemy roster, and a roster entry missing required persisted fields. This extends semantic validator coverage through the backup-recovery fixture path without changing the save schema or runtime save format.

- Run #362 (47591698424) passed all 19 substantive Android Gate 0 stages on the exact commit above.
- Artifact 15963385727, 28,422,313 bytes; archive SHA-256 3e9ec90beb9c4878ecfe7193da11a6c618fbac239bc50bb02b1d92ad138f95c8; expires 13 December 2026.
- [Run #362](https://github.com/ErTapanJatakia/Eternia/actions/runs/47591698424) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47591698424/artifacts/15963385727).
- Debug validation APK only; not production-signed.

| # | Integration milestone | Status |
|---:|---|---|
| 259 | Restore pre-dialogue defeated-enemy state through actual gameplay runtime in all five regions | Passed Run #357 on exact SHA 1db3c5abc7e0e9aabbe8c34de9015792f2534166 |
| 260 | Guide interaction and quest completion after restored encounter in all five regions | Passed Run #359 on exact SHA 4e74b9e56f60243dbbbb1da60e39d4c10bdd8f06 |
| 261 | Actual disk save/load, runtime restore and guide completion across all five regions | Passed Run #361 on exact SHA 1adf32fb06c6af79303ce54b1552a0178f089785 |
| 262 | Schema-v4 quest-roster recovery invariants and malformed recovery fixtures | Passed Run #362 on exact SHA 777281f91da29d488ecd961b339f4ed382095a7a |

## Latest full Android Gate 0 evidence — Run #362 — 6 December 2026

Run #362 (47591698424) passed all 19 substantive Android Gate 0 stages on exact PR #8 HEAD 777281f91da29d488ecd961b339f4ed382095a7a. This is the latest validated code candidate. Artifact 15963385727, 28,422,313 bytes; archive SHA-256 3e9ec90beb9c4878ecfe7193da11a6c618fbac239bc50bb02b1d92ad138f95c8; expires 13 December 2026. Debug validation APK only; not production-signed. The owner’s comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 6 December 2026. PR #8 remains open and unmerged pending that acceptance, closure of any reported defects, and final full Android Gate 0 validation on the final candidate.


## Engineering continuation — Run #368 — 6 December 2026

The latest candidate is commit `c64ae846907ac4bb0e475dfbfe80edd00f688367` on `v1/regional-world-environments`, PR #8 (open and unmerged).

Run #367 had failed during startup because `GameplaySystems.load_state()` called an undefined `_is_integer_in_range()` helper. The helper was added as a static finite/integral/range validator, and direct runtime restore regressions were added for a valid integer quest stage and a fractional quest stage retaining bounded legacy normalization.

Run #368 (`47624722788`) passed all 19 substantive Android Gate 0 stages on the exact candidate SHA, including import/startup, save recovery, progression integrity, gameplay validation, responsive controls, art/audio, localization, offline/privacy, APK export and manifest audit.

- Job ID: `146003491347`
- Artifact: `eternia-gate0-debug-apk`, ID `15976888823`
- Artifact size: 28,425,661 bytes
- Artifact archive SHA-256: `8a0a2592beee81dfb122385e7dc307628cd26aeee75eb9b5365c83c87e1ab666`
- Expires: 13 December 2026
- [Run #368](https://github.com/ErTapanJatakia/Eternia/actions/runs/47624722788) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47624722788/artifacts/15976888823)
- Debug validation APK only; not production-signed.

| # | Integration milestone | Status |
|---:|---|---|
| 263 | Normalize canonical XP progression on direct runtime restore | Passed Run #364 |
| 264 | Validate direct runtime quest/enemy snapshot consistency | Passed Run #368 |
| 265 | Preserve bounded legacy normalization for malformed quest-stage inputs | Passed Run #368 |

The PR remains open and unmerged. The owner's single comprehensive 52-point physical phone/tablet acceptance remains scheduled for 24:00 IST on 6 December 2026. Do not treat this debug build as a production release.


## Engineering continuation — Run #371 — 6 December 2026

Run #371 (`47625566649`) passed all 19 substantive Android Gate 0 stages on exact source SHA `90dc767d7c89b1a9607abe3c3e5ec17088ab926d`. This validates the latest malformed enemy restore-data regressions on the current PR #8 head.

- Job ID: `146006164054`
- Artifact: `eternia-gate0-debug-apk`, ID `15977119207`
- Artifact size: 28,427,068 bytes
- Artifact archive SHA-256: `c8faed58fcc63003ec08d785a4aaca16c4280d61a1f068fbbae208d4c808049d`
- Expires: 13 December 2026
- [Run #371](https://github.com/ErTapanJatakia/Eternia/actions/runs/47625566649) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47625566649/artifacts/15977119207)
- Debug validation APK only; not production-signed.

| # | Integration milestone | Status |
|---:|---|---|
| 266 | Reject malformed enemy health/alive tuples and out-of-bounds coordinates during direct runtime restore | Passed Run #370 on exact SHA `9ba67a3b55f9def2fcae1a882fd61c1db4e2e88f` |
| 267 | Reject non-finite and out-of-range enemy restore coordinates/health | Passed Run #371 on exact SHA `90dc767d7c89b1a9607abe3c3e5ec17088ab926d` |

The owner's one comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 6 December 2026. PR #8 remains open and unmerged pending that acceptance, remediation of any reported defects, and a fresh full Android Gate 0 validation on the final candidate.

## Current candidate update — 6 December 2026 (supersedes earlier candidate snapshots)

- Current PR #8 head: `dcc23691bf98e679a9061f684b0c0084bcee36a0`.
- **Run #373** (`47626499648`) completed successfully on that exact SHA. All 19 substantive Android Gate 0 stages passed, including project import/startup, save recovery and progression integrity, gameplay bounds, responsive controls and modal overlays, original art/audio, English/Russian localization, offline/privacy policy, Android APK export and packaged manifest audit.
- The modal-overlay persistence regression (milestone 268) is validated: Inventory and Quest Journal entry save the current gameplay state before pausing the gameplay tree; automated assertions verify the latest player positions survive the save.
- Artifact: `eternia-gate0-debug-apk`, ID `15978021205`, size 28,427,345 bytes; archive SHA-256 `dc146744eabfa0b92cec36461dd1dd9d2c19caf355592a7eafb1ef7fa59e7be3`; created 6 December 2026, expires 13 December 2026. This is a debug validation APK, not a production-signed release.
- [Run #373](https://github.com/ErTapanJatakia/Eternia/actions/runs/47626499648) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47626499648/artifacts/15978021205).
- The 24:00 IST comprehensive physical acceptance on 6 December 2026 remains the sole outstanding device acceptance checkpoint. No interim device acceptance is requested. PR #8 remains open and unmerged until that session, defect closure and final candidate validation.


## Latest validated source candidate — Run #375 — 6 December 2026

- Exact source SHA: `5aba9fdc2051152dbba1883bb7e3bb7612082d26`.
- Run #375: `47627233938`; result **success**. All 19 substantive Android Gate 0 stages passed, including save recovery, progression integrity, gameplay bounds, responsive controls/modal overlays, art/audio, English/Russian localization, offline/privacy policy, Android debug export and packaged manifest audit.
- **Milestone 268 validated:** Inventory and Quest Journal save the latest gameplay state before pausing the gameplay tree. Automated assertions verify player positions persist across modal entry.
- **Milestone 269 validated:** if the pre-open save fails, Inventory/Journal remain closed, gameplay is not paused, and the localized save-failure warning remains visible. The regression also verifies a subsequent valid save/recovery path.
- Job ID: `146011391326`.
- Artifact: `eternia-gate0-debug-apk`, ID `15978038423`, size 28,427,660 bytes; archive SHA-256 `db2fa24feee88ba286d9660fad80b1735b6cc823bc3fa52a3cd839b6c27e4af2`; expires 13 December 2026.
- [Run #375](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627233938) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627233938/artifacts/15978038423).
- Debug validation APK only; not production-signed. PR #8 remains open and unmerged pending the 24:00 IST comprehensive physical acceptance, defect closure and final candidate validation.


## Latest full Android Gate 0 evidence — Run #377 — 6 December 2026

- Run #377 (`47627665339`) passed all 19 substantive Android Gate 0 stages on exact PR #8 HEAD `0ff7f7d6815de6464e9f38b4bf6a34a301bf1b1f`.
- Job ID: `146012806869`; all substantive steps, including Godot import/startup, save recovery, progression, gameplay bounds, responsive controls/modal overlays, art/audio, English/Russian localization, offline/privacy, Android export and manifest audit, passed.
- **Milestone 270 validated:** when Android pauses the app while Inventory or Quest Journal is already open, a failed lifecycle save is surfaced in the visible overlay title and HUD notice; a later successful save clears the warning and restores the normal overlay content. Regression exercises the pause notification with invalid player coordinates and subsequent recovery.
- Artifact `eternia-gate0-debug-apk`, ID `15978650974`, size 28,428,517 bytes; archive SHA-256 `af4e0c3538c920bad38f1c60caa5b721b31ecf2cb1fe51be1f157ee497fb4b2a`; expires 13 December 2026.
- [Run #377](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627665339) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627665339/artifacts/15978650974).
- Debug validation APK only; not production-signed. PR #8 remains open and unmerged pending the single 24:00 IST physical acceptance, defect closure and final candidate validation.
