# 01 — Core Battlefield Gameplay

**Status:** Design proposal built on the approved project brief.  
**Scope:** Battlefield loop, hero controls/UI, autonomous combat behavior, and summon management.  
**Approval rule:** Values and rules marked **Proposed** require owner approval before being treated as final.

---

## 1. Battlefield model

### 1.1 Spatial layout

The battlefield is a horizontal 2D side-view space.

- Friendly castle objective is anchored on the far left.
- Enemy approach/spawn region is on the far right.
- The hero and both armies occupy the traversable combat area between them.
- Friendly units generally advance right; enemies generally advance left.
- The hero can move in both directions and is not locked to the castle or a fixed turret position.
- The camera follows the battle area without changing the side-view presentation.

**Proposed implementation model:** one primary ground-combat lane for the first playable prototype. Flying units, elevated platforms, and multiple lanes should not be introduced until the basic combat readability is proven. A single lane is a scope-control proposal, not an approved permanent limitation.

### 1.2 Core battle loop

1. **Prepare:** show stage objective, enemy preview, selected hero, available army roster, and starting resources.
2. **Deploy:** player enters the field; passive energy regeneration begins.
3. **Read the threat:** enemy groups enter from the right and select valid targets.
4. **Respond:** player moves the hero, attacks, casts spells, and summons units using energy.
5. **Clash:** autonomous friendly and enemy units engage according to role, range, target priority, and threat.
6. **Escalate:** scheduled enemy groups, special enemies, and boss mechanics increase pressure.
7. **Resolve:** stage ends when the enemy objective is defeated or the friendly castle is destroyed (or another explicitly authored stage condition is met).
8. **Reward:** calculate victory, castle-health stars, XP, Gold, and materials; persist progression.

The player should face meaningful trade-offs: spend energy now to stabilize the frontline, save energy for a stronger unit, or use a spell to counter a dangerous formation.

### 1.3 Battle state machine

| State | Purpose | Allowed actions |
|---|---|---|
| Loading | Load scene, units, and stage data | None |
| Briefing | Explain objective and preview threats | Inspect roster, continue |
| Battle | Main combat simulation | Move, attack, spell, summon, pause |
| Paused | Freeze combat simulation | Resume, settings, exit confirmation |
| Victory | Show completion and stars | Continue, replay, return |
| Defeat | Show castle loss/failure | Retry, return |

A stage must not award victory and defeat simultaneously. Resolve objective events through one authoritative stage-state controller.

### 1.4 Win/loss rules

**Approved baseline**
- Castle destroyed = defeat.
- Campaign stage completion follows its authored enemy/objective condition.
- Previous progress is not erased by failure.

**Proposed default for ordinary stages**
- Victory occurs when all scheduled enemy waves are cleared and the stage's final objective is completed.
- A boss stage requires the boss to be defeated.
- Enemies that have spawned must not be silently discarded to trigger victory.

Stage-specific objectives may override the ordinary rule, but must be visible in the briefing and stage data.

---

## 2. Hero control model

### 2.1 Design goals

- Touch-first controls, usable on common phone aspect ratios.
- The hero must feel responsive and directly controlled.
- The player should be able to move and trigger combat actions without fighting the UI.
- Controls must not obscure the hero, nearby threats, or castle-health feedback.
- Support optional left-handed layout and adjustable UI scale.

### 2.2 Proposed default layout

Landscape orientation is recommended for a horizontal side-view battlefield, but orientation is **not yet approved**.

| Screen area | Control | Behavior |
|---|---|---|
| Bottom-left | Virtual movement stick | Move left/right; neutral returns to idle |
| Bottom-right, primary | Hero attack button | Contextual basic attack; hold/repeat behavior depends on class |
| Bottom-right, secondary | Spell buttons | Trigger unlocked class spells; show cooldown and energy cost |
| Upper-left | Friendly castle health | Current/max health and warning state |
| Upper-right | Enemy wave/progress | Current wave and remaining threat indicator |
| Upper-center | Energy bar | Current/max energy and regeneration feedback |
| Lower/side panel | Summon roster | Scrollable grid/list of all unlocked units |
| Top edge | Pause | Pause menu; never accidentally overlaps combat buttons |

The summon panel must preserve the **ALL** roster rule. It may scroll or paginate; it must not hide unlocked units behind a pre-battle loadout selection.

