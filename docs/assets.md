# Asset pipeline

- Author models with Python scripts in `blender/` (no GUI needed; `pip install bpy` in a Python 3.13 venv works). Each script takes the output path as its last argument and is re-runnable.
- Export glTF 2.0 binary (`.glb`) into `assets/models/`, Y-up. Commit both the script and the `.glb`. Keep `.blend` sources in `blender/` if a model is ever hand-edited.
- Materials: Principled BSDF base colour only (flat/toon look). Godot applies toon shading and emission. `diffuse_color` alone exports as white.
- Naming: `snake_case.glb`, one asset per file, origin at the ground contact point, 1 unit = 1 metre, forward = -Z.
- Low poly, no textures for now. Keep each model under about 2k triangles.

## Model slots (placeholders today)
| Slot | Placeholder | Future file |
|---|---|---|
| Hero | `src/game/hero_view.gd` primitives | `assets/models/hero.glb` |
| Sword | box blade in `hero_view.gd` | `assets/models/weapon_sword.glb` |
| Billy (boss) | `src/game/billy_view.gd` primitives | `assets/models/boss_billy.glb` |
| Level node pedestal | **real**: `blender/make_node_pedestal.py` | `assets/models/node_pedestal.glb` |
| Trees, boulders, bushes, tents, cave | primitives in `world_map.gd` | `assets/models/prop_*.glb` |
| Bullets | MultiMesh spheres/diamond in `bullet_renderer.gd` | stay procedural |
