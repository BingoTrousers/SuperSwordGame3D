class_name Arena
extends Node3D
## One fixed arena level: hero vs a boss. Simulation runs at a fixed 60 Hz in _physics_process;
## views only read sim state. Win or death returns to the world map (no gold loss).

const BOUNDS := Rect2(-12, -9, 24, 18)
const BULLET_DAMAGE := 12.0
const SEED := 20261215

var level_id: String
var boss_def: Dictionary = PatternData.BOSS_BILLY
var hero := HeroSim.new()
var boss: BossSim
var field := BulletField.new()
var rng := SimRng.new(SEED ^ 0x5bd1e995)
var state := "fight"     # fight | won | dead
var state_t := 0.0
var entrance_said := false
var _special_queued := false

var cam: FollowCamera
var hero_view: HeroView
var boss_view: BillyView
var bullets: BulletRenderer
var fx: Fx
var hud: Hud
var telegraphs: Array[TelegraphView] = []
var death_panel: Control

func _init(id: String = "billys_camp") -> void:
	level_id = id

func _ready() -> void:
	add_child(Look.make_environment(Color(0.1, 0.12, 0.1), Color(0.55, 0.6, 0.7)))
	add_child(Look.make_sun())
	_build_arena()
	hero.pos = Vector2(0, 6)
	hero.aim = Vector2.UP
	hero_view = HeroView.new(); add_child(hero_view)
	bullets = BulletRenderer.new(); add_child(bullets)
	fx = Fx.new(); add_child(fx)
	cam = FollowCamera.new(); add_child(cam)
	cam.target = hero_view
	cam.distance = 41.0
	cam.bounds = Rect2(-2.0, 1.4, 4.0, 1.0)
	hero_view.sync(hero, 0.0)
	cam.snap_to_target()
	var layer := CanvasLayer.new(); add_child(layer)
	hud = Hud.new(); layer.add_child(hud)
	spawn_boss()

func _build_arena() -> void:
	var fl := PlaneMesh.new(); fl.size = Vector2(70, 50)
	var gm := Look.shader_mat("res://src/game/shaders/ground.gdshader")
	gm.set_shader_parameter("base", Color(0.24, 0.27, 0.18))
	gm.set_shader_parameter("alt", Color(0.28, 0.3, 0.2))
	add_child(Look.mesh(fl, gm, Vector3.ZERO, false))
	# arena floor: slightly darker trodden earth so bolts read clearly
	var inner := PlaneMesh.new(); inner.size = BOUNDS.size
	var im := Look.shader_mat("res://src/game/shaders/ground.gdshader")
	im.set_shader_parameter("base", Color(0.2, 0.19, 0.15))
	im.set_shader_parameter("alt", Color(0.23, 0.21, 0.16))
	add_child(Look.mesh(inner, im, Vector3(0, 0.01, 0), false))
	# low log palisade rim (solid; the hero is clamped to BOUNDS)
	var wood := Look.toon(Color(0.42, 0.29, 0.17))
	var c := BOUNDS.get_center()
	for side in [[Vector3(c.x, 0.3, BOUNDS.position.y - 0.4), Vector3(BOUNDS.size.x + 1.6, 0.6, 0.8)],
			[Vector3(c.x, 0.3, BOUNDS.end.y + 0.4), Vector3(BOUNDS.size.x + 1.6, 0.6, 0.8)],
			[Vector3(BOUNDS.position.x - 0.4, 0.3, c.y), Vector3(0.8, 0.6, BOUNDS.size.y)],
			[Vector3(BOUNDS.end.x + 0.4, 0.3, c.y), Vector3(0.8, 0.6, BOUNDS.size.y)]]:
		add_child(Look.mesh(Look.box(side[1]), wood, side[0]))
	# camp dressing outside the rim
	var tent := Look.toon(Color(0.55, 0.45, 0.3))
	for p in [Vector3(-17, 0, -6), Vector3(17, 0, -4), Vector3(-16, 0, 7)]:
		var t := Look.mesh(Look.cyl(0.0, 2.4, 3.0, 6), tent, p + Vector3(0, 1.5, 0))
		add_child(t)
	var fire := Look.mesh(Look.sphere(0.35, 8), Look.glow(Color(1.0, 0.5, 0.15), 2.5), Vector3(16, 0.3, 6), false)
	add_child(fire)
	var ol := OmniLight3D.new(); ol.position = Vector3(16, 1.2, 6); ol.light_color = Color(1, 0.6, 0.3)
	ol.omni_range = 7.0; ol.light_energy = 1.5
	add_child(ol)

