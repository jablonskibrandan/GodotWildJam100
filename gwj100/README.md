# Eclipse — Combat Lab

A bare-bones, third-person action RPG combat prototype for the Revolution game jam. Godot 4.3+ (GDScript, GL Compatibility renderer). No plugins, external art, or third-party assets required. This is source code, not a precompiled executable.

## Run

1. Extract the ZIP.
2. Open Godot 4.3 or newer (standard edition is sufficient). In Project Manager choose Import and select `project.godot` in the extracted directory.
3. Open the project, let the first import finish, then press **F6** with `scenes/game.tscn` open or **F5** from any scene.
4. Use **Esc** to release the mouse and click the arena to capture it again. **R** restarts the run.

| Input | Action |
|---|---|
| WASD | Move relative to camera |
| Mouse horizontally | Turn camera/character (fixed elevated pitch) |
| Left click | Capture and fire the nearest available orb |
| Space | Dodge in movement direction (brief invulnerability) |
| R | Restart |
| Esc | Release mouse |

## Test the loop

- Start with one orb. Click when it crosses the gold target arc; the pale center is perfect. The selected orb briefly freezes and fires toward your aim, with generous forward-cone target assistance. Missed timing still fires a weaker shot. Dim orbs are recovering. Listen to the distinct feedback sounds.
- Gold ground circles always give Solar form; purple circles always give Lunar form. Elsewhere, the 35-second day/night phase determines form. The physical lighting is illustrative, not the source of gameplay state.
- Solar perfect impacts stagger and splash damage. Lunar perfect impacts heal. Land a perfect impact in the opposite form within nine seconds to trigger an Eclipse combo at the target.
- Gain an orb at 2, 5, and 9 cumulative XP (up to four). Clear three waves including the purple elite to win. Normal enemies award 1 XP; the elite awards 2. Level-ups and wave clears restore some health.

## Scene architecture

Each reusable gameplay object is a separate `.tscn`. Primitive meshes, shapes and materials live in their owning scenes; the orbit arc and light-zone disc are generated from exported geometry parameters to keep visuals aligned with the rules.

```
Game (composition root; wave flow)
├── Arena (day/night and zone rules)
│   ├── Floor (reusable static geometry)
│   ├── Wall × 4 (reusable static geometry)
│   └── LightZone × 4 (reusable zone)
├── Player (movement, health, XP, attack orchestration)
│   ├── CameraRig
│   └── OrbitRig (timing, cooldowns, audio)
│       └── Orb × N (independent recovery)
├── Enemies (runtime parent)
│   ├── Enemy
│   └── Elite (inherits Enemy scene)
├── Projectiles (runtime parent)
│   ├── Projectile
│   └── ImpactBurst
└── HUD (presentation)
```

- `JamDamageable` is a shared damage contract; projectiles do not depend on enemy AI.
- Signals communicate health, progression, attack feedback, enemy death and projectile impact. The game root injects dependencies and connects signals.
- Typed GDScript, exported tuning values, packed scenes, local material instances, named input actions and separate collision layers. No global singleton needed.
- Enemy AI is a simple chase/windup/recovery state machine with a visible attack telegraph. Physics movement and swept projectile collision run in physics callbacks. The arena has no internal obstacles requiring navigation.

## Tuning from the Inspector

| Scene | Exports to experiment with |
|---|---|
| `orbit_rig.tscn` | seconds_per_revolution = 2.0, good half width = 30°, perfect half width = 14°, recharge = 0.85 s, attack interval = 0.32 s, max orbs = 4 |
| `player.tscn` | movement/dash speeds, damage multipliers, target range, XP thresholds |
| `enemy.tscn` / `elite.tscn` | health, movement, damage, windup, recovery, XP |
| `arena.tscn` | phase_duration = 35 s |
| `light_zone.tscn` | radius, is_solar; override on arena instances |
| `projectile.tscn` | speed, lifetime |

The initial values are hypotheses, not a balance pass. The fixed camera pitch, shared orbit speed for both forms, and generous aim assist are deliberate to isolate timing and positioning before adding camera complexity or different rhythms.

## First playtest questions

1. With one orb, can you time shots while reading an enemy's attack telegraph? If not, widen the arc or slow the orbit.
2. Do you prefer waiting for a perfect shot to spamming normal ones? If not, increase the perfect reward or adjust recovery.
3. Do you voluntarily cross the light/dark boundary to trigger a combo?
4. Does earning a second orb feel like a meaningful improvement?
5. Is the orbit readable without taking your eyes off enemies? Try changing the camera position or moving the target arc.

## Verification and limitations

Project structure and resource references were checked statically. The build environment did not have Godot installed and could not download it, so the project has not been imported, compiled, run or playtested in the engine. If Godot reports a parse/runtime error, use its exact error message to troubleshoot. No binary export included. This is intentionally programmer art, with no animations, loot inventory, procedural world, vertical aiming, or navigation mesh.
