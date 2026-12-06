# ETERNIA v1 engineering delta — 4 December 2026

This supplemental record captures the latest offline-policy hardening and exact GitHub Actions evidence. It supplements (and does not replace) `docs/V1-DELIVERY-PLAN.md`.

## Verified Android Gate 0 runs

| Run | Run ID | Exact tested commit | Result | Artifact |
|---:|---|---|---|---|
| 238 | 47247745730 | `a55e18f66eba9a1d308e11e5d3a5f979021d53ce` | Passed | `15794158468` |
| 239 | 47249091163 | `64715d2d4d23ac4e726ab9b0bb0ffd5e75b6a99f` | Passed | `15797715829` |
| 240 | 47249503426 | `34421cfea613ce490d47708e5cf434e7dc72ac9b` | Passed | `15798910655` |

All three runs completed project import/startup, save recovery/legacy compatibility, gameplay validation/bounds, responsive UI/modal tests, English/Russian localization parity, offline/privacy policy tests, Android debug export, manifest audit and APK/checksum artifact upload.

### Run 240 artifact

- Artifact: `eternia-gate0-debug-apk`, ID `15798910655`
- Size: 28,380,468 bytes
- Archive SHA-256: `c38380cbf75910bd059a10e03461c3da394199d8bcd78c5a15d09d62e17f49de`
- Expires: 11 December 2026
- Debug validation APK only; not production-signed.

## Offline-policy milestones

| Milestone | Change | Evidence |
|---:|---|---|
| 163 | Recursively discover every runtime GDScript under `res://scripts` and scan it for forbidden APIs/service markers | Passed Run 238 on `a55e18f` |
| 164 | Make marker detection case-insensitive and add lowercase/mixed-case detector fixtures | Passed Run 239 on `64715d2` |
| 165 | Add process execution and dynamic platform bridge APIs to the denylist, with detector fixtures | Passed Run 240 on `34421cf` |
| 166 | Add `OS.shell_open` to the offline execution denylist and test mixed-case marker detection | Implemented in `9bb9c4e6f45021305b4b6ad67d5627adf4ca2945`; Run 241 pending |

The denylist now includes network transports, process execution, external shell launch, Java bridge access, dynamic class instantiation and engine singleton access, alongside third-party analytics/advertising markers. This is a static source policy check, not a claim that the application previously used these APIs.

## Run 241 — pending

- Run ID: `47251025771`
- Tested source/test commit: `9bb9c4e6f45021305b4b6ad67d5627adf4ca2945`
- Scope: full Android Gate 0, including the new mixed-case `OS.shell_open` detector fixture.
- Last observed state: queued; the Android job had started as in progress.
- Do not mark milestone 166 passed until Run 241 completes successfully.

## Release gate

PR #8 remains open and unmerged. Automated debug APK validation does not constitute production signing, physical device acceptance or store publication. The owner’s single consolidated 52-point phone/tablet acceptance remains scheduled for 24:00 IST on 4 December 2026. Do not request iterative device acceptance before that session.
