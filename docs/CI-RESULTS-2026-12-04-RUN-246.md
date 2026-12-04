# ETERNIA — Run 246 CI evidence

Date: 4 December 2026 (IST)

## Result

ETERNIA — Gate 0 Android APK completed successfully.

- Run number: 246
- Run ID: `47256639221`
- Workflow: [ETERNIA — Gate 0 Android APK](https://github.com/ErTapanJatakia/Eternia/actions/runs/47256639221)
- Job ID: `144785449537`
- Branch: `v1/regional-world-environments`
- Exact tested source SHA: `c9285754260f03828ab5811539f3d8219e49fafc`
- Job conclusion: `success`
- All 18 substantive stages completed successfully.

## Defect closure

Run #245 exposed a stale title-screen save-preservation fixture. It supplied `level=7` without the corresponding `xp` and `xp_to_next` fields, which correctly failed the newly hardened atomic progression tuple validator.

Commit `c9285754260f03828ab5811539f3d8219e49fafc` corrected the fixture to use the complete, consistent tuple:

- `level = 7`
- `xp = 0`
- `xp_to_next = 400`

The production validator was not weakened. The new progression integrity test and the existing UI save-preservation test both passed in Run #246.

## Passed stages

1. Set up job and checkout
2. Java 17 setup
3. Android SDK setup
4. Android export components installation
5. Godot 4.7.2 and matching export templates
6. Godot Android SDK path configuration
7. Project import and validation
8. Startup smoke test and script-error guard
9. Save backup recovery and legacy compatibility
10. Save progression tuple integrity
11. Gameplay state validation and bounds
12. Responsive controls and modal overlays
13. English and Russian localization parity
14. Offline and privacy runtime policy
15. Android debug APK export
16. Exported APK manifest audit
17. APK and checksum artifact upload
18. Post-job cleanup and job completion

The manifest audit passed for package `com.eternia.game`, minimum SDK 24, target SDK 36, Android game classification, landscape orientation, exported Godot launcher alias, MAIN/LAUNCHER intent, packaged launcher icon resource and absence of INTERNET permission.

## Artifact

- Artifact name: `eternia-gate0-debug-apk`
- Artifact ID: `15805790078`
- Size: 28,382,380 bytes
- Archive SHA-256: `640f16f6a4e8b42118e5831eda377998bf95614ce51b59ed51133cca533dc18d`
- APK SHA-256: `23e824c15cd2ed1ad7021c845681669ecc89b03686f45f39af02819ec4eebf26`
- Expires: 11 December 2026
- Classification: debug validation APK; **not production-signed**.

## Integration process tracker

| Milestone | Description | Status / evidence |
|---:|---|---|
| 167 | Require complete progression tuple whenever any of level/xp/xp_to_next exists | Passed Run #245 on `7f623ca` |
| 168 | Add regression coverage for schema-only acceptance, valid complete tuple, partial tuple rejection and inconsistent tuple rejection | Passed Run #245 on `7f623ca` |
| 169 | Include progression-integrity regression in the full Android workflow | Passed Run #245 on `7f623ca` |
| 170 | Repair title-screen save-preservation fixture without weakening progression validation | Passed Run #246 on `c928575` |
| 171 | Complete full Android Gate 0 on the corrected candidate, including UI, localization, offline policy, export and manifest audit | Passed Run #246 (`47256639221`) on `c928575` |

## CI maintenance observations

The run passed, but GitHub emitted non-fatal maintenance warnings:
- `actions/checkout@v4`, `actions/setup-java@v4`, `actions/upload-artifact@v4` and `android-actions/setup-android@v3` currently target Node.js 20 and are being forced to Node.js 24 by the runner.
- Node dependency deprecation warnings were emitted for `punycode` and `url.parse()`.

These warnings did not affect this run's result. Action-version migration should be handled as a separate, compatibility-checked CI maintenance change; no workflow dependency was changed as part of this defect fix.

## Release boundary

This is a successful full **debug validation** run. It does not constitute production signing, physical phone/tablet acceptance, or RuStore publication. PR #8 remains open and unmerged pending the owner's one consolidated 52-point physical acceptance session at 24:00 IST on 4 December 2026, remediation of any findings, and final candidate validation.
