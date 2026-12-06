# ETERNIA v1 — Engineering Evidence Update
**Date:** 6 December 2026 (IST)  
**Branch:** `v1/regional-world-environments`  
**Pull request:** [#8](https://github.com/ErTapanJatakia/Eternia/pull/8) — open, unmerged  
**Package:** `com.eternia.game`

## Latest validated candidate — Run #359

[GitHub Actions Run #359](https://github.com/ErTapanJatakia/Eternia/actions/runs/47589533567) completed successfully on exact source SHA `4e74b9e56f60243dbbbb1da60e39d4c10bdd8f06`.

- Workflow: ETERNIA — Gate 0 Android APK
- Run ID: `47589533567`; run number: `359`
- Job ID: `145892436790`
- Result: **success**
- All 19 substantive Android Gate 0 stages passed, including project import/startup, save recovery and progression integrity, gameplay/bounds, responsive controls/modal overlays, art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload.
- Artifact ID: `15961744009`
- Artifact name: `eternia-gate0-debug-apk`
- Size: 28,420,392 bytes
- Archive SHA-256: `fbf980f6b54a7564f88beab3b34ae1b626e0ea6edaebd700347c375aabf87873`
- Expires: 13 December 2026
- [Download artifact from Actions](https://github.com/ErTapanJatakia/Eternia/actions/runs/47589533567/artifacts/15961744009)
- This is a **debug validation APK**, not a production-signed release.

## Milestone 260 — restored encounter dialogue progression

Added to `project/tests/save_progression_integrity_test.gd` and validated in Run #359.

For each of the five regions, the automated regression now:
1. Loads a schema-v4 stage-0 snapshot in which all three regional enemies are defeated.
2. Verifies the restored quest stage remains 0 and the encounter remains defeated.
3. Interacts with the regional guide at the guide's actual authored position.
4. Verifies the guide returns the `encounter_complete` response.
5. Verifies the quest advances to stage 2, opening the cleared-gate progression.
6. Verifies the resulting post-dialogue snapshot passes the semantic save validator.

**Outcome:** all five regional cases passed in the full Android Gate 0 workflow. This closes the previously pending milestone 260 after milestone 259's actual runtime restore coverage in Run #357.

## Prior supporting evidence

- Run #357 (`47589072751`) passed on `1db3c5abc7e0e9aabbe8c34de9015792f2534166`, artifact `15961992079`, archive SHA-256 `2b5f7bc2e060e6fbe22a338aee42dccdeb661bb853eb6ba505c9d9edae506b69`. It established actual runtime restoration of the pre-dialogue defeated-enemy state in all five regions.
- Run #355 (`47527149077`) passed on `8eee424c84748f108c6cdd3be4cb4f4e806757ff`, artifact `15935412837`, archive SHA-256 `64747ae386d90ecaa51102a207d531fda3398d8db53bca1dd9261448babade29`. It established runtime-generated fresh/active/cleared snapshots and stage-0/all-enemies-defeated validator compatibility.

## Release and acceptance gates

- The owner’s one comprehensive 52-point physical phone/tablet acceptance remains scheduled for **24:00 IST on 6 December 2026**. No interim device acceptance is requested.
- PR #8 remains open and unmerged until physical acceptance, defect closure and a fresh full Android Gate 0 validation on the final candidate.
- The latest candidate for physical acceptance is Run #359 unless a later source or documentation commit is made; any later commit must complete its own full workflow before it becomes the current candidate.
- Debug artifacts do not satisfy production signing. E-029 remains deferred until the release-signing stage.
- Final icon/screenshots, publisher/legal/contact details, privacy-policy approval, RuStore declarations/submission and GitVerse mirror remain separate release gates.
