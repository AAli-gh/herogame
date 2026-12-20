# HeroGame

A 2D fantasy hero-and-castle defense game built with **Godot 4**, targeting **Android**.

## Current milestone: first playable prototype
The repository now includes a minimal playable battle slice:
- Landscape side-view battlefield.
- Direct hero movement (touch buttons and keyboard).
- Automatic hero attacks and autonomous unit combat.
- Enemy waves, summonable friendly minions and an energy economy.
- Castle health, defeat state and restart.

The current visuals are procedural placeholders. This is a gameplay prototype, not the finished art/UI build.

## Open in Godot
1. Install Godot 4.x.
2. Clone or download this repository.
3. In Godot Project Manager, choose **Import** and select the repository's `project.godot`.
4. Run the project (F6/F5; main scene is configured).

## Project structure
- `project.godot` — project and Android-oriented display configuration.
- `scenes/main.tscn` — battle scene.
- `scripts/main.gd` — battle controller and HUD.
- `scripts/actor.gd` — hero, minion and enemy behavior.
- `docs/PROJECT-BRIEF.md` — approved game direction.
- `docs/01-core-gameplay.md` — core gameplay specification.
- `docs/02-godot-architecture.md` — implementation architecture and prototype limits.

## Important
The prototype uses temporary tuning values and placeholder graphics. The first goal is to validate the combat loop on Android before expanding to the three hero classes, dedicated armies, campaign and survival modes.
