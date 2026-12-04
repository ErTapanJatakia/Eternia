# ETERNIA — Security and Privacy Review

**Review scope:** Current offline Android candidate on `v1/regional-world-environments`  
**Review date:** 3 December 2026  
**Status:** Baseline review documented; final release review remains open.

## 1. Product security boundary

ETERNIA is designed as an offline, single-player Android game. The current candidate has no account system, backend, multiplayer service, cloud save, analytics, advertising SDK, or paid API.

The Android export preset explicitly sets `permissions/internet=false`. The runtime scripts are expected to remain free of HTTP, socket, WebSocket, peer-to-peer and third-party tracking/advertising integrations. A headless policy test checks project configuration and runtime source markers. The Android workflow also inspects the exported APK manifest with Android `aapt`, fails if `android.permission.INTERNET` is present, and verifies the packaged application ID and application label.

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
- Save writes reject unknown or duplicate shard identifiers and serialized payloads larger than 256 KiB before opening the temporary save file. Regression cases verify that these rejected inputs leave the existing primary save byte-for-byte unchanged.

## 4. Autosave and application lifecycle

The current gameplay candidate writes progress automatically every 10 seconds while the world is active. It also requests a save when Android reports application pause, when the window close request is received, and when the main scene exits. Existing event-driven saves remain in place for meaningful state changes such as shard collection, combat, interaction, upgrades, healing and pause.

This reduces routine progress loss without introducing a backend, network permission, account, analytics or third-party service. A sudden process kill, operating-system crash or power loss between autosave intervals can still lose the most recent unsaved interval; this is a residual limitation, not a guarantee of zero data loss. The autosave/lifecycle code passed the complete Android workflow in Run #117 (47111399113), including the automated mobile input and stale-pointer regression; physical phone/tablet acceptance remains scheduled for 24:00 IST.

## 5. Known limitations and residual risks

- Local save files are not encrypted or cryptographically authenticated. A user with filesystem access or a modified device can inspect or alter local progress. This is a deliberate low-complexity design for a fully offline game, not a secure storage mechanism for secrets.
- There is no cloud backup or remote recovery. A device-level loss or deletion of app data can result in loss of progress.
- Structural validation reduces crash/corruption risk but does not prove that every semantically modified save is legitimate.
- No production signing credentials are stored in the repository. The current workflow exports a debug APK, not a production release.

## 6. Release gates still required

1. Recheck the final merged Android manifest and permissions from the release artifact.
2. Review the final dependency and asset inventory, including provenance and licence obligations.
3. Confirm package identity and production signing custody.
4. Complete final phone/tablet acceptance and offline behaviour regression.
5. Prepare accurate RuStore privacy and publisher declarations. Do not claim collection or processing practices that have not been verified against the final build and store SDK inventory.

## 7. Current assessment

The current architecture has a small offline attack surface and intentionally avoids collection of personal data and third-party runtime services. The offline/privacy policy, autosave and mobile lifecycle checks passed in Run #117 (47111399113) on commit 006700133f5665997eee68058f78d41121a18d23. This document is an engineering review, not a formal security certification or legal privacy opinion.


## Mobile input lifecycle

When Android pauses the application or the desktop window loses focus, the joystick resets its held touch/mouse pointer and visual offset. The main scene also clears the player's virtual movement direction on application pause and resume. This prevents a held pointer from leaving movement latched after an interruption. The automated UI regression and lifecycle follow-up passed in Run #117; the scheduled physical acceptance remains outstanding.


## Exported APK manifest verification

A post-export workflow gate now inspects the generated APK rather than relying only on the source export preset. It uses the Android SDK `aapt` utility to dump the packaged permission list and fails if `android.permission.INTERNET` is declared. It also verifies the packaged application ID (`com.eternia.game`) and application label (`ETERNIA`). This gate passed in Run #118 (47111905775): the packaged application ID (`com.eternia.game`) and label (`ETERNIA`) were verified, and the APK did not declare `android.permission.INTERNET`. The final production artifact must be checked again after production signing/export.


### Run #118 artifact evidence
- Run #118 exported APK SHA-256: `80c9f14ab9466eb006c3ec070156e77b2daf6f358ef638c635e312e9ae1fac44`.
- The artifact was downloaded from GitHub Actions and its embedded `SHA256SUMS.txt` was independently checked against the APK bytes; both hashes matched.
- This is a debug validation APK, not a production-signed release. Repeat the manifest and checksum verification against the final production artifact.


### Staged save-write verification

Before backup rotation or primary-save replacement, the save manager now checks the temporary file's post-flush I/O status and reads the staged JSON back through the same envelope validator used for recovery. A failed flush or invalid/truncated staged file is rejected and removed before the existing primary can be replaced. The save regression harness also checks immediate read-back after a successful write and verifies that the temporary file is not left behind. This hardening is committed in PR #8 and awaits fresh CI validation (Run #120).


### Exact staged-payload integrity comparison

The staged-save read-back gate now compares the complete parsed staged payload against the in-memory payload intended for persistence, not merely its envelope validity. A mismatch causes the staged file to be removed and the write to be rejected before backup rotation or primary replacement. The regression harness asserts that the complete payload—including player coordinates, shard identifiers, gameplay state and save timestamp—is preserved by read-back. The additional comparison and regression are committed in PR #8 and require fresh CI validation.


### Player world-boundary regression coverage

The main UI headless regression now drives the active player beyond the left and bottom world edges and asserts that the main gameplay loop clamps the player back inside the supported play area. This guards against future controller or viewport-layout changes allowing the player to leave the playable region. Test-only addition; fresh CI validation required.


## Run #120 success — staged save read-back validation

Run #120 (`47112742255`) completed successfully on commit `cd78c1e646874935f58499a8a583ae29e0da04fc`. All 17 substantive workflow stages passed, including the save-manager regression that verifies successful writes are immediately readable and do not leave a temporary file, gameplay-state validation, responsive controls/mobile lifecycle tests, localization parity, offline/privacy checks, Android debug APK export, APK manifest audit and artifact upload. Artifact ID `15722412434`, size 28,109,438 bytes; archive digest `sha256:e82732e76f8f5e3669304a2c96c0022f80b06672427b82780bb48135aa599514`; expires 10 December 2026.

Subsequent PR #8 changes extend staged-save verification to compare the entire parsed payload with the intended in-memory payload, and add active-player world-boundary regression assertions. Those newer changes are not covered by Run #120; fresh CI validation is pending in Runs #122 and #123.


## 8. Latest save-integrity validation follow-up — 3 December 2026

