# ETERNIA — Security and Privacy Review

**Review scope:** Current offline Android candidate on `v1/regional-world-environments`  
**Review date:** 3 December 2026  
**Status:** Baseline review documented; final release review remains open.

## 1. Product security boundary

ETERNIA is designed as an offline, single-player Android game. The current candidate has no account system, backend, multiplayer service, cloud save, analytics, advertising SDK, or paid API.

The Android export preset explicitly sets `permissions/internet=false`. The runtime scripts are expected to remain free of HTTP, socket, WebSocket, peer-to-peer and third-party tracking/advertising integrations. A headless policy test is now part of the Android workflow to detect regressions in these constraints.

## 2. Local data inventory

| Data | Purpose | Storage |
|---|---|---|
| Player coordinates | Resume the current journey | `user://eternia_save.json` |
| Collected shard identifiers | Preserve exploration progress | Same local save |
| Region, quest, enemy and progression state | Resume gameplay | Same local save |
| Inventory and equipment tiers | Preserve player progression | Same local save |
| Locale and joystick placement | Preserve local preferences | `user://eternia_settings.cfg` |

The current design does not require player identity, email address, phone number, precise location, contacts, payment information or online identifiers.

## 3. Persistence controls

- JSON is parsed as data; save contents are not evaluated as executable code.
- Primary and backup payloads use the same structural validation.
- The outer envelope version, finite numeric player coordinates, shard identifier array and gameplay-state dictionary are checked. Non-finite player coordinates (NaN and positive/negative infinity) are rejected both when saving and when validating persisted payloads.
- Invalid primary data falls back only to a valid backup. Invalid or unsupported backup data fails closed.
- Backup staging is verified before the primary save is replaced.
- Gameplay-state fields are type-checked and bounded before application. Region, progression, health, quest stage, inventory and equipment values are constrained to supported ranges.
- Legacy outer-envelope v1 remains supported and initializes gameplay state safely.
- Regression tests cover repeated backup rotation, corrupt/malformed primary and backup files, unsupported future schemas, malformed gameplay fields, safe bounds, valid-state preservation and rejection of non-finite save coordinates.

## 4. Known limitations and residual risks

- Local save files are not encrypted or cryptographically authenticated. A user with filesystem access or a modified device can inspect or alter local progress. This is a deliberate low-complexity design for a fully offline game, not a secure storage mechanism for secrets.
- There is no cloud backup or remote recovery. A device-level loss or deletion of app data can result in loss of progress.
- Structural validation reduces crash/corruption risk but does not prove that every semantically modified save is legitimate.
- No production signing credentials are stored in the repository. The current workflow exports a debug APK, not a production release.

## 5. Release gates still required

1. Recheck the final merged Android manifest and permissions from the release artifact.
2. Review the final dependency and asset inventory, including provenance and licence obligations.
3. Confirm package identity and production signing custody.
4. Complete final phone/tablet acceptance and offline behaviour regression.
5. Prepare accurate RuStore privacy and publisher declarations. Do not claim collection or processing practices that have not been verified against the final build and store SDK inventory.

## 6. Current assessment

The current architecture has a small offline attack surface and intentionally avoids collection of personal data and third-party runtime services. The automated offline/privacy policy test passed in Android gate Run #76. Additional save-coordinate hardening and localization parity checks are being validated in Run #80. This document is an engineering review, not a formal security certification or legal privacy opinion.


## Additional local save input bounds

The local save reader rejects files larger than 256 KiB before JSON parsing. The current five-shard game schema is enforced as a unique allowlist (`shard_00` through `shard_04`); unknown, duplicate, non-string and excess shard entries invalidate the primary payload and permit recovery only from a valid backup. Gameplay integer fields reject fractional values rather than truncating them. These are defensive local-data integrity controls, not a claim that a modified local save can be prevented from being edited by the device owner. Automated validation is pending in Run #95.


## Save-write validation and bounded serialization

Before writing, the save manager now validates collected shard identifiers against the five defined IDs, rejects duplicates and serializes the candidate payload to measure its UTF-8 size. Payloads exceeding 256 KiB are rejected before a temporary file is opened, preserving the existing primary save. Regression coverage verifies that unknown/duplicate shard input and oversized gameplay-state payloads do not alter the existing primary file. These follow-up tests are implemented after successful Run #95 and await a fresh automated run.