### 2.3 Movement

**Proposed behavior**
- Horizontal movement with acceleration/deceleration tuned for touch.
- The hero stops at authored battlefield boundaries.
- The hero may pass friendly units; friendly units should not physically trap the player.
- Enemy collision should not permanently pin the hero. Use controlled separation or soft blocking.
- Movement input is independent of attack and spell input where the device allows multi-touch.

Do not add jump, dodge, dash, or vertical platforming to the baseline until separately approved.

### 2.4 Basic attack

Each hero has a class-specific attack pattern:

- **Archer:** ranged projectile attack; projectile travels toward a valid target or along the facing direction according to the final targeting decision.
- **Wizard:** magical ranged attack; can have projectile or short cast behavior.
- **Knight:** close-range melee attack with a clear wind-up, active hit window, and recovery.

Each attack should define:
- Startup time
- Active time
- Recovery time
- Range
- Damage
- Target filters
- Hit reaction/interrupt rules
- Animation and VFX/SFX hooks

These are data-driven values, not hard-coded per scene.

### 2.5 Facing and aim

**Proposed default:** hero faces the direction of horizontal movement; attack input uses the current facing direction. A soft target assist may select a nearby enemy within a narrow forward cone/range. Manual aiming/targeting is an open decision.

For ranged heroes, avoid projectiles that visibly pass through a target without a hit or target lock. For Knight, ensure attack range is readable and the player can reposition to reach the frontline.

### 2.6 Input priority and multi-touch

Recommended priority:
1. Pause and modal UI
2. Spell activation
3. Summon selection
4. Hero attack
5. Movement

This is a UI hit-testing priority, not a rule that prevents simultaneous combat. Movement + attack should be supported. Movement + spell should be supported unless a specific spell explicitly roots the hero. Summon taps should not interrupt movement.

### 2.7 Accessibility and settings

Proposed settings:
- Left-handed control layout (mirror the control cluster).
- UI scale presets.
- Haptic feedback toggle.
- Screen shake toggle/intensity.
- Damage-number toggle.
- Reduced-flash option for strong spell effects.
- Separate music and SFX volume.

---

## 3. Combat entities and shared rules

Every combat entity should expose a consistent runtime contract:

- Team/faction: Friendly or Enemy.
- Role tags: Basic, Tank, Ranged, Support, Special, Boss, Hero, etc.
- Health and optional shields.
- Movement profile.
- Attack profile(s).
- Detection/attack ranges.
- Target priority profile.
- Current target and combat state.
- Status effects.
- Reward/energy-on-defeat data.
- Spawn/despawn and death lifecycle.

### 3.1 Combat states

Suggested reusable state set:
- Spawn
- Advance
- AcquireTarget
- Approach
- Attack
- Recover
- Retreat (only for units whose design supports it)
- SupportCast
- Stunned
- Knockback
- Dead

Not every unit uses every state. State transitions should be deterministic and debuggable.

### 3.2 Damage resolution

Proposed baseline:
1. Validate attacker and target are alive and on opposing teams.
2. Validate target is legal for the attack's target filters.
3. Apply hit chance only if a future unit explicitly uses accuracy/evasion; otherwise attacks are deterministic.
4. Calculate raw damage from attack data and modifiers.
5. Apply defense/resistance using one globally consistent formula.
6. Apply shields, then health damage.
7. Trigger hit reaction/status effects.
8. If health reaches zero, run death once, grant configured rewards once, and remove the entity safely.

The exact defense formula, critical-hit system, armor types, and status-effect stacking rules remain TBD. Do not invent separate formulas for individual units.

---

## 4. Autonomous friendly-unit AI

### 4.1 General behavior

Friendly units must fight independently after being summoned. The player manages composition and timing; the units manage moment-to-moment combat.

**Proposed default behavior**
1. Spawn at the friendly deployment zone.
2. Join the forward advance group.
3. Detect enemies within an authored acquisition radius.
4. Select a target using role-specific priorities.
5. Approach until inside attack range.
6. Attack using their authored profile.
7. Re-evaluate when target dies, becomes invalid, or leaves engagement range.
8. Resume advance if no valid enemy remains.

Units should not stand idle indefinitely because another friendly unit is fighting nearby.

### 4.2 Role behavior

