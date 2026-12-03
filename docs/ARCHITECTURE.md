# Architecture — Gate 0

## Runtime
- Engine: Godot 4.7.2 stable (pinned for reproducibility)
- Language: GDScript
- Renderer: Compatibility
- Platform: Android only
- Orientation: landscape
- Rendering: 2D scene graph; no 3D pipeline

## Offline-first boundary
The application has no backend and no runtime network dependency. Gate 0 must not request Android's INTERNET permission. Game state remains transient in this proof of concept; local persistence is a later milestone.

## Input
A small on-screen directional pad emits the same movement actions as keyboard input. Keyboard input exists only to simplify future editor-side validation; Android acceptance is touch-first.

## Localisation
Supported locale identifiers are `en-IN` and `ru-RU`. The system locale selects Russian when the device language is Russian; all other languages fall back to English (India). User-facing strings are centralised so future screens can use the same locale map.

## Future architecture constraints
Any future save data must remain local and versioned. No cloud account, remote database, analytics, advertising, multiplayer, or paid API may be introduced without a separate scope and cost review.