The staged-save write path now compares the fully parsed staged payload with a separately parsed representation of the intended serialized payload before rotating the backup or replacing the primary save. This avoids comparing JSON text representations while retaining a full payload integrity check. A regression assertion was added for the complete read-back fields: envelope schema, player coordinates, shard identifiers, gameplay state and a finite save timestamp.

Run #126 (47115109160) reached the save-manager suite after successful SDK setup, project import and startup smoke test. It failed because the test compared the entire parsed Dictionary against a literal Dictionary, which was overly strict for JSON numeric representation. The save operation itself succeeded; the failure was in the assertion. The test was corrected in commit 40fc5fb778abf48f6a1efc2672f7cc2aefb14a98 to assert each persisted field and numeric value explicitly. A fresh full workflow is running for that correction; no pass is claimed until it completes. PR #8 remains unmerged pending the complete CI gate and the scheduled 24:00 IST phone/tablet acceptance.


## 9. Accessibility and keyboard navigation follow-up — 3 December 2026

The main scene now remains responsive to input while the scene tree is paused, while its gameplay processing path continues to return immediately whenever gameplay is inactive or paused. Escape/Back closes the inventory or journal overlay, resumes from the pause menu, or opens the pause menu during active gameplay. Focus is moved to the relevant close/resume control when an overlay or pause menu opens and restored to the originating HUD control when it closes. The UI regression harness covers Escape/Back overlay dismissal, pause/resume and the always-processing input controller. These changes are committed on the PR #8 branch; they have not yet received a fresh CI run and are not claimed as validated.


## 10. Focus restoration regression coverage — 3 December 2026

The main UI test now explicitly verifies the GUI focus owner at each accessibility transition: inventory and journal opening focus their close control; closing each overlay restores focus to its originating HUD button; Escape dismissal performs the same restoration; opening the pause menu focuses Resume; and Escape-resume restores focus to the pause HUD control. These are automated focus-owner assertions in commit `4f32ed9b6e7faa8c6d38a07c12fc60c243bb3b0a`. They are implemented but remain pending a fresh GitHub Actions run. Existing Run #133 validates the preceding keyboard navigation and paused-simulation implementation, not these new assertions.


## 11. Focus restoration assertions — CI evidence — 3 December 2026

Run #134 (`47117354783`) passed on `4f32ed9b6e7faa8c6d38a07c12fc60c243bb3b0a`. The UI regression now verifies focus owner at overlay/pause transitions and on return to the originating HUD controls. The complete Android workflow also passed save recovery, gameplay validation, responsive/modal regression, localization, offline/privacy, APK export and manifest audit. Artifact `15727027153` SHA-256 `fcf42a54bbebc1c7efaa0ddca7666e5da62755a1fea5174bdbc266482155043b`. Two subsequent PR commits changed documentation only; the current PR head has no unvalidated runtime/test source changes. Physical phone/tablet acceptance remains pending at 24:00 IST.


## 12. Android Back-key accessibility regression — 3 December 2026

The UI test suite now covers the Android Back key separately from Escape, including inventory dismissal, pause-menu entry, resume, and focus restoration. This targets the mobile hardware/system navigation path explicitly. Test commit `cc7157224c3c74fcb967484e1b7f81741af589ea`; Run #135 (`47118608936`) queued at the time of this update and pending completion.


## 13. Android Back-key regression validation — 3 December 2026

Run #135 (`47118608936`) passed all 17 substantive workflow stages on test commit `cc7157224c3c74fcb967484e1b7f81741af589ea`. This validates Android Back dismissal of the inventory overlay, pause-menu entry/resume, and focus restoration, alongside save recovery, gameplay bounds, responsive/modal UI, localization, offline/privacy, Android export and APK manifest audit. Artifact `15728030576` (28,113,131 bytes), archive digest `sha256:63b8265383b1dd655c712f7b0e3b5ceff95cd071cbd9144154639ec3d85a634c`, expires 10 December 2026. A subsequent test-only commit `8ec5ae2f1312137d88da62b0b54bafb4d8deb63d` adds Android Back handling for the quest journal and verifies key-release and key-echo events do not dismiss it; fresh CI validation is pending.


## 14. Android Back journal and key-event edge-case validation — 3 December 2026

Run #136 (`47120647641`) passed all 17 substantive workflow stages on test commit `8ec5ae2f1312137d88da62b0b54bafb4d8deb63d`. The UI regression now verifies Android Back dismisses the quest journal, resumes the game tree and restores focus to the journal HUD control; Back key-release and key-echo events leave the journal open. The same run revalidated startup, save recovery/legacy compatibility, gameplay validation and bounds, responsive/modal UI, localization parity, offline/privacy checks, Android debug export, manifest audit and artifact upload. Artifact `15730245909`, 28,113,619 bytes; archive digest `sha256:c8b041dc0b6f28a69411fa7665d169b19027d2e68f9aa4a597e44f03a10cd098`; expires 10 December 2026. This is a debug validation artifact, not the production-signed release build.


## Run #137 success — Android Back title-screen guard — 3 December 2026

Run #137 (`47121264419`) completed successfully on commit `a788b17ea889bc3205313962143b27c40aaff01c`. All 17 substantive workflow stages passed: Godot import/startup, save recovery and legacy compatibility, gameplay-state validation and world bounds, responsive controls and modal overlays, English/Russian localization parity, offline/privacy policy, Android debug APK export, packaged APK manifest audit and artifact upload. The added UI regression verifies that Android Back on the title screen does not enter gameplay, set pause state or open an overlay. Artifact `15731686465`, size 28,113,729 bytes, archive digest `sha256:3b896a1333ca673922902323e4f0c1151c5166c1fb682f5fbb2083618c2a39df`, expires 10 December 2026. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the single comprehensive physical acceptance at 24:00 IST.


## Title-screen save preservation hardening — 3 December 2026

Source review identified that application-pause and window-close lifecycle notifications could invoke the save routine while the title screen was active. Because the in-memory player/gameplay objects still existed, this could replace an existing journey save with title-screen state. The save routine now returns unless a journey is active; new-journey startup activates gameplay before writing the initial save. The UI regression harness seeds a distinct existing save, simulates application pause on the title screen, and asserts byte-for-byte preservation, then verifies that starting a new journey persists its initial state. Runtime commit `7eff471450441ea8db7f7f0923ff504aac9a550d`; test commit `3e714fef4cede2bdc6201dd3b9eeb4e998711378`. Fresh Android workflow validation is pending; no pass is claimed. PR #8 remains open and unmerged pending CI and the scheduled 24:00 IST physical acceptance.


