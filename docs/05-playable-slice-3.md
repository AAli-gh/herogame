# Playable Slice 3 — Combat Feedback and Battlefield Art

This slice improves combat readability and the visual identity of the battlefield without adding external asset dependencies.

## Included
- A reusable procedural combat-effect node.
- Traveling visual bolts for ranged attacks, including wizard, archer, support and enemy ranger attacks.
- Short weapon-swipe effects for close combat.
- Expanding double-ring and radial-ray visual for hero special abilities.
- Additional battlefield depth: layered distant hills, a warm sun, grass details, castle masonry, a gate and a faction banner.
- Existing damage, cooldown, wave, reward and save rules remain unchanged.

## Implementation notes
- Effects are drawn at runtime with Godot 2D drawing APIs; no external textures or audio files are required.
- The current prototype still applies attack damage using its existing combat timing. The new projectiles and slashes are visual feedback, not independent physics projectiles.
- Device performance and visual alignment should be checked on the target Android phone after installing the next verified build.

## Next slice
- Replace procedural actors with consistent character sprites and animation states.
- Add a campaign stage-selection screen and mission briefing.
- Add sound effects, music controls and basic settings.
- Continue balance and touch-layout testing on Android.
