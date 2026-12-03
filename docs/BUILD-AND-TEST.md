# Build and Device Test

## Cloud build
1. Open the repository's **Actions** tab.
2. Select **ETERNIA — Gate 0 Android APK**.
3. Choose **Run workflow** on the `main` branch.
4. Wait for the manually dispatched run to finish.
5. Download the `eternia-gate0-debug-apk` artifact.
6. Verify the workflow's SHA-256 output against the downloaded APK.

The workflow is intentionally manual. It does not run on pushes, pull requests, or a schedule.

## Physical-device test
On the owner's Android phone:
1. Install the downloaded debug APK.
2. Launch ETERNIA and confirm landscape orientation.
3. Verify the title and introductory text.
4. Use all four on-screen directional controls; confirm the character moves and remains within the visible play area.
5. Change the Android system language to Russian and relaunch; verify Russian strings.
6. Restore English (India) and verify the English fallback.
7. Enable airplane mode and relaunch; verify the game remains usable.
8. Close the app fully and relaunch it.
9. Record device model, Android version, APK SHA-256, and pass/fail results.

Do not publish a debug APK as a store release. Release signing, versioning, target API compliance, store assets, privacy disclosures, and final compatibility checks are separate release gates.
