# ETERNIA

**The Chronicles of a Living World**

ETERNIA is an original, offline-first, single-player 2D fantasy RPG for Android. The project is being developed with Godot and targets English (India) (`en-IN`) and Russian (Russia) (`ru-RU`).

> Current milestone: **Gate 0 — Android technical proof of concept**. This is not yet a complete game or a release candidate.

## Project principles

- Android-only; phones and tablets
- Offline single-player experience; no accounts, servers, multiplayer services, analytics, ads, or network dependency
- Zero-cost development and distribution tooling
- GitHub is the source of truth; GitVerse will be a downstream mirror
- Cloud-only development and builds; no local-machine build requirement
- Godot 4.7.2 stable, GDScript, 2D Compatibility renderer (initial pinned baseline)
- Locales: `en-IN` and `ru-RU`

## Gate 0 scope

1. Launch an Android APK successfully.
2. Render a simple 2D scene.
3. Move a placeholder character using touch controls.
4. Display English and Russian interface strings.
5. Support landscape phone and tablet layouts.
6. Run without network access and relaunch cleanly.

Combat, quests, inventory, persistence systems, large world content, final art, and multiplayer are explicitly outside Gate 0.

## Build

The repository will provide one manually triggered GitHub Actions workflow for cloud Android APK builds. No push-triggered or scheduled builds are planned. The APK is a debug/test artifact until release signing and store compliance are addressed.

See [`docs/GATE0.md`](docs/GATE0.md), [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md), and [`docs/BUILD-AND-TEST.md`](docs/BUILD-AND-TEST.md).

## Licensing

No open-source licence has been selected yet. Unless and until a licence is added, the source remains subject to the default copyright rules; public visibility does not grant reuse rights.