## Paused-overlay joystick input isolation — 3 December 2026

Follow-up mobile-input review found that the joystick's global input callback relied on visibility and the main controller's direction guard; an input pointer could still be acquired while an inventory/journal modal was active. The joystick now explicitly rejects input while the SceneTree is paused and clears touch/mouse pointer state and its visual offset. Regression coverage injects touch and mouse input while the inventory overlay is paused and asserts no pointer remains active and the knob stays centered. Runtime commit `a505ecb69be475cd4f3691ccd6f6aacbae5eb54c`; test commit `196cf3c1212f1b6363756f642d6d8e1b5cc01b5c`. Fresh CI validation is pending. PR #8 remains open and unmerged pending full CI and 24:00 IST physical acceptance.


## Run #141 — title-screen save preservation and paused-overlay joystick isolation passed — 3 December 2026

Run #141 (`47126837232`) completed successfully on code/test commit `196cf3c1212f1b6363756f642d6d8e1b5cc01b5c`. All 17 substantive workflow stages passed, including Godot import/startup, save recovery and legacy compatibility, gameplay-state validation and bounds, responsive controls/modal overlays, English/Russian localization parity, offline/privacy policy, Android debug APK export, packaged APK manifest audit and artifact upload. The UI regression validates that title-screen application pause preserves an existing save byte-for-byte, that a new journey writes its initial state, and that touch/mouse joystick pointer state is rejected/cleared while an overlay pauses gameplay. Run #140 (`47126636099`) was cancelled by the newer run and is not a failure. Artifact `15733061048`, 28,115,098 bytes, archive digest `sha256:f580b724417b94ae057fe6fa1a4cd3d7208663096a1cdf9395ecec4bdd0041ec`, expires 10 December 2026. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the single comprehensive physical acceptance at 24:00 IST.


## Run #142 — title-screen idle-save preservation passed — 3 December 2026

Run #142 (`47127856634`) completed successfully on test commit `6694005a0966943b7b4d17848cd31cd038a09bd9`. All 17 substantive workflow stages passed, including the full save/gameplay/UI/localization/offline-policy regression suite, Android debug APK export and packaged manifest audit. The added test simulates 30 seconds of title-screen idle processing followed by an explicit save request and confirms the existing journey save remains byte-for-byte unchanged. This complements the Run #141 application-pause preservation and initial-new-journey persistence checks. Artifact `15733611821`, size 28,115,318 bytes, archive digest `sha256:136c8d09e9846c5bec63f5f39fdf3204037481bdfa68dccd1262bffdd4c7bd68`, expires 10 December 2026. This remains a debug validation APK, not a production-signed release.


## Run #143 — settings regression exposed a localized control-layout defect — 3 December 2026

Run #143 (`47128623601`) failed at the main UI test stage. Import/startup, save recovery and gameplay-state validation passed. The failure was specifically the right-side joystick horizontal-clearance assertions for the interaction and ration controls after the test selected Russian locale. The longer localized button labels expanded the controls beyond the assumed fixed horizontal gap; this is a genuine UI layout defect, not a settings persistence failure. Subsequent localization, offline-policy, APK export and manifest stages were skipped because the UI stage failed. No APK artifact was produced.

Corrective implementation: right-side control-column X position is now calculated from the maximum measured width of the attack, interaction and ration controls, leaving an 18 px gap before the joystick. Added explicit rectangle-intersection assertions for all three controls against the joystick hit area. Commits: runtime `681100c0c7d9ed997719e429850991b11c715414`; test `552a560ac3d84ac9afe0a77b72637c2c331b19f4`. Fresh CI validation is pending; no pass is claimed for this correction yet.


## Localized control sizing follow-up — 3 December 2026

The first Run #143 correction used the current button rectangle width, which did not explicitly guarantee that a translated label's combined minimum width was represented in the layout calculation. The implementation was strengthened: each right-side action button now sizes itself to the maximum of its configured minimum and `get_combined_minimum_size().x`; the control column is positioned using the widest measured button and retains an 18 px clearance from the right-side joystick. Regression assertions now verify non-intersection, label-fit sizing, and viewport boundaries in both English and Russian. Runtime commit `d6830cb6eb08f532677e33400a38d4810333d8ca`; test commit `19aeec6301d885f38195e55fa8aa74abd13dc454`.

Fresh full workflow Run #148 (`47130244055`) was automatically created by the source push on the updated test commit. At documentation update time it was in progress during Android SDK setup; no result or artifact is claimed yet. The run includes settings fallback/persistence, both-locale right-side control geometry, save/gameplay/UI/localization/offline checks, Android export and manifest audit. PR #8 remains open and unmerged pending completed CI and the scheduled 24:00 IST physical acceptance.


## Run #148 harness correction and HUD layout regression — 3 December 2026

Run #148 (`47130244055`) validated project import/startup, save recovery and gameplay-state checks, then failed during UI-test script parsing because a helper on the `SceneTree` test runner called `get_viewport()` (a `Node` method). This was a test-harness API error introduced by the new viewport-boundary assertion; it was not a game runtime failure. The helper now resolves the viewport through `get_root().get_viewport()` in commit `eb6b273dbd279489bd352d94c4920a41db409b4a`.

A separate HUD source review found the Pause button sharing the same right-side area as progress/objective information. The Pause control is now positioned beside the language control on the left, and the objective panel is shifted down to maintain an 8 px vertical gap below progress. Added regression assertions for non-overlap among language, Pause, progress and objective controls, plus Pause viewport containment. Runtime commit `6d04b0f64f14f804b86ee0262891b11fc30debef`; test commit `64de86b004b13f878d4e373c0c9c1edcfefb740c`.

Run #149 (`47130578042`) was cancelled by the newer source/test push during Android SDK setup; it is not a code failure. Run #150 was superseded/cancelled by the subsequent test-harness correction. Fresh Run #151 (`47130637914`) is now in progress on the corrected test commit `eb6b273dbd279489bd352d94c4920a41db409b4a`. At last check, checkout and Java setup passed and Android SDK setup was in progress. No full pass or APK artifact is claimed yet.


## Run #151 — localized control and HUD regressions passed; Android debug artifact produced — 3 December 2026

Run #151 (`47130637914`) completed successfully on source/test commit `eb6b273dbd279489bd352d94c4920a41db409b4a`. All 17 substantive workflow stages passed: Android toolchain setup, Godot import/startup, save recovery/legacy compatibility, gameplay-state validation, responsive controls/modal UI, settings fallback and persistence, English/Russian layout and localization parity, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload.

