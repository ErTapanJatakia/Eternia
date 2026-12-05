# ETERNIA v1 source review — world redraw and compact viewport

Date: 4 December 2026  
Repository: ErTapanJatakia/Eternia  
Branch: v1/regional-world-environments  
Review baseline: PR #8 head `daf51360e32dd4d485a7fd9cb68c36575c5788f7`

## Scope

Read-only source review of the compact world transform, player coordinate bounds, procedural regional rendering, change-driven redraw logic, and the related headless UI regression. No local build or device test was performed.

## Findings

### World coordinate model

- The complete world remains authored in canonical 1280×720 coordinates.
- `_world_viewport_scale()` uses the minimum of the viewport width and height ratios and returns one uniform scale, preserving the 16:9 world geometry.
- `_layout_world()` centers the scaled world and requests a redraw after viewport changes.
- The CanvasLayer HUD remains viewport-relative and is not intended to inherit the world transform.
- Player bounds remain canonical (X 28–1252; Y 155–692), so a compact viewport does not redefine the simulation boundary or make the eastern gate unreachable.

At 915×412, the expected fit scale is 412/720 (approximately 0.5722) with approximately 91.5 logical pixels of horizontal letterboxing on each side.

### Redraw invalidation paths

The reviewed source retains explicit redraw requests for:
- New journey initialization and Continue Journey restoration.
- Interaction, including regional transitions.
- Attacks, including enemy health/alive-state changes.
- Player defeat and enemy respawn.
- Enemy movement detected after `gameplay.update_world()`.
- Shard collection.
- Viewport/world-layout changes.

Player movement is drawn by the player child CanvasItem, which queues its own redraw when its direction is non-zero. HUD-only changes (health, inventory/equipment counts and notices) update their controls without requiring a procedural world redraw.

The change-driven redraw path snapshots enemy positions before the simulation update and compares them afterwards. An enemy-count change or a changed position requests a world redraw; unchanged positions do not. The corrective branch explicitly calls `queue_redraw()` when movement is detected.

### Regression coverage

The current UI test:
- Creates an isolated 915×412 SubViewport.
- Asserts exact uniform scale and centered letterbox offset.
- Verifies canonical player movement bounds.
- Checks unchanged and changed enemy-position detection.
- Requests a render frame for each of the five regional environments.
- Retains the English/Russian compact control and joystick-side overlap checks.

The Android workflow rejects polygon triangulation, script and parse errors emitted by the UI test.

## Validation boundary

This is a source review only. It does not establish that Godot parsed the latest source, that the five regions rendered without errors, that the Android APK exported, or that performance improved on hardware. Those claims require a new full Android workflow on the final candidate and the scheduled consolidated physical acceptance.

At the time of this review, PR #8 is open and unmerged. GitHub reported no workflow run or combined commit status for the reviewed PR head. Run #222 remains a failed earlier attempt on `24a7851`; it is not a validation run for this review baseline.

## Integration tracker

| Milestone | Description | Status |
|---:|---|---|
| 152 | Uniform aspect-preserving world fit and centered compact viewport | Implemented; CI pending |
| 153 | Change-driven world redraw with unchanged/changed enemy-position regression | Implemented; CI pending |
| 154 | Explicit redraw request in the enemy-movement branch | Implemented; CI pending |
| 155 | Review all world redraw invalidation paths and confirm HUD-only updates remain independent | Source review completed; automated validation pending |

## Next validation gate

Run the complete Android workflow against the latest PR head. Confirm Godot import/startup, save and gameplay tests, compact UI rendering across all five regions, localization, offline policy, Android export and manifest audit. Keep PR #8 unmerged until this gate and the single scheduled physical acceptance are complete.