func spawn_boss() -> void:
	if boss_view:
		boss_view.queue_free()
	for t in telegraphs:
		t.queue_free()
	telegraphs.clear()
	field.clear()
	boss = BossSim.new(boss_def, SEED, BOUNDS, Vector2(0, -5))
	boss_view = BillyView.new(); add_child(boss_view)
	boss_view.sync(boss, hero.pos, 0.0)
	state = "fight"
	if not entrance_said:
		entrance_said = true
		Main.instance.say(boss_def.entrance_line)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("special"):
		_special_queued = true

func _gather_input() -> Dictionary:
	var mv := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var aim_point := cam.mouse_ground(get_viewport().get_mouse_position())
	var can_fight := state == "fight"
	var inp := {"move": mv, "aim_point": aim_point,
		"attack": can_fight and Input.is_action_pressed("attack"),
		"special": can_fight and (_special_queued or Input.is_action_just_pressed("special"))}
	_special_queued = false
	return inp

func _physics_process(dt: float) -> void:
	state_t += dt
	if state == "dead":
		return
	hero.defense.god_mode = Main.instance.invulnerable
	for e in hero.step(dt, _gather_input(), [], BOUNDS):
		_on_hero_event(e)
	if state == "fight" and boss:
		for e in boss.step(dt, hero.pos, field):
			_on_boss_event(e)
		if boss.is_dead():
			_win()
	field.step(dt, BOUNDS)
	var r := field.collide_hero(hero.pos, HeroSim.HIT_R, HeroSim.GRAZE_BAND)
	if r.hits > 0:
		var res := hero.defense.take_hit(BULLET_DAMAGE)
		if res.applied:
			hero_view.flash_hit()
			cam.add_trauma(0.45)
			fx.impact(Vector3(hero.pos.x, 0.8, hero.pos.y))
			if res.dead:
				_die()
	if r.grazes.size() > 0 and state != "dead":
		hero.add_grazes(r.grazes.size())
		hero_view.flash_graze()
		for g in r.grazes:
			fx.graze(Vector3(g.x, 0.55, g.y))
	if state == "won" and state_t > 3.2:
		state = "leaving"
		Main.instance.cleared[level_id] = true
		Main.instance.go_map(level_id)

func _on_hero_event(e: Dictionary) -> void:
	if boss == null or boss.is_dead():
		return
	match e.type:
		"swing":
			if hero.sweep_hits(boss.pos, boss.radius):
				_hit_boss(HeroSim.SWEEP_DAMAGE)
		"whirl_start":
			cam.add_trauma(0.2)
		"whirl_tick":
			if hero.whirl_hits(boss.pos, boss.radius):
				_hit_boss(HeroSim.WHIRL_DAMAGE)

func _hit_boss(base: float) -> void:
	var h := CombatMath.roll_direct_hit(base, hero.crit_pts, rng)
	boss.take_damage(h.amount)
	boss_view.flash()
	var toward := (hero.pos - boss.pos).normalized() * boss.radius
	var at := Vector3(boss.pos.x + toward.x, 1.4, boss.pos.y + toward.y)
	fx.impact(at)
	fx.number(at + Vector3(0, 1.4, 0), h.amount, h.crit)
	cam.add_trauma(0.22 if h.crit else 0.12)

func _on_boss_event(e: Dictionary) -> void:
	match e.type:
		"telegraph":
			var tv := TelegraphView.new()
			add_child(tv)
			tv.setup(e.plan, BOUNDS)
			telegraphs.append(tv)
		"phase":
			if e.caption != "":
				Main.instance.say(e.caption)
			cam.add_trauma(0.5)

func _win() -> void:
	state = "won"
	state_t = 0.0
	for p in field.erase_in_circle(Vector2.ZERO, 100.0):
		fx.graze(Vector3(p.x, 0.55, p.y))
	fx.impact(Vector3(boss.pos.x, 1.5, boss.pos.y))
	cam.add_trauma(0.6)
	boss_view.visible = false
	Main.instance.say("%s defeated!" % boss_def.name)

func _die() -> void:
	state = "dead"
	state_t = 0.0
	death_panel = DeathPanel.new()
	hud.add_child(death_panel)

func _process(delta: float) -> void:
	hero_view.sync(hero, delta)
	if boss and boss_view and boss_view.visible:
		boss_view.sync(boss, hero.pos, delta)
	bullets.sync(field)
	var keep: Array[TelegraphView] = []
	for t in telegraphs:
		if t.advance(delta):
			keep.append(t)
		else:
			t.queue_free()
	telegraphs = keep
	hud.sync(hero, boss, boss_def.name)