The UI suite now verifies that right-side localized attack/interaction/ration controls are sized to their combined minimum width, do not intersect the joystick hit area, and remain inside viewport boundaries in both supported locales. It also verifies non-overlap between HUD language, Pause, progress and objective controls. Runtime changes: `d6830cb6eb08f532677e33400a38d4810333d8ca`, `6d04b0f64f14f804b86ee0262891b11fc30debef`; tests: `19aeec6301d885f38195e55fa8aa74abd13dc454`, `64de86b004b13f878d4e373c0c9c1edcfefb740c`, and SceneTree viewport helper correction `eb6b273dbd279489bd352d94c4920a41db409b4a`.

Artifact `15733624167` (`eternia-gate0-debug-apk`), size 28,118,018 bytes, archive digest `sha256:e41356e172919d28bd2b70a69e18ad12c641b67c31685000b30a6b3b7a1a9d4c`; expires 10 December 2026. The packaged APK manifest audit passed: application ID `com.eternia.game` and label `ETERNIA` verified, `android.permission.INTERNET` absent. This is a debug validation APK, not a production-signed release. PR #8 remains open and unmerged pending the 24:00 IST comprehensive physical acceptance and final release gates.



## Run #154 — backup-rotation I/O failure cleanup passed — 3 December 2026

Run #154 (`47134881010`) completed successfully on current PR source/test commit `fb5eabae955b4ae671fa5c6568b73c3a7f7ef9af`. All 17 substantive Android workflow stages passed: toolchain setup, Godot import/startup, save recovery and legacy compatibility, gameplay-state validation, responsive/modal UI, English/Russian localization parity, offline/privacy policy, Android debug APK export, packaged manifest audit and artifact upload.

The save-manager follow-up closes a staged-file cleanup gap on backup-copy, staged-backup validation, backup-removal and backup-finalization failure paths. The new deterministic I/O-failure regression verified that an unreplaceable backup destination causes the save to fail safely, leaves the primary save byte-for-byte unchanged, and removes both staged primary and staged backup files. Existing backup recovery coverage continued to pass.

Artifact: `15739956887` (`eternia-gate0-debug-apk`), 28,118,951 bytes; archive digest `sha256:db8765901d2f753c5ba86ac9303e0afb83a23ec0fd0dc6e37dc81f14c1df2dc5`; expires 10 December 2026. The packaged manifest audit passed with application ID `com.eternia.game`, application label `ETERNIA`, and no `android.permission.INTERNET`. This remains a debug validation APK, not a production-signed release.

Runtime commit: `8a094ad61505889dcca8e822eb157a3d15a34355`. Test commits: `1a85cac480371fc20db0b3e2cb3fbfc2170e29a9` and `fb5eabae955b4ae671fa5c6568b73c3a7f7ef9af`. PR #8 remains open and unmerged pending the single 24:00 IST physical acceptance and remaining release gates.



## Run #156 — icon/export and offline manifest verification — 3 December 2026

Run #156 (`47135539516`) passed all 17 substantive Android workflow stages on `ca9f9a96228f281f2f1baea1ec842f30e3fd8969`. The offline/privacy policy regression verified that the original bundled vector icon exists and is registered in the project configuration. Godot imported the asset and generated Android launcher icon resources during APK export. The post-export manifest audit passed with package `com.eternia.game`, label `ETERNIA`, and no `android.permission.INTERNET` declaration.

Artifact `15738864080`, 28,358,936 bytes; archive digest `sha256:904f59287d7ab36982cf7ee9eb03aca431794895b73a532061687d9bdd4f73a8`; expires 10 December 2026. This is a debug validation APK and does not establish production signing or final store icon approval.


## Run #157 — packaged launcher-icon resource verification — 3 December 2026

The Android post-export manifest audit was strengthened to require an `application-icon` resource in `aapt dump badging` output, in addition to verifying package identity, application label and absence of `android.permission.INTERNET`. Run #157 (`47136612138`) passed all 17 substantive workflow stages on `7db1c9bb7ce3816170a7068fe7d337fbf7b661a6`, including the new packaged-icon assertion. Artifact `15738773526` has SHA-256 `ad45bd9ee10ca75d551472ad02dcb6f6cac5f823ef4743b8675319d9418d4ca0` and expires 10 December 2026. This verifies presence of an exported launcher-icon resource; it does not establish final visual/brand approval or production signing. Final merged-source, dependency and store-disclosure review remain open.


## Android exported launcher manifest verification — 3 December 2026

Run #158 identified that `aapt dump badging` does not emit a `launchable-activity:` line for this Godot export, despite the packaged manifest containing a launcher `activity-alias`. The initial assertion was therefore replaced with direct `aapt dump xmltree` inspection. Run #159 (`47138584203`) passed all 17 substantive workflow stages and confirmed the alias has `android:exported=true`, targets `com.godot.game.GodotApp`, and carries both `android.intent.action.MAIN` and `android.intent.category.LAUNCHER`. The same APK audit verified package identity, app label, launcher icon resource and no INTERNET permission. APK SHA-256: `9505e7bf3e31763db126bd8466e9ef92ce8cd0687cc5f70761270f4a57546648`; artifact ID `15744510072`; archive digest `1d8a47a56dca7b67ef73af02bbf0c2f730adafda286a0609c4c9dee8fb7bdb5e`.

Run #160 (`47139101286`) adds a stricter structural assertion for the exported alias flag, target activity and both launch intents. Its result is pending; no validation claim is made until completion. PR #8 remains unmerged pending CI and physical acceptance.


## Run #160 — exported launcher alias verification passed — 3 December 2026

Run #160 (`47139101286`) passed all 17 substantive Android workflow stages on commit `a43004be58b54a37adf8e2484b8cc6b5b2bbb9d5`. The APK audit confirms the Godot launcher `activity-alias` has `android:exported=true`, targets `com.godot.game.GodotApp`, and includes both MAIN and LAUNCHER intents. Package identity, application label, packaged icon resource and no-INTERNET-permission policy also passed. Save, gameplay, UI, localization and offline/privacy regression suites passed; debug APK export and artifact upload completed.

APK SHA-256: `6c573a7612eccc6e8bb12efd4eb631ae705dd41c11b96e01dcaed4e2241780ab`; artifact ID `15742960692`; archive SHA-256 `866e143044b30ae5ada93abea3f81f29fb49af22f896576f102020d6dd1b144a`; expires 10 December 2026. This validates the debug APK packaging only; production signing and final release review remain outstanding.

