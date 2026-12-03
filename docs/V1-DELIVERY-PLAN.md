# ETERNIA v1 — Delivery Register

**Baseline:** `main` at `65117454bf04217164c7f1175b4945521c6e8557` (Gate 0 merged)  
**Delivery branch:** `v1/full-delivery`  
**Policy:** free-only / INR 0; no local builds; GitHub is the source of truth; offline, single-player Android game; English (India) and Russian; no network permission, accounts, analytics, advertising, or paid services.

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
| E-002 | Godot Android export pipeline | In progress | Run #17 passed; Run #18 post-merge retry and new integrated gameplay build are being validated |
| E-003 | Landscape orientation | Done (Gate 0) | Physical acceptance confirmed |
| E-004 | Touch movement controls | Done (Gate 0) | Analog 360° joystick, normalized diagonal, placement/persistence physically confirmed |
| E-005 | Android package identity verification | Owner input | Confirm final application identity/package and store identity before release freeze |
| E-006 | Device compatibility and tablet layouts | Pending + owner input | Implement responsive layouts; owner performs device/tablet acceptance on actual hardware |
| E-007 | English (India) localization | Done (Gate 0 baseline) | Existing runtime strings physically tested; full v1 string coverage remains part of feature implementation |
| E-008 | Russian localization | Done (Gate 0 baseline) | Existing runtime strings physically tested; full v1 string coverage remains part of feature implementation |
| E-009 | Offline-only verification | Done (Gate 0 baseline) | Airplane-mode physical check passed; re-run against final build |
| E-010 | Save/load and local persistence | Done (Gate 0 baseline) | Basic save/continue/force-stop recovery passed; full systems require save schema expansion and regression |
| E-011 | Core game loop and player controller | In progress | Five-region progression and encounter loop integrated; full gameplay polish remains |
| E-012 | World map and exploration | In progress | Five-region route and eastern-gate transitions integrated; distinct layouts/biomes remain |
| E-013 | Original world regions and environments | In progress | Five named regions and guide/enemy data integrated; original biome art and unique layouts remain |
| E-014 | NPCs and interaction system | In progress | Per-region guide markers and proximity interaction integrated; richer NPC schedules/behaviours remain |
| E-015 | Dialogue and narrative system | In progress | Localized guide dialogue and regional narrative prompts integrated; branching dialogue/journal remain |
| E-016 | Combat mechanics | In progress | Touch attack action, range checks, enemy health and defeat feedback integrated; animation/cooldowns/balance remain |
| E-017 | Enemy behaviours and encounters | In progress | Three-enemy regional encounter and reward loop integrated; distinct AI/archetypes remain |
| E-018 | Character progression and abilities | In progress | XP, levels, thresholds and level-up ration rewards integrated; ability unlocks remain |
| E-019 | Inventory and equipment | In progress | Local resource inventory and rewards integrated; inventory screen, equipment and item use remain |
| E-020 | Quests and objectives | In progress | Regional guide/hunt/gate quest loop and localized objectives integrated; quest journal and richer chains remain |
| E-021 | Items, resources and economy | In progress | Continuum Dust, Shard Fragments and Field Rations with enemy/level rewards; crafting/trading/economy remain |
| E-022 | Audio, music and sound effects | Pending | Original/procedural audio, settings and mute controls |
| E-023 | Original art, animation and visual identity | Pending | Coherent original visual language, sprite/animation pipeline, iconography |
| E-024 | Menus, settings and accessibility | In progress | Existing menus/settings; expand navigation, scaling, contrast, text, input and accessibility checks |
| E-025 | Performance and memory optimization | Pending | Profile representative low/mid-tier Android devices; optimize evidence-backed bottlenecks |
| E-026 | Crash handling and save integrity | In progress | Save schema v2, temporary-file replacement, backup recovery and v1 migration integrated; regression pending |
| E-027 | Security and privacy review | In progress | Offline/no-network baseline; complete permissions, dependency, storage and privacy review |
| E-028 | Full regression and device testing | Owner input | Automated regression plus owner-run physical acceptance on target devices |
| E-029 | Release signing and version management | Owner input | Production keystore/password custody and final version approval |
| E-030 | App icon, screenshots and store assets | Pending + owner input | Create original assets/screenshots; owner confirms final branding and store requirements |
| E-031 | Privacy policy and store documentation | Owner input | Draft technical disclosures; owner supplies publisher/legal contact and approves legal statements |
| E-032 | RuStore submission and compliance | Owner input | Owner account, declarations, metadata, age rating, content rights and submission |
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
E-002, E-005, E-006, E-028, E-029, E-030, E-031, E-032, E-033, E-034. Retain the working debug pipeline, add release-safe validation, complete compatibility and regression evidence, and hand off owner-controlled steps explicitly.

Tracks can overlap where dependencies permit. No production publication is considered complete until the owner-controlled gates are satisfied.

## Owner-input queue (do not guess)

The following are intentionally held rather than fabricated:
- Final package/store identity and any naming/trademark decision.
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
| Godot 4.7.2 Android debug export | Regression under investigation; Run #17 passed, Run #18 failed during CSV reimport; failed job retry requested |
| Gate 0 gameplay slice | Integrated |
| English/Russian Gate 0 localization | Physically passed |
| Gate 0 local persistence | Physically passed; RPG save schema v2 integrated, new schema needs physical regression |
| Gate 0 offline behaviour | Physically passed |
| Gate 0 physical acceptance | Passed by owner |
| PR #1 integration | Squash-merged to main |
| v1 delivery branch | Created |
| Full v1 systems implementation | In progress; first RPG vertical slice integrated |
| Automated v1 regression | Pending |
| Final physical acceptance | Owner input |
| Production signing/store publication | Owner input |
| GitVerse mirror | Owner input |

## Release decision rule

The v1 release state remains **Not ready** until all implementation tasks are evidenced, automated checks pass, final physical regression is accepted, and owner-controlled store/signing/legal gates are complete.