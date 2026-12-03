# Gate 0 — Android Technical Proof of Concept

## Objective
Prove the smallest end-to-end path from source to an installable, offline Android APK before investing in RPG content.

## Included
- Godot 4.7.2 stable, GDScript, 2D Compatibility renderer
- Landscape Android application; phone/tablet responsive viewport
- Placeholder character with touch movement controls
- Runtime locale selection for English (India) and Russian (Russia)
- No account, server, multiplayer, analytics, ads, or network requirement
- One manually triggered cloud APK build

## Excluded
Combat, enemies, quests, inventory, save systems, procedural generation, monetisation, online features, final art/audio, and store release packaging.

## Acceptance checklist
- [ ] Headless Godot project validation succeeds.
- [ ] Manual GitHub Actions run produces a non-empty debug APK.
- [ ] APK package ID is `com.eternia.game`.
- [ ] APK installs on the owner's physical Android device.
- [ ] App launches in landscape and renders the scene.
- [ ] Placeholder character moves in response to touch controls.
- [ ] English and Russian UI strings render correctly.
- [ ] Airplane-mode test confirms no network dependency.
- [ ] App closes and relaunches without startup failure.
- [ ] Build report and SHA-256 checksum are retained.
- [ ] GitVerse downstream mirror is configured and verified.

## Exit decision
Gate 0 is complete only when the APK has been installed and the acceptance checks have been performed on the physical device. A green CI run alone is not sufficient.