## Run #164 validation evidence — 3 December 2026

Run #164 (`47141494133`) passed all 17 substantive Android workflow stages on PR #8 head `7ab47905f43c53a6b93261a79b7ab6f4c356acbe`. The save recovery, gameplay-state validation/world-bounds, responsive controls/modal overlays, localization and offline/privacy suites passed. Android APK export and packaged manifest audit also passed.

The exported manifest audit verified package `com.eternia.game`, application label `ETERNIA`, a launcher icon resource, an exported `activity-alias` targeting `com.godot.game.GodotApp` with MAIN and LAUNCHER intents, and no `android.permission.INTERNET`. The Android application remains offline-only at the manifest permission boundary.

The latest pause isolation correction keeps the root controller in `PROCESS_MODE_ALWAYS` for navigation while assigning the player node `PROCESS_MODE_PAUSABLE`. Automated UI coverage passed, including the regression for player process mode and world-boundary movement. This is automated evidence only; physical lifecycle, input and device compatibility acceptance remains scheduled for 24:00 IST. The generated artifact is a debug validation APK, not a production-signed release. No production security sign-off is implied by this run.

## Gameplay save payload validation hardening — Run #166 passed — 3 December 2026

The save manager now validates non-empty gameplay payloads before any staging or backup rotation. The gameplay schema version must be a finite integer in the supported range 2–4. A recursive JSON-safety guard rejects non-finite floating-point values, non-string dictionary keys and Variant types that JSON cannot safely represent. Rejected writes cannot mutate either existing save file.

Run #166 (`47145676411`) passed all 17 substantive Android workflow stages on source/test commit `95e284eb19e7e64b1436bf4b007cf80ae8772ec3`. The save-manager suite passed new cases for string, fractional and unsupported future schema versions and nested NaN, including byte-for-byte primary preservation and no staged temporary files. The same run passed project import/startup, gameplay-state validation, responsive/modal UI, localization, offline/privacy, Android export and packaged manifest audit.

Artifact `15747200784`, 28,361,433 bytes; archive digest `sha256:9d901a31e804af950526f58d007f69ad6a0a45c1a566d856ef7e62b41dca0ad9`; expires 10 December 2026. Manifest checks confirmed `com.eternia.game`, label `ETERNIA`, exported Godot launcher alias with MAIN/LAUNCHER intents, packaged icon resource and no INTERNET permission. This remains a debug validation APK, not a production-signed release. Empty gameplay dictionaries remain accepted for legacy/default call compatibility. This targeted result is not a production security certification.

## Follow-up: gameplay-schema-aware backup recovery — pending Run #168 — 3 December 2026

The same gameplay-state validator is now applied when reading save envelopes. A primary envelope with an unsupported or malformed gameplay schema is rejected, allowing the loader to recover from a valid backup rather than accepting the envelope and allowing gameplay initialization to reset to a new journey. A regression fixture writes a valid backup and an otherwise structurally valid primary with unsupported gameplay schema version 99, then asserts recovery of the backup's player position. Source commit `7a2cea3797376d5dd719075c4fe92a381dae0219`; test commit `e7dd87ff42d216245ae3b7157ebd0ae0ed6c6ef1`. Run #168 (`47146184462`) is in progress; this change remains unvalidated until that run completes.


## Save recovery and failed primary replacement — 3 December 2026

Run #168 (`47146184462`) passed all 17 substantive Android workflow stages. The save-manager regression verifies that a primary envelope with a structurally valid outer schema but unsupported gameplay-state schema is rejected, allowing a valid backup to recover. The APK manifest audit verified package `com.eternia.game`, label `ETERNIA`, exported launcher alias with MAIN/LAUNCHER intents, packaged launcher icon resource, and absence of `android.permission.INTERNET`. Artifact `15747955436` is a debug validation APK, not a production-signed release.

A further durability edge case is under validation: if the final primary-file rename fails after staging, the save manager now removes the staged `.tmp` file and leaves the destination untouched. The regression injects a directory at the primary destination, confirms failed replacement and temp cleanup, then restores and byte-compares the original save. Runtime commit `58c3be36619e07469c63a555aee320c1eccd6f36`; tests `39cd381632196446a3fb78094c6467a7d54a362d`, `93a8cdc5bb6b11d332ca1ac7dfc43bb5e35d27ef`, `4702c742dcd4bb950bde741473a2e303482ffd37`. Run #172 (`47153088243`) is pending; do not count this control as validated until that workflow succeeds.


## Save finalization and compact landscape UI controls — 3 December 2026

Run #172 (`47153088243`) passed all 17 substantive workflow stages. The new save-manager test forces primary replacement failure, confirms the staged temporary file is removed and the destination blocker remains intact, then restores the original primary and verifies byte-for-byte preservation. Artifact `15750960785`, size 28,362,696 bytes; archive SHA-256 `04745009bf46123d22ec3007d1bb8d5502c302b50dde8bdc7ff069131d7e1d14`; expires 10 December 2026. This is a debug validation APK, not a production-signed release.

Compact landscape UI review identified a potential overlap between the left joystick and inventory utility button on a 915×412 viewport, plus a title-menu control that could fall below the viewport. Runtime commit `3a0c7e88a225c4ab689cf6d39cd42714610b0f48` adjusts the title-menu stack to available height and moves utility controls away from the joystick. Test commit `4a0679fb4292eb24cc119f43a7c219e6085e18e6` adds a 915×412 layout regression for both joystick sides and title-menu visibility. Run #174 (`47153735964`) is pending; these layout changes remain unvalidated until the full workflow succeeds.


## Compact landscape layout regression — test harness correction — 3 December 2026

Run #174 (`47153735964`) failed during GDScript parsing in the new responsive UI test because the root viewport size type was ambiguous. The failure occurred before compact-layout assertions ran and does not establish a runtime layout failure. The test now explicitly declares `Vector2i` for the saved viewport dimensions (commit `257bdb2cfc2ef12ba9bb52bac3f13b489533ca51`). Run #175 (`47154033879`) is the fresh validation; compact-layout changes remain unvalidated until it passes.


## Run #175 — compact landscape UI regression passed — 3 December 2026

Run #175 (`47154033879`) passed all 17 substantive Android workflow stages on test commit `257bdb2cfc2ef12ba9bb52bac3f13b489533ca51`. The responsive UI test exercised the 915×412 compact landscape fixture, verified title-menu control viewport containment, and checked that top utility controls do not intersect either joystick placement. Artifact `15751331161`, 28,364,407 bytes; archive SHA-256 `a588c8b1816983d2a2cd35b2bf5d5d050ed361e3be8a103d624d74c3f7af695f`. Debug validation APK only; not production-signed.


