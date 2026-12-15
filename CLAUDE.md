# Super Sword Game 3D: working rules

Godot 4.8, GDScript, Compatibility renderer. 3D reimagining of the 2D Super Sword Game. Design is settled; this repo improves visuals and combat feel.

## Design rules (do not break)
- Bullet hell, not enemy chasing. Difficulty from patterns and arena layouts, never stat jumps. Enemy stats scale on a shallow, smooth per-tier curve.
- Never freeze or slow the simulation or hero movement for impact (no hit-stop). Impact is visual/audio only; camera shake stays small.
- Graze: near misses charge the special. Small hero hitbox with a visible cue. Bullets bright, emissive, readable; telegraph every pattern on the ground.
- Deterministic sim: all randomness through `SimRng` (seeded). No `randf()` in sim code.
- Death returns to the map with no gold loss; never show gold on the death screen.
- No idle bobbing or rotation on characters, NPCs, enemies, critters. Bosses stay upright when hit.
- No camera snaps. Hold the camera after a fight until the hero walks clear.
- Player copy: plain, short, no em-dashes. Centred layouts truly centred. No overlaps or clipped text.
- Dialogue/caption hold time always from `TextTiming.reading_hold_ms`. Prefer in-world captions over toasts.
- Map: buildings, tents, water, lava, pits, trunks, boulders, cliffs are solid; barrels, crates, bells, banners, bushes, small stones walk-through. No drawn dirt paths except real roads.

## Code layout
- `src/sim/`: pure GDScript (RefCounted), no scene nodes. Movement, combat math, patterns, bullets, boss brain, defense. Unit tested.
- `data/`: pattern tables, boss attack tables, map layouts. New patterns are data, not enemy code.
- `src/game/`: nodes that read sim state and draw it. `src/ui/`: HUD, captions, menus.
- Sim runs in `_physics_process` at 60 Hz fixed. Bullets are pooled packed arrays drawn with MultiMesh.

## Process
- Update `docs/feature-map.md` in the same commit as any feature change.
- Every new zone, quest beat or gated content gets a Debug menu (F1) shortcut in the same commit.
- Build only what the current milestone lists (`docs/roadmap.md`). Ask before adding systems. No third-party asset packs without asking.
- Git: one branch per piece of work, focused commits, linear history (rebase, never merge main in), `--force-with-lease`, draft PRs, `pre-*` tag before risky work, tag milestones. Merge only on the owner's go-ahead.
- Visual changes: send screenshots before merge. Testable changes: send a build download link.
- Replies brief, with a `## Your actions` section.

## Commands
See README.md. Tests: `godot --headless --path . -s tests/run_tests.gd`. Smoke: `xvfb-run -a godot --rendering-driver opengl3 --path . -- --no-overlay --driver=res://tests/smoke_driver.gd`.
Exported builds: use `ResourceLoader.exists`, not `FileAccess.file_exists`, for imported assets.
