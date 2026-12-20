# HeroGame — Approved Project Brief

> This document records the project owner's supplied design decisions. It is the baseline against which all future design work must be checked. Items marked **TBD** are not approved decisions.

## 1. Game concept

- Genre: 2D Fantasy Hero & Castle Defense, with active action and army strategy.
- View: strictly 2D side view; horizontal battlefield.
- Friendly castle: left side. Enemy forces enter from the right.
- The player directly controls one hero in battle and can move forward and backward.
- Friendly summoned units and enemy units fight each other autonomously.
- The hero actively participates; this must not become passive tower defense.
- Reference for broad gameplay feel: Hero Defense (Uptodown), without copying its content or identity.

## 2. Heroes

Three selectable classes:
- **Archer:** ranged damage and distance management.
- **Wizard:** magic, area damage, and magical abilities.
- **Knight:** melee combat, defense, and durability.

The player initially chooses one hero. Only that hero is controllable and present as the player hero during a battle. Each hero has a dedicated army, spells, and independent progression. Campaign stages and enemy army are shared across classes.

## 3. Armies and summoning

- Each class has a broad roster of units with different roles and abilities.
- In-battle selection model: **ALL** — every previously unlocked unit is available in the summon panel.
- Each unit has a summon cost, attributes, combat role, upgrades, and potentially an Evolution path.
- A simultaneous-unit cap may be considered to protect readability and performance, but is **not approved yet**.

## 4. Energy

Energy has two sources:
1. Passive regeneration over time.
2. Energy earned by defeating enemies.

Prototype starting values (subject to playtesting):
- Maximum energy: 100
- Passive regeneration: 2 energy/second
- Normal enemy defeated: +2
- Strong enemy defeated: +5
- Boss defeated: +15

Energy pays for unit summons and any abilities designed to consume energy.

## 5. Spells

Class-specific examples:
- Archer: Rain of Arrows, Explosive Arrow, Fire Arrow.
- Wizard: Meteor, Ice Storm, Lightning, Summoning Magic.
- Knight: Shield Wave, Ground Smash, Defensive Aura.

Spells unlock progressively and can be upgraded for power, area, cooldown, and special effects. Their tactical impact must be real, not merely visual.

## 6. Hero progression

Hybrid of Hero Level and a class-specific Skill Tree. Suggested branches:
- Attack
- Defense
- Commander (army strength, summon cost, summon speed)

Hero stats may include health, attack damage, defense, and attack speed.

## 7. Unit progression

Hybrid of independent Unit Level and Evolution. Levels improve role-relevant stats. Evolution must be more than a numerical upgrade: it can change appearance, armor/equipment, animations, abilities, and combat behavior.

Example path: Foot Soldier → Elite Soldier → Royal Knight.

## 8. Castle

Castle model **A**: upgrade the castle itself; no separate defensive towers, catapults, or independent defensive structures in the current design.

Upgrade dimensions:
- Castle Health
- Castle Defense
- Castle Wall
- Energy Capacity

Castle appearance should evolve with its level. Castle destruction means stage failure.

## 9. Modes

### Campaign
- Main story mode; stage-based and multi-region.
- Includes bosses, optional stages, and permanent progression.
- Light story emphasis; gameplay and progression are primary.
- Hybrid map: linear main route with optional side stages.
- Hybrid difficulty: fixed base difficulty per stage; Hard/Nightmare unlock after completion. Player power must not secretly alter base stage difficulty.

### Survival
- Fully separate from Campaign.
- Endless enemy attacks; enemy count and strength increase over time.
- New and more dangerous enemy types appear.
- Goal: survive as long as possible.
- Record time, wave, and kills.
- Reuse of unlocked hero/army/spells is a proposal in the brief; rewards and records remain independent.

## 10. Campaign regions

Initial six-region plan:
1. Green Valley — forest, plains, village, ancient ruins; proposed boss: Zombie Commander.
2. Frozen Lands — snowy mountains, ice castle, frozen paths; proposed boss: Ice Giant.
3. Cursed Desert — desert, ancient temples, ruins; proposed boss: Temple Guardian.
4. Shadow Swamp — swamp, dark forest, poisonous environments; proposed boss: Swamp Monster.
5. Burning Kingdom — volcano, lava, burned fortresses; proposed boss: Fire Lord.
6. Dark Realm — dark castle and cursed land; proposed final boss: Dark King.

Proposed structure: 10 main stages per region:
- Stages 1–4 introduce environment and enemies.
- Stage 5 is a special challenge.
- Stages 6–8 increase difficulty.
- Stage 9 is a large siege.
- Stage 10 is the region boss.

The first stage of each region is available; completing a main stage unlocks the next; failure does not erase prior progress; completed stages are replayable; defeating a region boss unlocks the next region.

## 11. Optional stages

Optional missions provide extra resources and must not block main-route progression:
- Rescue Mission
- Elite Battle
- Treasure Stage
- Castle Siege

## 12. Enemies and bosses

Shared enemy army across all three hero classes. Enemy role groups:
- Basic
- Tank
- Ranged
- Special
- Boss

Each region introduces themed enemies; earlier archetypes may return at higher levels. Enemies differ in behavior, appearance, speed, power, abilities, and combat style.

Bosses need unique mechanics and a multi-phase structure:
- Phase 1: baseline attacks
- Phase 2: special ability
- Phase 3: heavy attacks and behavior change

Bosses must threaten both the hero and the player's army.

## 13. Economy and rewards

Resources:
- Gold: hero, unit, and castle upgrades.
- XP: hero leveling.
- Evolution Materials: unit evolution.
- Upgrade Materials: spells and castle upgrades.

Stage stars:
- Star 1: win.
- Star 2: finish with at least 50% castle health.
- Star 3: finish with at least 80% castle health.

Stars support side rewards and regional chests. Stage rewards should reflect difficulty and player performance.

## 14. Non-negotiable design principles

1. Strictly 2D side-view combat.
2. Direct player control of the hero.
3. Forward and backward hero movement.
4. Real combat interactions between friendly and enemy units.
5. Hero actively fights.
6. Never make all three heroes simultaneously controllable or present as player heroes.
7. Each hero has a dedicated army and spells.
8. All unlocked units are accessible in the summon panel.
9. Unit upgrades must be meaningful.
10. Evolution changes visuals and gameplay.
11. Enemy army is shared by the three hero classes.
12. Campaign and Survival remain independent modes.
13. Do not turn the game into static/passive tower defense.
14. Avoid features that dilute the core focus.

## 15. Open decisions

The following are intentionally not silently decided:
- Game engine and rendering/physics implementation.
- Portrait vs landscape orientation and target aspect ratios.
- Exact hero movement speed, attack ranges, hitboxes, and combat timings.
- Whether hero collision/lanes use a single ground plane or multiple depth lanes.
- Simultaneous unit cap and summon queue behavior.
- Whether units can be manually targeted or only use autonomous target selection.
- Exact roster size, unit costs, stat curves, and economy rates.
- Monetization, ads, IAP, online services, and cloud saves.
- Accessibility, localization, and device performance targets.

Any proposal for these items must be labeled as a proposal until approved by the project owner.
