# Architecture — First Playable Slice

## Runtime
- Engine: Godot 4.7.2 stable; GDScript; 2D Compatibility renderer.
- Platform: Android; landscape; arm64-v8a.
- Runtime network permission is disabled. No backend, analytics, ads, multiplayer, cloud account, or paid API.
- Input supports on-screen directional controls and keyboard actions for development.

## Gameplay slice
- The opening scene presents a title screen with New Journey, Continue Journey, and language switching.
- The first exploration space is a bounded landscape area with five collectible Continuum Shards.
- Player movement is normalized diagonally and clamped to the visible play area.
- The HUD tracks shard recovery and displays completion feedback.
- Pause/resume and Save and Return to Title are available.

## Local persistence
- Save path: `user://eternia_save.json`.
- Outer save-manager envelope schema is version 2; gameplay progression schema is version 4.
- Stored data includes player position, collected shard identifiers, timestamp, RPG progression, health, inventory and encounter state.
- Primary and backup files share structural validation for schema version, finite numeric player coordinates, string shard identifiers and dictionary gameplay state. Invalid primary data falls back only to a valid backup; malformed or unsupported payloads fail closed.
- No personal data is collected; save data remains on-device.

## Localization
- Runtime locale resources are loaded from `res://localization/en-IN.csv` and `ru-RU.csv`.
- Device Russian locale selects ru-RU; all other device locales default to en-IN.
- The title screen language control switches between the two supported locales for the current session.

## Future architecture constraints
All progress must remain local and versioned. No online services, tracking, advertising, or paid infrastructure may be introduced without a separate scope and cost review.


## Integrated RPG slice (v1/full-delivery)

- `scripts/gameplay_systems.gd` owns deterministic local progression state, the five-region catalog, NPC guide locations, enemy encounter state, XP/levels, resource inventory, quest stages and region unlocks.
- The current vertical slice uses a region-guide interaction, a three-enemy encounter and an eastern gate. Completing a regional hunt unlocks the next region.
- Five named regions are defined: Verdant Reach, Frostveil, Ashen Dominion, Drowned Expanse and Celestial Divide.
- Combat and progression are offline and deterministic. Defeated enemies grant XP, Continuum Dust and Shard Fragments; level-ups grant a Field Ration.
- The outer save envelope v2 stores player position, shard IDs, timestamp and a gameplay-state dictionary; gameplay schema v4 stores region, quest stage, level/XP, health, inventory, equipment and enemy state.
- Save writes use a temporary file and verified backup staging before replacing the primary. Schema v1 outer-envelope saves remain readable and initialize the new RPG state at its safe default. Gameplay-state fields are type-checked and bounded before application; malformed inventory/enemy values use safe defaults or clamped limits. The reader also validates gameplay schema before accepting a primary envelope, so a structurally valid envelope with an unsupported gameplay schema falls back to a valid backup. If final primary replacement fails, the staged temporary file is removed while the existing save remains preserved.
- English (India) and Russian resources now include region names, quest objectives, interaction/combat feedback and guide dialogue.

This remains a first integrated RPG slice: region content uses placeholder geometry and shared enemy archetypes. It is not yet a content-complete RPG. Original region art and character animation, distinct enemy archetypes, dialogue branching and richer quest chains, ability unlocks, balanced progression, audio and broad device performance work remain in the v1 register. The current Inventory and Quest Journal overlays and tiered equipment interface are already integrated and physically accepted in PR #5.


## Survival and combat systems (PR #3)

- Enemies pursue the player when within a bounded aggro radius and apply region-scaled contact damage on a local cooldown.
- Player health is capped at 100. Defeat restores the player at the safe point with 40 health and respawns the current regional encounter.
- Player attacks use a short local cadence to prevent button-spam exploits; attack range is explicit.
- Field Rations restore up to 40 health and are consumed from the local inventory. Level-ups continue to grant a ration.
- Gameplay save schema v3 persists player health and enemy positions/health/alive state. Loader accepts v2 data and initializes missing health/position fields safely; schema v1 remains supported by the outer save manager's compatibility path.
- English (India) and Russian resources include health, ration, cooldown and recovery feedback.

## Equipment crafting and progression (PR #4 merged)

- Equipment is represented by two locally persisted upgrade tiers: weapon and armour, each capped at tier 3.
- Weapon tiers increase strike damage; armour tiers reduce incoming enemy contact damage while preserving a minimum damage value.
- Upgrades consume Continuum Dust and Shard Fragments, with escalating costs. Insufficient materials and maximum-tier states return localized feedback.
- Gameplay save schema v4 stores both equipment tiers and remains backward compatible with v2/v3 gameplay data.
- A quest-journal data projection exposes current region, objective key, remaining enemies, total defeats and regional progress for the next UI iteration.


## Inventory and quest journal interface (PR #5 merged)

- The game HUD exposes dedicated Inventory and Quest Journal overlays without replacing the existing touch controls or upgrade actions.
- Inventory view presents Continuum Dust, Shard Fragments, Field Rations, weapon/armour tiers, next upgrade costs and the gameplay effects of each upgrade. Existing upgrade controls remain available on the HUD.
- Quest Journal view projects the current region, current objective, remaining enemies, total defeats, region count/progress and Continuum Shard recovery progress from the local gameplay state.
- Both overlays are localized for en-IN and ru-RU, remain local/offline, and do not introduce new save fields or destructive data migrations.
- Responsive overlay sizing is calculated from the current viewport; device acceptance remains required for this new UI.