## Compact viewport fixture precision — 3 December 2026

The responsive UI regression has been strengthened to assert the test viewport reports exactly 915×412 after resizing, verify title-menu controls do not overlap one another, and check that right-side utility controls remain inside the viewport. Test commit `5ea15a13905394238b4b4cc3530d671ed0a7a04f`; fresh workflow Run #176 (`47154491771`) is pending.


## Compact viewport test fixture correction — 3 December 2026

Run #176 (`47154491771`) failed the exact 915×412 viewport assertion because setting the root `Viewport.size` did not resize the headless root window. This means Run #175's compact-layout assertions ran at the default viewport and must not be represented as phone-size validation. The test now resizes the root `Window.size` directly and asserts the visible viewport dimensions. Test commit `5cd33c8b1f8651d2014e010c588147f6ab7953e4`; Run #177 (`47154938210`) is pending. The compact-phone layout remains unvalidated until that run passes.


## Headless viewport fixture — isolated SubViewport correction — 3 December 2026

Run #177 (`47154938210`) showed that root `Window.size` changes also do not alter the root viewport in the headless runner. The test now creates a separate `SubViewport` explicitly sized to 915×412 and attaches a separate main-scene instance for geometry assertions. This is a test-environment correction; no runtime failure has been observed. Test commit `51abafdd9addc3c16ae2347f9759d04e6244136a`; fresh workflow validation is pending.


## Run #178 — compact landscape viewport and full Android gate passed — 3 December 2026

Run #178 (`47155322805`) passed all 17 substantive workflow stages on test commit `51abafdd9addc3c16ae2347f9759d04e6244136a`. The UI regression uses an isolated `SubViewport` and asserts exact visible dimensions of 915×412; title-menu controls remain within bounds and do not overlap, and utility controls are contained and do not intersect either joystick placement. This replaces the ineffective root Viewport/Window resize attempts in Runs #176/#177.

The full workflow also passed save recovery/legacy compatibility, gameplay validation, modal UI, English/Russian localization, offline/privacy policy, Android debug export and manifest audit. The packaged APK verified `com.eternia.game`, `ETERNIA`, exported Godot launcher alias, MAIN/LAUNCHER intents, icon resource and no `android.permission.INTERNET`.

Artifact `15749858757`, 28,364,870 bytes; archive SHA-256 `2ba5169c3b058507cad1f29b2a3e7b94e94d2ef6d22b73e35377c35526d31bae`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Localized control sizing on compact landscape screens — 3 December 2026

Run #178 (`47155322805`) passed the exact 915×412 SubViewport layout regression. A further review extends label-fit coverage to both English and Russian and both joystick placements. Runtime commit `a1627883bea07bcf7dc9eef09c2c3d6db6304803` measures localized minimum widths for title, utility and action controls; test commit `2268a44d97fbf09d0ba6cb1cefb6f4df782ee09d` verifies label fit, viewport containment and non-overlap. Run #180 (`47156039222`) is pending; localized sizing remains unvalidated until it passes.


## Privacy policy documentation readiness — 3 December 2026

A bilingual engineering draft is available at `docs/PRIVACY-POLICY-DRAFT.md`. It documents current local gameplay/preferences data, offline operation, no app accounts, cloud sync, advertising or analytics, user deletion controls and save-integrity safeguards. It references the Run #178 debug artifact's manifest result and requires a repeat audit on the production APK. Legal publisher identity, privacy contact, jurisdiction-specific review, audience/age rating and effective date remain owner-controlled; the draft is explicitly not publication-ready.


## Run #180 — localized compact controls and full Android gate passed — 3 December 2026

Run #180 (`47156039222`) passed all 17 substantive workflow stages on test commit `2268a44d97fbf09d0ba6cb1cefb6f4df782ee09d`. The 915×412 SubViewport UI regression passed in both English and Russian with both joystick placements. Title, utility and action controls fit localized labels, remain within viewport bounds and do not intersect joystick hit areas. Save recovery, gameplay validation, responsive/modal UI, localization, offline/privacy, Android debug export and manifest audit also passed.

Artifact `15751677609`, 28,365,928 bytes; archive SHA-256 `389f094c4cad027c3eba21149b2c9490f1de6dac088c6976c24043b1adc4a723`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Consolidated physical acceptance checklist — 3 December 2026

Prepared `docs/PHYSICAL-ACCEPTANCE-CHECKLIST.md` for the single 24:00 IST owner session. The 52 checks cover regional world presentation, localized guide/dialogue, progression/combat/economy, save continuity/recovery, mobile lifecycle/accessibility, compact localized UI and offline/release sanity. It distinguishes automated CI evidence from owner-run physical acceptance. PR #8 remains open/unmerged until acceptance and fresh CI pass.


## Immediate clamp of restored player coordinates — 3 December 2026

The player controller now exposes a shared world-boundary clamp method, and Continue Journey invokes it immediately after restoring saved coordinates. This prevents a finite but out-of-world coordinate in a local save from positioning the player outside the playable area even for the first resumed frame. Runtime commits `a42f0eb7b5da5937b05e3cedb66f63e286afefc1` and `6e5b0150debb06585b3d81dac0ae60426a5d3578`; regression commit `a7b5b925eb230eb70579d2f8a3367e2a2e444893`. Run #184 (`47157146617`) is pending; no pass is claimed yet.


## Run #184 — saved-position boundary enforcement and full Android gate passed — 3 December 2026

Run #184 (`47157146617`) passed all 17 substantive workflow stages on test commit `a7b5b925eb230eb70579d2f8a3367e2a2e444893`. The new Continue Journey regression confirms that a finite but out-of-world saved coordinate is clamped immediately to the playable bounds before gameplay resumes. Save recovery, gameplay validation, compact/localized UI, localization, offline/privacy, Android debug export and manifest audit all passed.

Artifact `15750979019`, 28,366,285 bytes; archive SHA-256 `a1ee1818423fad3b04f45128f11867dee9fef524c3c23b97162d3505a71773c1`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Save failure user feedback and retry-safe pause flow — 3 December 2026

