# Build and Comprehensive Device Test

## Cloud build
1. Open the repository's **Actions** tab.
2. Select **ETERNIA — Gate 0 Android APK**.
3. Run the workflow on the `main` branch.
4. Wait for headless project import, scene startup smoke test, and Android debug export to finish.
5. Download the `eternia-gate0-debug-apk` artifact.
6. Verify the SHA-256 checksum shown by the workflow against the APK.

## Consolidated physical-device acceptance
Please complete this checklist once against the same APK and send one consolidated report. Record device model, Android version, and APK SHA-256.

### Installation and presentation
- [ ] APK installs without an error.
- [ ] App opens in landscape and remains landscape after relaunch.
- [ ] Title screen displays correctly without clipped text or controls.
- [ ] New Journey opens the exploration area.

### Controls and exploration
- [ ] The circular virtual joystick moves the character in all 360-degree directions.
- [ ] Diagonal movement is not faster than straight movement.
- [ ] The joystick can be switched between bottom-left and bottom-right from the title screen.
- [ ] The selected joystick side remains selected after closing and reopening the app.
- [ ] Character stays within the visible play area.
- [ ] Five glowing Continuum Shards are visible in the world.
- [ ] Walking close to a shard collects it and updates the counter.
- [ ] The completion message appears after all five shards are collected.
- [ ] Pause, Resume, and Save and Return to Title work.

### Save and resume
- [ ] Collect at least one shard and move away from the starting point.
- [ ] Use Save and Return to Title, then Continue Journey.
- [ ] Player position and collected shard count are restored.
- [ ] Force-close the app, relaunch, and Continue Journey; progress remains.
- [ ] Starting a New Journey resets the shard collection.

### Localization
- [ ] English (India) text is readable and correctly placed.
- [ ] Use the language control during gameplay to switch to Russian.
- [ ] Russian text is readable and correctly placed.
- [ ] Switch language back and forth while moving and collecting shards; position and progress remain unchanged.
- [ ] The selected language remains selected after closing and reopening the app.

### Offline and lifecycle
- [ ] Enable airplane mode and launch the app.
- [ ] New Journey, movement, collection, save, and continue all work offline.
- [ ] Close and relaunch the app without a startup error.
- [ ] App remains usable after rotating/reopening only if the device permits rotation; landscape is the intended orientation.

Do not publish a debug APK as a store release. Production signing, final art/audio, full content, performance, privacy/store documentation, and RuStore compliance remain separate release gates.
