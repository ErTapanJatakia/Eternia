# ETERNIA — Android Gate 0 CI Results — Run #247

**Date:** 4 December 2026 (IST)  
**Workflow:** ETERNIA — Gate 0 Android APK  
**Run ID:** 47257778084  
**Job ID:** 144789348135  
**Tested source SHA:** `fbfa596bd535fd921905e89b0bf171bbd215b8b5`  
**Branch:** `v1/regional-world-environments`  
**Result:** Success

## Validation outcome

All 18 substantive stages passed on the exact PR head:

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

## Manifest audit

The exported APK passed checks for:

- Package: `com.eternia.game`
- Minimum SDK: 24
- Target SDK: 36
- Android game classification: `appCategory=game`, `isGame=true`
- Landscape orientation
- Exported Godot launcher alias targeting `GodotApp`
- MAIN/LAUNCHER intent
- Packaged launcher icon resource
- No `android.permission.INTERNET`

## Artifact integrity

- Artifact name: `eternia-gate0-debug-apk`
- Artifact ID: `15805867091`
- Size: 28,382,376 bytes
- Artifact ZIP SHA-256: `8f9d965285104d2d8c7928974c8b7897b6963264f4b43dbeb875a57bb2d15ae0`
- APK SHA-256: `87ffd303805d8e46d52ae5e936c0b0ded683d3db833c52ed3cedbe401b923c25`
- Expires: 11 December 2026

This is a CI validation APK, not the final RuStore production release.

## Maintenance warnings

The workflow succeeded but emitted non-fatal compatibility/deprecation warnings: `actions/checkout@v4`, `actions/setup-java@v4`, `actions/upload-artifact@v4`, and `android-actions/setup-android@v3` target Node.js 20 while the runner forces Node.js 24. Dependency warnings included deprecated `punycode` and `url.parse()` behavior. These are recorded for a deliberate compatibility review; no major action upgrades were made in this run.

## Merge and physical acceptance gate

PR #8 remains open and unmerged. The owner will perform one comprehensive physical phone/tablet acceptance at **24:00 IST on 4 December 2026**. Any reported defects must be resolved and the final candidate revalidated before merge. This successful run validates only the exact SHA recorded above.

## Links

- [GitHub Actions Run #247](https://github.com/ErTapanJatakia/Eternia/actions/runs/47257778084)
- [Run artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47257778084/artifacts/15805867091)
- [Pull Request #8](https://github.com/ErTapanJatakia/Eternia/pull/8)
