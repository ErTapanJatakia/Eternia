# ETERNIA — Integrated Gameplay Slice Acceptance

This is the next consolidated physical acceptance pass. Please test the entire build as one experience; do not test individual commits.

## Build identity
- Branch: `v1/full-delivery`
- Package: `com.eternia.game`
- Build type: debug APK, offline-only
- Target languages: English (India) and Russian
- This is an intermediate integrated gameplay slice, not the final v1 release.

## Test checklist

### A. Installation and baseline
- [ ] Install the APK over the previous Gate 0 build without clearing app data.
- [ ] Confirm landscape orientation, title screen, and all controls fit the screen.
- [ ] Confirm the game launches in airplane mode.
- [ ] Confirm no login, network connection, ads, or analytics prompts appear.

### B. Existing Gate 0 regression
- [ ] New Journey starts a clean save.
- [ ] Continue Journey restores the saved position and shard count.
- [ ] Collect all five Continuum Shards; HUD and completion message update.
- [ ] Pause, resume, save and return to title.
- [ ] Change language while in a journey; progress is preserved.
- [ ] Change joystick side; setting survives relaunch.
- [ ] Force-stop during a journey, relaunch, and Continue.
- [ ] Confirm no crash, freeze, or major clipping.

### C. New RPG systems
- [ ] Locate the region guide in Verdant Reach (green/skin-tone character marker near the western side).
- [ ] Move close and tap Interact; introductory dialogue appears.
- [ ] Tap Attack near a red riftling; its health/defeat feedback changes.
- [ ] Defeat all three riftlings; encounter completion message appears.
- [ ] Confirm level/XP and material counts update after defeats.
- [ ] Move to the eastern glowing gate and tap Interact.
- [ ] Confirm entry into Frostveil and that the region guide/enemies are replaced.
- [ ] Repeat the guide/three-enemy/gate loop through Ashen Dominion, Drowned Expanse and Celestial Divide.
- [ ] Confirm the final chronicle completion message after completing the fifth region.
- [ ] Save and Continue in a later region; confirm region, level, XP, inventory, quest stage and remaining enemies persist.

### D. Localization and layout
- [ ] Switch to Russian on title screen.
- [ ] Verify new interaction, combat, quest, region and completion messages are Russian.
- [ ] Repeat the guide/attack/gate loop in Russian.
- [ ] Switch back to English during a journey without losing state.
- [ ] Check controls and text on the target phone; note any overlap or clipped text.
- [ ] If available, repeat on a tablet and note the model/resolution.

### E. Save recovery
- [ ] Complete at least one region, close the app normally, and Continue.
- [ ] Force-stop after defeating an enemy, then Continue.
- [ ] Confirm inventory and quest progress are retained.
- [ ] Report any reset, duplicate reward, missing enemy, or Continue-button issue.

## Feedback format

Please send:
1. Overall result: Pass / Pass with issues / Fail.
2. Device model and Android version.
3. APK/build identifier shown by the delivery message.
4. Failed checklist item numbers.
5. Exact reproduction steps and screenshots/video for any issue.
6. Whether the issue occurred in English, Russian, or both.

Do not clear app data before the first install/upgrade test. This helps verify save compatibility from the Gate 0 build.
