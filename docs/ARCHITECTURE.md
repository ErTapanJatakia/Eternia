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
- Schema version: 1.
- Stored data: player position, collected shard identifiers, and save timestamp.
- Loading validates JSON shape and schema before applying data. Invalid or incompatible files are ignored rather than executed.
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
- Save schema v2 persists region, player position, shards, quest stage, level/XP, inventory and enemy state.
- Save writes use a temporary file and replacement, retaining a backup for recovery. Schema v1 saves remain readable and initialize the new RPG state at its safe default.
- English (India) and Russian resources now include region names, quest objectives, interaction/combat feedback and guide dialogue.

This remains a first integrated RPG slice: region content uses placeholder geometry and shared enemy archetypes. It is not yet a content-complete RPG. Original region art, character animation, distinct enemy behaviours, dialogue branching, full quest journal, equipment UI, balanced progression, audio and broad device performance work remain in the v1 register.
