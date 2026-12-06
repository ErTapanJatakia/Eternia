# ETERNIA v1 — Engineering Evidence Update
**Date:** 6 December 2026 (IST)  
**Branch:** v1/regional-world-environments  
**Pull request:** [#8](https://github.com/ErTapanJatakia/Eternia/pull/8) — open, unmerged  
**Package:** com.eternia.game

## Latest validated candidate — Run #362

[GitHub Actions Run #362](https://github.com/ErTapanJatakia/Eternia/actions/runs/47591698424) completed successfully on exact source SHA 777281f91da29d488ecd961b339f4ed382095a7a.

- Workflow: ETERNIA — Gate 0 Android APK
- Run ID: 47591698424; run number: 362
- Job ID: 145899338511
- Result: **success**
- All 19 substantive Android Gate 0 stages passed, including Godot import/startup, save backup recovery and legacy compatibility, progression integrity, gameplay validation/bounds, responsive controls/modal overlays, art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload.
- Artifact ID: 15963385727
- Artifact name: eternia-gate0-debug-apk
- Size: 28,422,313 bytes
- Archive SHA-256: 3e9ec90beb9c4878ecfe7193da11a6c618fbac239bc50bb02b1d92ad138f95c8
- Expires: 13 December 2026
- [Download artifact from Actions](https://github.com/ErTapanJatakia/Eternia/actions/runs/47591698424/artifacts/15963385727)
- This is a **debug validation APK**, not a production-signed release.

## Milestone 262 — schema-v4 quest-roster recovery invariants

Added to project/tests/save_manager_test.gd and validated in Run #362.

The new tests verify:
1. Stage 0 with all three enemies defeated remains a valid pre-dialogue snapshot.
2. Stage 1 with at least one living enemy remains valid.
3. Stage 2 with all enemies defeated remains valid.
4. An active quest with no living enemies is rejected.
5. A cleared quest with a living enemy is rejected.
6. A truncated enemy roster is rejected.
7. An enemy record missing required persisted fields is rejected.

The malformed-state cases are included in the save-manager recovery fixtures, ensuring invalid primary data cannot be accepted as a valid save during recovery validation. No runtime save schema or gameplay serialization format was changed.

**Outcome:** all cases passed in the full Android Gate 0 workflow on the exact commit above.

## Milestones 259–261 — actual restore and progression evidence

- Run #357 (47589072751) passed on 1db3c5abc7e0e9aabbe8c34de9015792f2534166, artifact 15961992079, archive SHA-256 2b5f7bc2e060e6fbe22a338aee42dccdeb661bb853eb6ba505c9d9edae506b69. It established actual runtime restoration of the pre-dialogue defeated-enemy state in all five regions.
- Run #359 (47589533567) passed on 4e74b9e56f60243dbbbb1da60e39d4c10bdd8f06, artifact 15961744009, archive SHA-256 fbf980f6b54a7564f88beab3b34ae1b626e0ea6edaebd700347c375aabf87873. It established guide interaction and quest completion after that restore across all five regions.
- Run #361 (47590985386) passed on 1adf32fb06c6af79303ce54b1552a0178f089785, artifact 15962422560, archive SHA-256 9474a2f374373c71ed16fe590d0596585a5b738aacdac72052c39da436c4cc02. It established actual disk save/load, runtime restoration and guide completion across all five regions.

## Release and acceptance gates

- The owner’s one comprehensive 52-point physical phone/tablet acceptance remains scheduled for **24:00 IST on 6 December 2026**. No interim device acceptance is requested.
- PR #8 remains open and unmerged until physical acceptance, defect closure and a fresh full Android Gate 0 validation on the final candidate.
- The current candidate is Run #362. Any subsequent source change must complete its own full workflow before it becomes the validated candidate.
- Debug artifacts do not satisfy production signing. E-029 remains deferred until the release-signing stage.
- Final icon/screenshots, publisher/legal/contact details, privacy-policy approval, RuStore declarations/submission and GitVerse mirror remain separate release gates.
