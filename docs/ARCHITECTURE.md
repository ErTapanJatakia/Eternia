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
