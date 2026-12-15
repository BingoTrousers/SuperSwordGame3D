extends Node
## Scripted smoke run: hero walks on the map, enters Billy's Camp via the E key, swings, boss fires.
##   xvfb-run -a godot --rendering-driver opengl3 --path . -- --no-overlay --driver=res://tests/smoke_driver.gd
## Exits 0 on pass, 1 on failure. Saves /tmp/smoke_map.png and /tmp/smoke_arena.png.

var failures: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run()

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code; ev.keycode = code; ev.pressed = pressed
	Input.parse_input_event(ev)

func _check(cond: bool, msg: String) -> void:
	print(("PASS " if cond else "FAIL ") + msg)
	if not cond: failures.append(msg)

func _run() -> void:
	await _frames(30)
	var map = Main.instance.current
	_check(map is WorldMap, "starts on the world map")
	var start: Vector2 = map.hero.pos
	_key(KEY_D, true); await _frames(30); _key(KEY_D, false)
	_check(map.hero.pos.x > start.x + 2.0, "WASD moves the hero (%.2f m)" % (map.hero.pos.x - start.x))
	# stand next to Billy's Camp and press E
	map.hero.pos = Vector2(27, 7)
	await _frames(3)
	_check(map.near_id == "billys_camp", "walking near a node highlights it")
	get_viewport().get_texture().get_image().save_png("/tmp/smoke_map.png")
	_key(KEY_E, true); await _frames(2); _key(KEY_E, false)
	await _frames(70)
	var arena = Main.instance.current
	_check(arena is Arena, "E enters the boss level")
	if not arena is Arena:
		_finish(); return
	Main.instance.invulnerable = true
	# walk up toward Billy while holding attack, aiming at him
	_key(KEY_W, true)
	Input.action_press("attack")
	var saw_telegraph := false
	var max_bullets := 0
	for i in 60 * 5:
		var bp: Vector2 = arena.boss.pos
		Input.warp_mouse(arena.cam.unproject_position(Vector3(bp.x, 0, bp.y)))
		if arena.hero.pos.distance_to(bp) < 2.6:
			_key(KEY_W, false)
		if arena.telegraphs.size() > 0: saw_telegraph = true
		max_bullets = maxi(max_bullets, arena.field.count)
		if i == 60 * 3:
			Input.action_press("special"); await _frames(1); Input.action_release("special")
		await get_tree().physics_frame
	_check(arena.boss.hp < arena.boss.max_hp, "sword hits the boss (hp %d / %d)" % [arena.boss.hp, arena.boss.max_hp])
	_check(saw_telegraph, "boss telegraphs an attack")
	_check(max_bullets > 0, "boss fires bullets (peak %d)" % max_bullets)
	_check(arena.hero.special_cd > 0.0, "right click fires Whirlwind")
	get_viewport().get_texture().get_image().save_png("/tmp/smoke_arena.png")
	Input.action_release("attack")
	_key(KEY_W, false)
	# kill the boss and confirm the win returns to the map
	arena.boss.take_damage(arena.boss.hp)
	await _frames(60 * 5)
	_check(Main.instance.current is WorldMap, "boss win returns to the map")
	_finish()

func _finish() -> void:
	print("SMOKE %s (%d failures)" % ["PASSED" if failures.is_empty() else "FAILED", failures.size()])
	get_tree().quit(0 if failures.is_empty() else 1)