The main scene now propagates the save manager's boolean result. If the automatic pause save or Save & Return fails, the pause panel displays a localized retry message and leaves the active journey paused/open rather than silently returning to the title screen. English/Russian `save_failed` keys were added. A deterministic UI test blocks the primary save destination, checks the error state and journey preservation, restores the original primary, then retries successfully. Runtime commit `5173e7256bb56b6a58883994746758e54f423c42`; test commit `63c81180214e501f07bba746aedc9ae537b17050`; locale commits `2d8f37c35d39376100a43eb5ce8756f1b1751ab3` and `ebcb7a4471cb7f43c6ea36760d5de3d8de98a825`. Run #188 (`47157636000`) is pending.


## RuStore listing metadata preparation — 3 December 2026

Created `docs/RUSTORE-METADATA-DRAFT.md` with English and Russian short/full descriptions, factual feature bullets and an owner-controlled submission checklist. It does not invent publisher identity, support contact, package/version confirmation, age rating, content-rights declarations or signing details. The privacy-policy URL remains blocked on legal approval and publication of the bilingual privacy-policy draft. Store taxonomy and character limits must be checked against current RuStore requirements before submission.


## Run #188 — retry-safe save failure UX and full Android gate passed — 3 December 2026

Run #188 (`47157636000`) passed all 17 substantive workflow stages on test commit `ebcb7a4471cb7f43c6ea36760d5de3d8de98a825`. The deterministic failure-injection UI test confirmed that a failed pause save/Save & Return displays a localized retry message and leaves the active journey paused/open; after restoring the original primary save byte-for-byte, a successful retry returns to title with a recoverable save. English/Russian localization checks passed.

Artifact `15752305997`, 28,368,066 bytes; archive SHA-256 `d97a1c0d1e9ea9c5ca88830a423dcef6faf353e1c8ae0b7ffa5f92353b371096`; expires 10 December 2026. Offline policy and packaged manifest audit passed; no INTERNET permission.


## Active-play save failure feedback — 3 December 2026

Save failures are now surfaced consistently: during active play the HUD notice displays the localized retry message; while paused the pause title displays it and Save & Return leaves the journey open. Runtime commit `c495c3b1ad179ff2f7363000f87d517b48c31485`; regression commit `77a4de3170112cb141bcf48c9aee21454da9f5b1`. Run #190 (`47158207436`) is queued; automated validation pending.


## Run #190 — active-play and pause save failure feedback passed — 3 December 2026

Run #190 (`47158207436`) passed all 17 substantive workflow stages on test commit `77a4de3170112cb141bcf48c9aee21454da9f5b1`. The regression injected a blocked save destination during active play and verified a localized HUD notice, then verified pause failure feedback, Save & Return remaining paused/open, byte-for-byte restoration of the original primary save, and a successful retry. Save recovery, gameplay, compact/localized UI, localization, offline/privacy, Android export and manifest audit all passed.

Artifact `15751078981`, 28,368,595 bytes; archive SHA-256 `e37f10981b99922ebfdf9ae4ade0385021a7bc9a37c86c2f0d5698035a273afa`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Clear stale save failure notice after successful retry — 3 December 2026

A successful save now clears the active-play HUD's previous localized save-failure notice. Runtime commit `96cf20a482fd76fb3e25d6f0c3ac2c5f48e4f752`; regression commit `3d7a303982e247195f67a00d14f49e5e2737e239`. Run #191 was cancelled by a newer commit under concurrency and is not a code failure; Run #192 (`47158899537`) validates the successful-retry notice reset.


## RuStore submission requirements review — 3 December 2026

Current official RuStore publishing guidance has been checked and recorded in `docs/RUSTORE-METADATA-DRAFT.md`: app-name/description limits, optional search tags, 512×512 PNG/JPG icon, minimum phone screenshot count, optional tablet screenshot requirements, digital signing and update signature/package continuity, version progression, developer contact and data-safety/sensitive-permission declarations. Age rating and game content labels remain owner-controlled. Recheck the Console at submission because platform requirements can change.


## Run #192 — stale save-error reset and full Android gate passed — 3 December 2026

Run #192 (`47158899537`) passed all 17 substantive workflow stages and both post-job cleanup steps on test commit `3d7a303982e247195f67a00d14f49e5e2737e239`. The test restored the blocked save destination, resumed gameplay, confirmed a successful save clears the stale localized HUD failure notice, then re-paused and completed Save & Return. Save recovery, gameplay, responsive/localized UI, localization, offline/privacy, Android export and manifest audit passed.

Artifact `15753166252`, 28,368,895 bytes; archive SHA-256 `a43afc4ee0432b8658adfc5ded270257a7b83a65d6e555a257259bd5af6c1faf`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Android SDK level manifest gate — 3 December 2026

Run #190's exported debug APK manifest reported minimum SDK 24 and target SDK 36. The Android workflow now asserts `sdkVersion:'24'` and `targetSdkVersion:'36'` in the exported APK's badging output. This prevents accidental minimum-SDK drift and records the compatibility level required by the store listing. Workflow change commit `2d146bb5834bead81a7e6c3d71b34e612c97fb6e`; fresh full Run #193 pending.


## Run #193 — Android SDK levels enforced in exported manifest — 3 December 2026

Run #193 (`47159457173`) passed all 17 substantive workflow stages and cleanup. The new manifest audit explicitly asserted minimum SDK 24 and target SDK 36 in addition to package identity, launcher alias, icon and no-INTERNET policy. This confirms the minimum Android version surfaced to RuStore and guards against template drift.

Artifact `15752024454`, 28,368,889 bytes; archive SHA-256 `58aef4a6b6a1bdefdac74ae0582ca57a7ffa59b82ed0310aa1cc1f7c584859e7`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Android 16 large-screen landscape compatibility — 3 December 2026

Source review identified that Android 16 may ignore orientation restrictions for target-36 apps on large screens unless the app is classified as a game. Godot 4.7.2 exposes `package/app_category`; ETERNIA now explicitly sets `package/app_category=2` (APP_CATEGORY_GAME). The workflow asserts the exported manifest contains Android `appCategory=game`, `isGame=true` and landscape `screenOrientation`. Run #196 (`47160600784`) is validating these assertions. This protects the landscape-only design on supported large-screen Android devices.


## Run #196 — Android game category and landscape manifest verified — 3 December 2026

Run #196 (`47160600784`) passed all 17 substantive workflow stages and cleanup. The packaged APK manifest confirms Android `appCategory=game`, `isGame=true`, and landscape `screenOrientation`, plus minimum SDK 24, target SDK 36, package/launcher/icon identity and no INTERNET permission. This implements the Android 16 large-screen game exception for the landscape-only app.

Artifact `15754420295`, 28,368,950 bytes; archive SHA-256 `15634906f2f394a2bfe28b795c678017def355d95a7c767dd9230372eada0724`; expires 10 December 2026. Debug validation APK only; not production-signed.


