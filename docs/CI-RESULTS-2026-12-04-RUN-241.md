# ETERNIA — Run 241 CI evidence

Date: 4 December 2026

## Result

ETERNIA — Gate 0 Android APK, workflow run #241, completed successfully.

- Run ID: `47251025771`
- Exact tested source/test commit: `9bb9c4e6f45021305b4b6ad67d5627adf4ca2945`
- Branch: `v1/regional-world-environments`
- Workflow: [ETERNIA — Gate 0 Android APK](https://github.com/ErTapanJatakia/Eternia/actions/runs/47251025771)
- Job ID: `144766471475`
- Conclusion: `success`

## Passed stages

All 17 substantive stages completed successfully:

1. Set up job and check out source
2. Set up Java 17 and Android SDK
3. Install Android export components
4. Download Godot and matching export templates
5. Configure Godot Android SDK paths
6. Import and validate project
7. Smoke-test startup scene and reject script errors
8. Test save backup recovery and legacy compatibility
9. Test gameplay state validation and bounds
10. Test responsive controls and modal overlays
11. Test English and Russian localization parity
12. Test offline and privacy runtime policy
13. Export Android debug APK
14. Audit exported APK manifest
15. Upload APK and checksum
16. Post-job Java cleanup
17. Complete job

The offline-policy test includes recursive runtime GDScript discovery, case-insensitive marker matching, and denylist checks for network transports, process execution, external shell launch (`OS.shell_open`), Java bridge access, dynamic class instantiation and engine singleton access, plus third-party analytics/advertising markers.

## Artifact

- Artifact: `eternia-gate0-debug-apk`
- Artifact ID: `15802015567`
- Size: 28,380,669 bytes
- Archive SHA-256: `125d0b0a73ee2983d59dcd61843f0f5008568227e9007c1aa45043659ecd9523`
- Expiry: 11 December 2026
- Type: debug validation APK; not production-signed.

## Milestone closure

Milestone 166 — deny external shell launch through `OS.shell_open`, with mixed-case detector regression — is **passed** by this run.

## Evidence boundary

Run #241 tests commit `9bb9c4e`. The current PR head may contain later documentation-only commits; this run does not claim to test those later commits. Physical device acceptance, production signing and RuStore publication remain separate release gates.
