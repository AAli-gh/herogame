# Godot 4 implementation architecture

## Target
- Engine: Godot 4
- Initial platform: Android
- Display: landscape, 1280×720 logical viewport
- Renderer: Compatibility (mobile-friendly baseline)

## First playable slice
The first prototype intentionally uses procedural placeholder graphics:
- One directly controlled hero.
- Touch controls for left/right movement; keyboard A/D and arrow keys for desktop testing.
- Automatic hero attacks against the nearest enemy in range.
- Autonomous friendly minions and enemies.
- Energy regeneration and energy rewards for defeated enemies.
- A summon button that spends energy.
- Castle health and defeat state.

## Scene and scripts
- `scenes/main.tscn`: main battle scene.
- `scripts/main.gd`: battle loop, spawning, energy, castle health, HUD and restart.
- `scripts/actor.gd`: shared hero/minion/enemy behavior, target selection, attacks and health.

## Prototype tuning values
These values are implementation defaults, not final balance:
- Maximum energy: 100
- Starting energy: 60
- Passive regeneration: 2 per second
- Minion summon cost: 25
- Enemy defeat reward: 2 energy
- Castle damage on enemy breach: 10
- Hero health: 150
- Hero attack: 18 damage every 0.65 seconds
- Minion health: 55; attack: 12 damage every 0.9 seconds
- Enemy health: 42; attack: 9 damage every 1 second

## Current simplifications
- One ground lane.
- Hero auto-targets the nearest enemy; manual aiming is not implemented.
- One generic summonable minion and one generic enemy.
- No hero death/respawn, progression, save system, art assets, audio, campaign map or survival mode yet.
- Placeholder graphics only.

## Android export
Install Godot 4 export templates and Android build prerequisites before exporting. Configure the Android SDK/JDK paths in Editor Settings, create an Android preset, set the package identifier, then export an APK for device testing. Do not commit signing keys or passwords.