| Role | Primary behavior | Target preference |
|---|---|---|
| Frontline melee | Advance and hold engagement | Closest reachable threat |
| Tank | Engage and absorb pressure | Enemy threatening nearby allies/castle |
| Ranged | Maintain spacing and fire | Dangerous ranged/special enemies, then nearest |
| Support | Stay behind frontline; heal/buff | Most-needed eligible ally |
| Assassin/fast | Move through gaps to priority targets | Enemy ranged/support where reachable |
| Summoner | Keep safe distance and create/support allies | Threats approaching its safety radius |

These are role templates. Individual units may override them through data, not bespoke scene scripts.

### 4.3 Formation and spacing

**Proposed first-prototype rule:** simple soft spacing, not a complex formation editor.
- Melee units occupy the forward engagement area.
- Ranged and support units try to remain behind the frontline.
- Units avoid stacking at exactly the same position.
- When the front is blocked, units queue/space behind it rather than jittering.
- If the frontline collapses, ranged/support units may retreat a short distance while continuing to act.

Avoid rigid collision walls between friendly units; they should not prevent the hero from moving.

### 4.4 Target selection

A target score can combine:
- Role preference
- Distance
- Threat to castle
- Threat to the unit itself
- Current target stickiness (to reduce target switching)

**Proposed rule:** retain the current target unless it becomes invalid or a new target is substantially higher priority. This prevents rapid oscillation between enemies.

---

## 5. Enemy AI

### 5.1 General behavior

1. Spawn at the right-side enemy entry point.
2. Advance toward the friendly castle/defensive objective.
3. Detect opposing units and the hero.
4. Choose whether to engage a nearby target or continue toward the castle.
5. Attack when a valid target is in range.
6. Reassess after death, target invalidation, or a major battlefield change.

Enemies must not all behave as identical walking melee units.

### 5.2 Enemy archetypes

| Archetype | Battlefield role | Behavior |
|---|---|---|
| Basic | Baseline pressure | Advances and attacks the first reachable blocker |
| Tank | Frontline breaker | High durability; prioritizes pushing through |
| Ranged | Backline damage | Stops at range and attacks exposed units/hero |
| Special | Tactical disruption | Uses a unique ability with clear telegraph |
| Boss | Encounter centerpiece | Phase-driven behavior and multi-target threat |

### 5.3 Castle pressure

An enemy that reaches the castle's attack zone should attack the castle if no higher-priority stage rule redirects it. Friendly units should be able to intercept it.

The castle is a real objective, not merely a health bar decoration. Its damage must be legible and attributable to visible attackers.

### 5.4 Hero targeting

Enemy target preference must vary by archetype:
- Basic enemies generally attack the nearest reachable opposing target.
- Ranged enemies may prefer the hero or exposed ranged/support units.
- Special enemies may target clustered allies or the castle.
- Bosses use authored phase rules to threaten both hero and army.

Do not make every enemy permanently chase the hero; doing so would undermine the army-versus-army battle.

---

## 6. Summon and army management

### 6.1 ALL roster interface

The in-battle summon panel lists every unit unlocked for the selected hero. It is not a pre-stage deck.

Each unit entry should show:
- Portrait/icon
- Unit name
- Role icon/tag
- Summon energy cost
- Current cooldown/readiness
- Current field count (if a per-unit cap is later approved)
- Lock state only for units not yet unlocked

Locked units may be previewed in progression menus, but should not appear as summonable entries.

### 6.2 Summon flow

1. Player taps an unlocked unit card.
2. UI checks energy and any approved field/cooldown restrictions.
3. If affordable, energy is reserved/consumed atomically.
4. Unit spawns at the friendly deployment point with a short spawn-protection window if required by animation.
5. The unit enters its default AI state.
6. Summon feedback updates energy and card readiness.
7. If the summon is invalid, show a clear reason and do not consume energy.

**Important:** do not spend energy on a failed spawn. The energy deduction and entity creation should be handled as one validated operation.

### 6.3 Energy system

Approved prototype starting values:
- Maximum energy: 100
- Passive regeneration: 2 per second
- Normal enemy defeat: +2
- Strong enemy defeat: +5
- Boss defeat: +15

Energy should never exceed maximum capacity. If an award would exceed the cap, clamp to max. The UI should animate increases/decreases without delaying the actual authoritative value.

