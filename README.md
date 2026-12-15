# Super Sword Game 3D

A 3D reimagining of Super Sword Game: a top-down, bullet-hell action RPG. Godot 4.8 (GDScript) with Blender-built models.

## Play
Download the latest build from the repo's **Actions** tab (newest run on `main` or your branch, artifact `SuperSwordGame3D-windows`) or from **Releases** for tagged milestones. Unzip and run `SuperSwordGame3D.exe`. Windows may warn about an unknown publisher: choose "More info", then "Run anyway".

Controls: WASD move, mouse aim, hold left click to swing, right click for Whirlwind, E or click near a glowing node to enter, F1 debug menu.

## Develop
Requires Godot 4.8 stable (editor) and, for exports, the 4.8 export templates.

```sh
godot --path .                                   # run the game
godot --headless --path . --import               # import assets (first run / CI)
godot --headless --path . -s tests/run_tests.gd  # unit tests (scene-free sim)
xvfb-run -a godot --rendering-driver opengl3 --path . -- --no-overlay --driver=res://tests/smoke_driver.gd   # scripted smoke run
xvfb-run -a godot --rendering-driver opengl3 --path . -- --no-overlay --driver=res://tests/shot_driver.gd --scene=arena --wait=4 --out=/tmp/a.png  # screenshot
godot --headless --path . --export-release "Windows" build/windows/SuperSwordGame3D.exe
godot --headless --path . --export-release "Linux" build/linux/SuperSwordGame3D.x86_64
```

Models: see `docs/assets.md`. Feature index: `docs/feature-map.md`. Roadmap: `docs/roadmap.md`.
