# Gate 0 — Android Technical Proof of Concept

## Objective
Prove the end-to-end path from source to an installable, offline Android APK, then use the first playable slice for one consolidated device acceptance pass.

## Included
- Godot 4.7.2 stable, GDScript, 2D Compatibility renderer.
- Landscape Android application; responsive landscape viewport.
- Title screen, new/continue journey, and session language switching.
- Placeholder player with an analog virtual joystick, supporting 360-degree movement and configurable bottom-left/bottom-right placement.
- Five collectible Continuum Shards and a simple exploration objective.
- Versioned local save/load for player position and collected shard IDs.
- Runtime locale selection for English (India) and Russian (Russia), with the selected language persisted locally.
- Locally persisted virtual-joystick placement preference (bottom-left or bottom-right).
- No account, server, multiplayer, analytics, ads, or network requirement.

## Excluded
Combat, enemies, quests beyond the introductory objective, inventory, equipment, progression, procedural generation, final art/audio, and store release packaging.

## Acceptance
The headless CI build and startup smoke test must pass. The owner then performs the consolidated physical-device checklist in [BUILD-AND-TEST.md](BUILD-AND-TEST.md). Gate 0 is not physically accepted by CI alone.

## Exit decision
Gate 0 is complete only after the current APK has been installed and the consolidated acceptance checks have been performed on the physical device.