Whether energy is awarded on assist, shared damage, summoned-unit kills, or environmental kills needs one consistent rule. **Proposed default:** any valid friendly source, including the hero and friendly units, receives the configured enemy defeat reward exactly once.

### 6.4 Cooldowns and summon restrictions

The brief does not yet approve a simultaneous-unit cap. Until approved:
- Do not silently add a hard global cap.
- Keep the system configurable so a cap can be enabled later.
- Use summon cooldowns only if approved as a balancing mechanic; do not assume every unit has one.
- Show a clear UI reason for any unavailable summon.

### 6.5 Army composition and tactical roles

The roster should create meaningful choices rather than a single always-best unit:
- Frontline units buy time.
- Ranged units deal damage safely but need protection.
- Tanks resist pressure but may have high energy cost.
- Support units improve efficiency but are vulnerable.
- Special units counter specific threats.
- High-cost units create powerful moments but delay deployment elsewhere.

Unit cost, damage, health, and role must be balanced together. A cheap unit should remain useful for its cost even after stronger units unlock.

---

## 7. Battlefield feedback and readability

Must-read information during combat:
- Friendly castle health and critical warning.
- Current energy and energy cap.
- Which summon cards are affordable/ready.
- Hero health and status.
- Spell cooldowns and energy costs.
- Enemy wave/boss state.
- Clear hit feedback for hero, units, and castle.

Visual language:
- Friendly and enemy silhouettes must be distinguishable at phone scale.
- Important enemy attacks need readable telegraphs.
- Boss phase changes need unmistakable cues.
- Damage numbers should not overwhelm the battlefield.
- Summon effects should be brief and should not hide incoming threats.
- Use distinct sound/animation cues for castle damage, low castle health, summon success/failure, spell readiness, and boss phase transitions.

---

## 8. Performance and technical constraints for the prototype

- Use data-driven unit definitions and reusable AI state logic.
- Avoid one independent expensive decision loop per unit; stagger or centralize low-frequency target scans where practical.
- Use object pooling for frequent projectiles, hit effects, and damage numbers.
- Separate simulation state from UI animation.
- Ensure death/reward events are idempotent (a unit can reward energy only once).
- Define a maximum supported active-entity target during profiling, but do not expose it as a gameplay cap until approved.
- Provide debug overlays for entity count, current AI state, target, path/approach destination, and energy events.

---

## 9. Prototype acceptance criteria

The first battlefield prototype is successful when all of the following are true:

1. A hero can move left and right responsively.
2. The hero can attack while moving.
3. The hero can summon at least one friendly unit.
4. A summoned friendly unit autonomously finds and attacks an enemy.
5. An enemy can attack a friendly unit and can damage the castle if it reaches it.
6. Friendly units can intercept enemies before they reach the castle.
7. Energy regenerates over time and is awarded once for valid enemy defeats.
8. An unaffordable summon is rejected without consuming energy.
9. Castle destruction triggers defeat exactly once.
10. The player can pause and resume without simulation continuing in the background.
11. The battlefield remains readable with several simultaneous combatants.
12. The system can swap hero/unit data without rewriting the core combat loop.

---

## 10. Decisions required from the project owner

These are the next high-impact decisions. Recommendations are proposals, not silent changes:

1. **Orientation:** landscape is recommended for side-view combat. Approve landscape?
2. **Movement model:** one ground lane is recommended for the first prototype. Approve?
3. **Attack input:** should basic attacks be manual button presses/holds, or should the hero auto-attack while the player focuses on movement and spells?
4. **Ranged targeting:** should Archer/Wizard attacks follow facing direction, auto-target the nearest enemy in range, or use manual aim?
5. **Summon cap:** no hard cap for the first test, or a configurable cap from the beginning?
6. **Summon placement:** spawn all units at a fixed friendly gate, or allow the player to choose a deployment point within a friendly zone?
7. **Hero health:** should the hero have independent health and be temporarily defeated/respawn, or should hero damage be represented through another system? The castle remains the stage-loss condition in the approved baseline.
8. **Engine:** Godot 4.x is a practical 2D/mobile candidate; Unity 2D is also viable. Which engine do you want to use?

Once these are approved, the next GDD modules should detail the three complete armies, individual unit cards and evolution paths, hero skill trees, spells, economy/castle upgrades, Green Valley's ten stages, bosses, Survival, and the engine-specific technical architecture.
