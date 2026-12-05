# ETERNIA Android Gate 0 — Run #351

**Date:** 5 December 2026  
**Workflow run:** [47503896967](https://github.com/ErTapanJatakia/Eternia/actions/runs/47503896967)  
**Tested source SHA:** `fbc5583505228de271de344fa25ad20f3d93ef02`  
**Result:** Passed — all 19 substantive Android Gate 0 stages and cleanup completed successfully.

## Validated stages

1. Java 17 and Android SDK setup
2. Godot Android export components and matching templates
3. Project import and validation
4. Startup-scene smoke test and script-error rejection
5. Save backup recovery and legacy compatibility
6. Save progression tuple integrity
7. Gameplay state validation and world bounds
8. Responsive controls and modal overlays
9. Original art, animation, audio and persisted mute settings
10. English and Russian localization parity
11. Offline/privacy runtime policy
12. Android debug APK export
13. Exported APK manifest audit
14. APK and checksum artifact upload

All remaining substantive stages and post-job cleanup also completed successfully.

## Save integrity correction

The run validates the schema-v4 regional quest/enemy consistency changes. A schema-v4 quest snapshot carrying `quest_stage` must contain the complete three-enemy roster. A cleared quest cannot contain living enemies; an uncleared objective cannot contain an entirely defeated roster. The canonical progression fixture now reflects the runtime's three-enemy regional encounter.

The candidate also retains schema compatibility for older envelopes and schema-only legacy-compatible gameplay snapshots.

## Android artifact

- Artifact: `eternia-gate0-debug-apk`
- Artifact ID: `15925502717`
- Size: 28,418,682 bytes
- Archive SHA-256: `ac2fd4aadfdd73f94bf3f9a988ecdbdb4303f88242de20fa999acd2c0f236d1c`
- Expires: 12 December 2026

This is a CI debug validation APK, not a production-signed RuStore release.

## Limitations

This workflow does not constitute physical device acceptance, penetration testing, legal privacy approval, production signing or RuStore publication. The owner’s single comprehensive physical acceptance remains scheduled for 24:00 IST on 5 December 2026.