## Run #200 — save recovery repair and Android manifest audit passed — 3 December 2026

Run #200 (`47162593317`) passed all 17 substantive stages and cleanup. Save tests now prove absent-primary recovery, corrupt-primary recovery, safe repair from a valid backup, preservation of that backup, and fail-closed behaviour when no valid backup exists. The APK manifest audit again verified package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, Android game classification, landscape orientation, launcher alias/icon and no INTERNET permission.

Artifact `15754723039`, 28,369,544 bytes; archive SHA-256 `8b956b0ed5dbf6971edd3b8ddd2188db7845b0dcf5a77593805bec8e6e35be85`; APK SHA-256 `e92d592dfc5225316abbbba4c58906ec8951d22f84e41fb1b256691ddd6246ba`. Debug validation APK only; not production-signed.


## Run #205 — semantic gameplay-save validation and full Android gate passed — 3 December 2026

Run #205 (`47164252764`) passed all 17 substantive Android workflow stages and cleanup. Save validation now checks bounded integer progression/health/quest/equipment values, inventory dictionary/counts, enemy array/dictionary/health/alive fields and saved enemy coordinate bounds. Malformed region-index types are rejected before conversion. A structurally valid envelope with semantically invalid gameplay state is rejected and a valid backup is recovered. Rejected writes preserve the existing primary bytes.

Android manifest checks passed: package `com.eternia.game`, label `ETERNIA`, min SDK 24, target SDK 36, game category, `isGame=true`, landscape, launcher alias/icon and no INTERNET permission.

Artifact `15756205407`, 28,371,985 bytes; archive SHA-256 `3a1acdad5d7b90bd8b959a032000da2d2298e00d51f1f1dd156539aeb8898213`; APK SHA-256 `6d70e2080f75bba184318bee1168268953b75a26523609e8152f26b19975a9cb`. Debug validation APK only; not production-signed.


## Run #208 — expanded semantic save recovery and progression invariants passed — 3 December 2026

Run #208 (`47165434939`) passed all 17 substantive workflow stages and cleanup. Regression coverage verifies valid-backup fallback for malformed inventory shape, non-boolean enemy alive state, region-inconsistent enemy health, out-of-bounds enemy coordinates and inconsistent level/XP threshold. Save writes reject progression values where the threshold does not match the level formula or XP is not below the threshold, preserving the existing primary bytes. Full gameplay, save, UI, localization, offline/privacy and Android export/manifest checks passed.

Artifact `15755422169`, 28,373,147 bytes; archive SHA-256 `23612da27c09a178ff95609ed7c9379394ef1004ed93af86f598c92fb3dbf09e`. Debug validation APK only; not production-signed.


## Run #210 — enemy health/alive consistency and full Android gate passed — 3 December 2026

Run #210 (`47166264570`) passed all 17 substantive Android workflow stages and cleanup. Enemy save records are now required to keep `health > 0` consistent with `alive=true`; contradictory states are rejected on write and on primary-save load, allowing recovery of a valid backup. Regression tests verify byte-for-byte preservation of the primary on rejected writes and backup fallback on malformed primary records.

All previous save/gameplay/UI/localization/offline/privacy and Android manifest checks passed. Manifest confirms `com.eternia.game`, `ETERNIA`, min SDK 24, target SDK 36, game category, `isGame=true`, landscape orientation, launcher alias/icon and no INTERNET permission.

Artifact `15756586821`, 28,373,436 bytes; archive SHA-256 `6b7aaea350983453f389c8dbbf80ea98a066ab418c2ef966ecc5849257025997`; APK SHA-256 `1f023c862b99fcd38b929443e94c349487d257d2250eee91d3b768226c17b5f7`. Debug validation APK only; not production-signed.


## 15. Latest candidate evidence and remaining security boundary — 4 December 2026

Run #336 (`47296274743`) passed all 19 substantive Android Gate 0 stages on exact source SHA `64fb20bafda6e34035451dee3e71b74d99344917`. The workflow re-ran the offline/privacy runtime policy scan and inspected the exported Android APK manifest; package identity, label, minimum SDK 24, target SDK 36, landscape/game classification and launcher resources passed, and the APK did not declare `android.permission.INTERNET`. Artifact `15822295660` is a debug validation APK, not a production-signed release. Archive SHA-256: `c895fe62207bac47fe78add117c8e8caef4157779f2a825c634d48869842be19`.

The offline policy test recursively scans every GDScript file under `project/scripts` for network, process-execution, Java bridge and tracking/advertising API markers. The post-export manifest check independently verifies the actual packaged permission list. These controls reduce accidental integration risk but are not a formal penetration test, dependency provenance audit or legal privacy opinion. Before publication, repeat the manifest/permission audit on the final production-signed APK and review the complete exported dependency/resource inventory. Local save files remain unencrypted and unauthenticated by design; do not store secrets in them.

The source review also identified a useful localization regression gap: fallback behaviour for unsupported locale identifiers and missing translation keys was implemented but not directly asserted. Additional tests are being added for those behaviours and both directions of locale toggling; these tests are not validated until a fresh full Android workflow passes on their exact commit.


## CI supply-chain integrity hardening — 4 December 2026

A workflow review identified two avoidable supply-chain risks in the Android Gate 0 pipeline: GitHub Actions were referenced by mutable major-version tags, and the Godot editor/export-template archives were downloaded without validating their release digests.

The workflow now:
- Pins `actions/checkout` v7 to commit `3d3c42e5aac5ba805825da76410c181273ba90b1`.
- Pins `actions/setup-java` v6 to commit `d1374f8ac74474200d16ef8ecee22c7ae7a51880`.
- Pins `android-actions/setup-android` v4 to commit `be39fa834029ff78f1a44aa3bb0819b8fc2bd8fd`.
- Pins `actions/upload-artifact` v6 to commit `b7c566a772e6b6bfb58ed0dc250532a479d7789f`.
- Verifies the Godot 4.7.2 Linux x86_64 editor archive against the release API's SHA-256 digest `cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4` before extraction.
- Verifies the Godot 4.7.2 export-template archive against the release API's SHA-256 digest `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011` before extraction.

The hashes were taken from the official Godot GitHub release metadata for tag `4.7.2-stable`; action references resolve to immutable commit objects for their declared tags. This reduces mutable-tag and corrupted/replaced-download risk. It does not replace periodic action-version review, runner hardening, SBOM/provenance verification or independent release-signature validation. Full Android Gate 0 validation is pending on the exact workflow commit.