## Regional world environments (consolidated PR #8 candidate)

- The five existing regions now have distinct procedural environment treatments drawn at runtime: woodland trail and canopy clusters, frozen river and ice spires, volcanic fissures and basalt vents, flooded causeways and sunken columns, and floating sky-isles with constellation paths.
- Each region uses a distinct encounter placement pattern. NPCs, enemies, portals and existing collectible markers remain part of the same local gameplay scene.
- Environment geometry is decorative and non-blocking in this slice; movement bounds and touch controls are unchanged. No external art, network requests, new dependencies or paid services are introduced.
- Gameplay save schema remains v4. Existing saved enemy coordinates remain authoritative when loading schema v3/v4 saves; new default encounter placements apply to fresh journeys and safe defaults.
- This is a procedural visual differentiation milestone, not final original art/animation or collision-aware level design. Physical review is required for contrast, touch-area clearance and readable gameplay on phone/tablet.

## Regional guide narrative (consolidated PR #8 candidate)

- Each of the five regional guides now has a localized display name and a distinct three-stage dialogue sequence: first meeting, active hunt reminder and post-hunt acknowledgement.
- Dialogue keys are selected from the current region identity, keeping the shared quest state machine while giving each region its own narrative voice.
- The guide name is rendered above the guide marker using the active en-IN or ru-RU locale.
- This is a linear narrative layer; it does not add branching choices, new quest state, inventory changes or save-schema migrations. The regional environments and narrative are being validated together in consolidated PR #8.
- The feature remains offline and uses the existing region catalog and localization files.


## Save payload and gameplay-state validation hardening (PR #8 candidate)

- Primary and backup save files now pass through the same structural validation before gameplay state is applied.
- The envelope schema version, player-position numeric coordinates, collected-shard array element types and gameplay-state dictionary are validated.
- Invalid primary payloads fall back to a structurally valid backup; invalid backups are rejected safely.
- Backup rotation stages a fresh backup before replacing the previous backup and refuses to replace the primary save if backup staging or rotation fails.
- Legacy envelope schema v1 still initializes gameplay state to an empty dictionary. The outer save envelope remains schema v2 and gameplay state remains schema v4.
- Gameplay-state loading validates numeric schema/version fields, clamps progression and resource values, checks enemy health/alive fields and bounds persisted enemy coordinates. Invalid field types fall back to deterministic regional defaults.
- Headless regression harnesses cover backup recovery/rotation, legacy envelope compatibility, malformed primary/backup payloads, unsupported future schemas, gameplay-state bounds and valid-state preservation.
- Validation is local and does not rewrite, migrate or delete existing save data.

## Pause and application lifecycle isolation (PR #8 candidate)

The main scene root processes while the SceneTree is paused so keyboard/controller cancellation and pause/overlay navigation remain responsive. The player node is explicitly assigned `Node.PROCESS_MODE_PAUSABLE`; this prevents its movement simulation from running while the tree is paused. The joystick and application pause/resume lifecycle handlers clear stale movement direction and recenter the control. Run #164 passed the automated pause-mode, UI and boundary regression coverage. Device lifecycle acceptance remains pending.


## Save recovery and write-failure guarantees (PR #8 candidate)

- Run #168 validated that an outer-envelope v2 primary save with unsupported gameplay schema version 99 is rejected before acceptance; a valid backup is recovered.
- Run #172 injected failure at the final primary-file replacement step and verified that the staged `.tmp` file is removed, the blocked destination is untouched, and the original primary save can be restored byte-for-byte.
- Save payload validation continues to reject malformed/non-finite values, unsupported or fractional schema versions, invalid shard identifiers, unsafe JSON values and oversized payloads before replacing existing data.
- These changes do not migrate, rewrite or delete existing user saves.

## Compact landscape and localized control layout (PR #8 candidate)

- The title-menu stack adapts its vertical spacing to the available viewport height.
- Top utility controls move away from the left joystick when that side is selected; measured localized minimum widths are used for title, utility and action controls.
- The action row is laid out according to joystick placement, retaining explicit clearance from the joystick hit area.
- Run #178 passed the isolated 915×412 SubViewport regression for title-menu visibility/non-overlap, utility-control containment and joystick separation on both sides.
- Run #180 is validating the follow-up English/Russian label-fit assertions and dynamic control sizing on both joystick sides. Comprehensive physical phone/tablet acceptance remains scheduled for 24:00 IST.


## Save failure feedback

The main scene propagates the save manager result. Failed writes during active play display a localized HUD notice; failures while paused display a localized pause-title message. Save & Return does not leave the active journey when persistence fails, allowing the player to retry or resume. Run #188 passed the pause-menu failure/retry regression; Run #190 is validating the additional active-play notice path.


## Android game classification and large-screen orientation

The Android export preset explicitly sets `package/app_category=2` (Godot's `APP_CATEGORY_GAME`). The exported manifest maps this to Android `android:appCategory=game` and `android:isGame=true`, while retaining landscape `screenOrientation`. This classification is important for Android 16/API 36 large-screen devices: Android ignores orientation/resizability restrictions for most target-36 apps on displays with smallest width at least 600dp, but games classified through `android:appCategory` are an exception. Run #196 is validating the new export-preset and manifest assertions; physical tablet orientation acceptance remains scheduled for 24:00 IST. References: [Android 16 behavior changes](https://developer.android.com/about/versions/16/behavior-changes-16) and [Android app orientation/resizability guidance](https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability).
