# ETERNIA v1 — Engineering Evidence Update
**Date:** 6 December 2026 (IST)  
**Branch:** v1/regional-world-environments  
**Pull request:** [#8](https://github.com/ErTapanJatakia/Eternia/pull/8) — open, unmerged  
**Package:** com.eternia.game

## Latest validated candidate — Run #377

[GitHub Actions Run #377](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627665339) completed successfully on exact source SHA `0ff7f7d6815de6464e9f38b4bf6a34a301bf1b1f`.

- Workflow: ETERNIA — Gate 0 Android APK
- Run ID: 47627665339; run number: 377
- Job ID: 146012806869
- Result: **success**
- All 19 substantive Android Gate 0 stages passed, including Godot import/startup, save backup recovery and legacy compatibility, progression integrity, gameplay validation/bounds, responsive controls/modal overlays, art/animation/audio, English/Russian localization, offline/privacy policy, Android debug export, APK manifest audit and artifact upload.
- Artifact ID: 15978650974
- Artifact name: eternia-gate0-debug-apk
- Size: 28,428,517 bytes
- Archive SHA-256: af4e0c3538c920bad38f1c60caa5b721b31ecf2cb1fe51be1f157ee497fb4b2a
- Expires: 13 December 2026
- [Download artifact from Actions](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627665339/artifacts/15978650974)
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


## Milestones 266–267 — malformed enemy restore rejection

- **Milestone 266:** Direct runtime restore rejects malformed enemy health/alive tuples, fractional health, inconsistent alive/health flags and out-of-bounds coordinates — passed Run #370.
- **Milestone 267:** Direct runtime restore rejects non-finite coordinates (infinity/NaN), negative health, health above the regional maximum and out-of-bounds Y coordinates — passed Run #371.
- Run #370: `47625395746`, exact SHA `9ba67a3b55f9def2fcae1a882fd61c1db4e2e88f`, artifact `15976969671`, 28,426,676 bytes, archive SHA-256 `02533cbc533c09a74108dbd9bf3057b573336404039a0bc77bb165682082dcca`.
- Run #371: `47625566649`, exact SHA `90dc767d7c89b1a9607abe3c3e5ec17088ab926d`, artifact `15977119207`, 28,427,068 bytes, archive SHA-256 `c8faed58fcc63003ec08d785a4aaca16c4280d61a1f068fbbae208d4c808049d`.
- Both runs passed all 19 substantive Android Gate 0 stages. Both artifacts are debug validation APKs, not production-signed.

The owner's single comprehensive 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 6 December 2026. PR #8 remains open and unmerged until that acceptance, defect closure and final full Android Gate 0 validation.


## Milestones 268–269 — modal persistence and fail-closed overlay entry

- **Milestone 268 — validated:** Inventory and Quest Journal save the current gameplay state before switching to a paused modal overlay. Regression assertions verify the latest player position is present in the persisted save after opening each overlay. Passed Run #373 on exact SHA `dcc23691bf98e679a9061f684b0c0084bcee36a0`.
- **Milestone 269 — validated:** If the pre-open save fails, the overlay does not become visible and gameplay is not paused. The save-failure notice remains visible; after restoring valid player state, a valid save and overlay opening succeed. Passed Run #375 on exact SHA `5aba9fdc2051152dbba1883bb7e3bb7612082d26`.
- Run #373: `47626499648`; artifact `15978021205`, 28,427,345 bytes; archive SHA-256 `dc146744eabfa0b92cec36461dd1dd9d2c19caf355592a7eafb1ef7fa59e7be3`.
- Run #375: `47627233938`; artifact `15978038423`, 28,427,660 bytes; archive SHA-256 `db2fa24feee88ba286d9660fad80b1735b6cc823bc3fa52a3cd839b6c27e4af2`.
- Both runs passed all 19 substantive Android Gate 0 stages. Artifacts are debug validation APKs, not production-signed.
- [Run #373](https://github.com/ErTapanJatakia/Eternia/actions/runs/47626499648) · [Run #375](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627233938).

## Current acceptance and merge gate

The owner's single comprehensive 52-point physical phone/tablet acceptance remains scheduled for **24:00 IST on 6 December 2026**. No interim device acceptance is requested. PR #8 remains open and unmerged until that session, defect closure and final full Android Gate 0 validation on the final candidate. Production signing, legal/publisher review, RuStore declarations and GitVerse mirroring remain separate release gates.


## Milestone 270 — lifecycle save failure remains visible over open overlays

The lifecycle regression now covers the case where Android backgrounds ETERNIA while Inventory or Quest Journal is already visible. If the save fails, the localized failure message is written into the visible overlay title and the HUD notice remains available after closing the overlay. If a later save succeeds, the HUD warning is cleared and the overlay title/body are refreshed to their normal content.

- **Milestone 270 — validated:** lifecycle save failure surfaced above an open modal; successful recovery restores the overlay — Run #377.
- Exact source SHA: `0ff7f7d6815de6464e9f38b4bf6a34a301bf1b1f`.
- Run #377: `47627665339`; job `146012806869`; all 19 substantive Android Gate 0 stages passed.
- Artifact `15978650974`, 28,428,517 bytes; archive SHA-256 `af4e0c3538c920bad38f1c60caa5b721b31ecf2cb1fe51be1f157ee497fb4b2a`; expires 13 December 2026.
- [Run #377](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627665339) · [Artifact](https://github.com/ErTapanJatakia/Eternia/actions/runs/47627665339/artifacts/15978650974).

## Current acceptance and merge gate

The owner's single comprehensive 52-point physical phone/tablet acceptance remains scheduled for **24:00 IST on 6 December 2026**. No interim device acceptance is requested. PR #8 remains open and unmerged until that session, defect closure and final full Android Gate 0 validation on the final candidate. Production signing, legal/publisher review, RuStore declarations and GitVerse mirroring remain separate release gates.
