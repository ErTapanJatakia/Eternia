# ETERNIA v1 — Engineering Evidence Update
**Date:** 6 December 2026 (IST)  
**Branch:** v1/regional-world-environments  
**Pull request:** [#8](https://github.com/ErTapanJatakia/Eternia/pull/8) — open, unmerged  
**Package:** com.eternia.game

## Latest validated candidate — Run #368

[GitHub Actions Run #368](https://github.com/ErTapanJatakia/Eternia/actions/runs/47624722788) completed successfully on exact source SHA `c64ae846907ac4bb0e475dfbfe80edd00f688367`.

- Workflow: ETERNIA — Gate 0 Android APK
- Run ID: 47624722788; run number: 368
- Job ID: 146003491347
- Result: **success**
- All 19 substantive Android Gate 0 stages passed, including Godot import/startup, save backup recovery and legacy compatibility, progression integrity, gameplay validation/bounds, responsive controls/modal overlays, art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload.
- Artifact ID: 15976888823
- Artifact name: eternia-gate0-debug-apk
- Size: 28,425,661 bytes
- Archive SHA-256: 8a0a2592beee81dfb122385e7dc307628cd26aeee75eb9b5365c83c87e1ab666
- Expires: 13 December 2026
- [Download artifact from Actions](https://github.com/ErTapanJatakia/Eternia/actions/runs/47624722788/artifacts/15976888823)
- This is a **debug validation APK**, not a production-signed release.

## Milestones 264–265 — direct runtime quest validation and legacy compatibility

Run #367 exposed a startup error because the direct runtime restore guard called an undefined `_is_integer_in_range()` helper. The helper was added as a static validator that rejects non-numeric/non-finite, fractional and out-of-range values. Regression cases were added for a valid integer quest stage and a fractional stage retaining bounded legacy normalization.

Run #368 passed the complete gameplay-state test stage and all other Android Gate 0 stages on the exact candidate SHA.

- **Milestone 264:** Direct runtime validation of schema-v4 quest/enemy snapshot consistency — passed Run #368.
- **Milestone 265:** Legacy bounded normalization compatibility for malformed quest-stage values — passed Run #368.

## Milestones 259–263 — actual restore and progression evidence

- Run #357 (47589072751) passed on 1db3c5abc7e0e9aabbe8c34de9015792f2534166, artifact 15961992079, archive SHA-256 2b5f7bc2e060e6fbe22a338aee42dccdeb661bb853eb6ba505c9d9edae506b69. It established actual runtime restoration of the pre-dialogue defeated-enemy state in all five regions.
- Run #359 (47589533567) passed on 4e74b9e56f60243dbbbb1da60e39d4c10bdd8f06, artifact 15961744009, archive SHA-256 fbf980f6b54a7564f88beab3b34ae1b626e0ea6edaebd700347c375aabf87873. It established guide interaction and quest completion after that restore across all five regions.
- Run #361 (47590985386) passed on 1adf32fb06c6af79303ce54b1552a0178f089785, artifact 15962422560, archive SHA-256 9474a2f374373c71ed16fe590d0596585a5b738aacdac72052c39da436c4cc02. It established actual disk save/load, runtime restoration and guide completion across all five regions.
- Run #362 (47591698424) passed on 777281f91da29d488ecd961b339f4ed382095a7a, artifact 15963385727, archive SHA-256 3e9ec90beb9c4878ecfe7193da11a6c618fbac239bc50bb02b1d92ad138f95c8. It established schema-v4 quest-roster recovery invariants and malformed recovery fixtures.
- Run #364 (47592456041) passed on ce5ebf3954ffcbbdbb070dfbbb5219f8b58b9c4d, artifact 15962919012, archive SHA-256 acba12bc445dff95ed0fdcaaf1c5b548a44e5e8bd67bf560645ea11dd6a220ff. It established direct runtime XP progression normalization.

## Release and acceptance gates

- The owner's one comprehensive 52-point physical phone/tablet acceptance remains scheduled for **24:00 IST on 6 December 2026**. No interim device acceptance is requested.
- PR #8 remains open and unmerged until physical acceptance, defect closure and a fresh full Android Gate 0 validation on the final candidate.
- The current validated candidate is Run #368. Any subsequent source change must complete its own full workflow before it becomes the validated candidate.
- Debug artifacts do not satisfy production signing. E-029 remains deferred until the release-signing stage.
- Final icon/screenshots, publisher/legal/contact details, privacy-policy approval, RuStore declarations/submission and GitVerse mirror remain separate release gates.
