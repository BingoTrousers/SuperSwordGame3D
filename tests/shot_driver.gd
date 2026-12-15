extends Node
## Screenshot helper. Usage (needs a display, e.g. xvfb-run):
##   godot --path . -- --no-overlay --driver=res://tests/shot_driver.gd --scene=arena --wait=3.0 --out=/tmp/a.png
## Optional: --move=x,y (hold a move direction), --attack (hold attack), --aim=x,z (mouse over ground point)

var out := "/tmp/shot.png"
var wait := 2.0
var scene := "map"
var move := Vector2.ZERO
var attack := false
var aim := Vector2.INF
var hero_at := Vector2.INF
var on_telegraph := ""  # fan|ring|wall: shoot 0.35 s into that telegraph (after --wait)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		match kv[0]:
			"--out": out = kv[1]
			"--wait": wait = float(kv[1])
			"--scene": scene = kv[1]
			"--attack": attack = true
			"--on-telegraph": on_telegraph = kv[1]
			"--move":
				var p := kv[1].split(","); move = Vector2(float(p[0]), float(p[1]))
			"--hero":
				var p := kv[1].split(","); hero_at = Vector2(float(p[0]), float(p[1]))
			"--aim":
				var p := kv[1].split(","); aim = Vector2(float(p[0]), float(p[1]))
	if scene == "arena":
		Main.instance.go_arena("billys_camp")
	if hero_at != Vector2.INF:
		await get_tree().process_frame
		Main.instance.current.hero.pos = hero_at
		Main.instance.current.cam.snap_to_target.call_deferred()
	if scene == "debug":
		await get_tree().create_timer(0.8).timeout
		Main.instance.debug_menu.toggle()
	_drive()

func _drive() -> void:
	var t := 0.0
	while t < wait:
		_apply_input()
		await get_tree().process_frame
		t += get_process_delta_time()
	if on_telegraph != "":
		var found := false
		while not found:
			_apply_input()
			await get_tree().process_frame
			for tv in Main.instance.current.telegraphs:
				if tv.plan.type == on_telegraph and tv.t > 0.35:
					found = true
	get_viewport().get_texture().get_image().save_png(out)
	print("SHOT ", out)
	get_tree().quit()

func _apply_input() -> void:
	_press("move_right", move.x > 0.1); _press("move_left", move.x < -0.1)
	_press("move_down", move.y > 0.1); _press("move_up", move.y < -0.1)
	_press("attack", attack)
	if aim != Vector2.INF and Main.instance.current and "cam" in Main.instance.current and Main.instance.current.cam:
		var cam: Camera3D = Main.instance.current.cam
		var sp := cam.unproject_position(Vector3(aim.x, 0, aim.y))
		Input.warp_mouse(sp)

func _press(action: String, on: bool) -> void:
	if on: Input.action_press(action)
	else: Input.action_release(action)
