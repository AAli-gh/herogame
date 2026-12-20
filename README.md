# HeroGame

A 2D side-view fantasy castle-defense action strategy game.

## Project status

**Phase:** Game Design Document (GDD) foundation  
**Repository:** [AAli-gh/herogame](https://github.com/AAli-gh/herogame)  
**Design source:** The approved project brief supplied by the project owner.

## Core identity

The player directly controls exactly one selected hero (Archer, Wizard, or Knight) on a horizontal battlefield. The player's summoned army and the enemy army fight autonomously while the player actively moves, attacks, casts class-specific spells, and manages summons. The friendly castle is on the left; enemies enter from the right.

This is an active hero-and-army battle game, **not** a passive or conventional tower-defense game.

## Design rules

- Preserve approved core mechanics. New mechanics are proposals until explicitly approved.
- Keep Campaign and Survival as separate modes.
- All unlocked units of the selected hero's army remain available in the in-battle summon panel (ALL selection model).
- The three heroes share the same campaign and enemy army, but have distinct armies, spells, and progression.
- Do not add defensive towers or independent siege structures to the castle under the current castle model.
- Treat numeric values in the brief as prototype starting points, not final balance.

## Documentation

- [Core gameplay, controls, combat AI, and summon system](docs/01-core-gameplay.md)
- [Project brief and approved design baseline](docs/PROJECT-BRIEF.md)

## Current milestone

Turn the approved concept into a production-usable, engine-agnostic GDD. The first milestone specifies the battlefield combat loop, mobile controls/UI, autonomous unit behavior, and army summon management. Engine selection and implementation details remain explicit decisions rather than hidden assumptions.
