# 3D look: what it gains and what it costs (milestone 1)

Screenshots: `docs/screenshots/m1-*.png` (1280x720, software GL under a virtual display).

## Look decisions
- Camera: perspective, 30° vertical FOV, 55° pitch. Arena camera sits far enough back to show the whole 24 x 18 m arena with a small follow; the map camera follows closer.
- Renderer: Compatibility (OpenGL 3). Same path on a laptop and in my screenshot runs, so what you review is what you play.
- Shading: toon diffuse, one sun with soft shadows, flat colour ambient, additive glow on emissive things only.
- Bullets: unshaded, white-hot core with a saturated rim, bloomed. One colour and silhouette per pattern: orange elongated bolts (fans), pink round orbs (rings), cyan diamonds (walls). Visuals are 1.35x the hitbox.
- Ground telegraphs in the pattern's colour: fan wedge with one ray per bolt, shrinking ring, wall strip with the open gap drawn as a lane.
- Hero hitbox: small white dot with a dark rim drawn on top of everything. The special meter is a ring at the hero's feet.

## Gains
- Depth and lighting: shadows, glow and lit props read as a place, not a diagram. Code-drawn 2D shapes had no way to get this.
- Bullet readability holds up: emissive bolts on a darker, low-contrast arena floor pop more than in flat 2D, and per-pattern silhouettes stay distinct.
- Telegraphs on the ground plane are natural in 3D and do not clutter the HUD.
- Hit feel without hit-stop: sparks, numbers, flashes, small shake and the swing trail all stay visual only.
- Real models slot in per object (`docs/assets.md`); the Blender pipeline already produced the node pedestal.

## Costs
- Frame rate: the sim is cheap (1000 bullets step and collide in about 0.15 ms per tick). Rendering is the cost: shadows plus glow on a mid-range laptop iGPU should hold 60 fps for this scene, but I could not measure real GPU timing in the container (software GL). First playtest on your laptop is the real check; the levers are shadow quality, MSAA and glow levels in `look.gd`.
- Readability risks unique to 3D: tall props can hide the hero on the map (start spot and nodes are kept clear; a see-through silhouette is a later fix), and perspective makes far bolts slightly smaller than near ones. The narrow FOV keeps that difference small.
- Effort per asset: a 2D shape was a few lines of code. A 3D prop is a Python Blender script (10 to 60 lines for low poly), plus scale, origin and material checks. Characters with animation will cost much more than 2D did; placeholders keep the game playable meanwhile.
- Build size: the desktop export is about 100 MB (engine included), versus a few MB for the browser game.
