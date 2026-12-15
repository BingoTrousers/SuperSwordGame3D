# Feature map

| Feature | File | Notes |
|---|---|---|
| Entry, scene switching, fade | `src/game/main.gd` | Starts on the world map; `--driver=` loads a test driver |
| Deterministic RNG | `src/sim/sim_rng.gd` | xorshift32; all sim randomness |
| Reading hold time | `src/sim/text_timing.gd` | `reading_hold_ms(text)` |
| Crits, hit shapes | `src/sim/combat_math.gd` | 1.75x, cap 75 pts, DoT never crits |
| Barrier then HP | `src/sim/defense.gd` | Barrier refills after a quiet gap; god mode for debug |
| Map collision | `src/sim/map_collision.gd` | Solid circles/rects; walk-through props are not listed |
| Hero sim | `src/sim/hero_sim.gd` | WASD move, sword sweep, Whirlwind, graze charge |
| Bullets | `src/sim/bullet_field.gd` | Pooled packed arrays, hit and graze checks |
| Pattern emitter | `src/sim/patterns.gd` | fan, ring, wall with gap; plan locks aim/gap at telegraph |
| Pattern and boss data | `data/patterns.gd` | Billy's phases and attack tables |
| Boss brain | `src/sim/boss_sim.gd` | Rest, telegraph, fire; HP phases |
| World map layout | `data/world_map.gd` | Four level nodes, solids |
| World map scene | `src/game/world_map.gd` | Walk near + E/click to enter, camera hold after a fight |
| Arena level | `src/game/arena.gd` | Fixed 60 Hz sim, win/death back to map |
| Camera | `src/game/follow_camera.gd` | 30° FOV, 58° pitch, smooth follow, small shake |
| Look | `src/game/look.gd`, `src/game/shaders/` | Environment, glow, toon materials, telegraphs |
| Hero and Billy views | `src/game/hero_view.gd`, `billy_view.gd` | Hitbox dot, special ring, swing trail |
| Bullet rendering | `src/game/bullet_renderer.gd` | One MultiMesh per style |
| Hit feel | `src/game/fx.gd` | Sparks, damage numbers (orange "!" crits), graze sparks |
| HUD, captions | `src/ui/hud.gd`, `src/ui/caption.gd` | Barrier/HP/special, boss bar |
| Debug menu (F1) | `src/ui/debug_menu.gd` | Map, boss level, spawn/kill boss, invulnerable |
| Controls overlay | `src/ui/controls_overlay.gd` | First launch only |
| Death screen | `src/ui/death_panel.gd` | No gold shown |
| Tests | `tests/run_tests.gd`, `tests/unit/`, `tests/smoke_driver.gd`, `tests/shot_driver.gd` | Unit, smoke, screenshots |
| Build and download | `.github/workflows/build.yml`, `export_presets.cfg` | Tests, export, artifacts, releases on tags |
