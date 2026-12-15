class_name WorldMap
extends Node3D
## Prototype world map: walk with WASD between glowing level nodes; E or click when near to enter.
## Movement and collision use the same scene-free sim as the arena (HeroSim + MapCollision).

const NEAR_DIST := 2.4

var hero := HeroSim.new()
var solids: Array = []
var hero_view: HeroView
var cam: FollowCamera
var nodes: Array = []          # {data, ring_mat, light, label, beam_mat}
var near_id := ""
var _from := ""
var _hold_origin := Vector2.ZERO
var _click_queued := false
var _enter_queued := false

func _init(from_node: String = "") -> void:
	_from = from_node

func _ready() -> void:
	add_child(Look.make_environment(Color(0.42, 0.62, 0.78), Color(0.6, 0.65, 0.75)))
	add_child(Look.make_sun())
	_build_ground()
	_build_props()
	_build_nodes()
	hero.pos = WorldMapData.HERO_START
	if _from != "":
		for n in WorldMapData.NODES:
			if n.id == _from:
				hero.pos = n.pos + Vector2(0, 3.2)
	hero.pos = MapCollision.resolve(hero.pos, HeroSim.BODY_R, solids, WorldMapData.BOUNDS)
	hero.aim = Vector2.DOWN
	hero_view = HeroView.new(); add_child(hero_view)
	hero_view.meter.visible = false
	hero_view.sync(hero, 0.0)
	cam = FollowCamera.new(); add_child(cam)
	cam.target = hero_view
	var b := WorldMapData.BOUNDS
	cam.bounds = Rect2(b.position.x + 12, b.position.y + 6, b.size.x - 24, b.size.y - 14)
	cam.snap_to_target()
	if _from != "":
		# after a fight, hold the camera still until the hero walks clear
		cam.hold = true
		_hold_origin = hero.pos

func _build_ground() -> void:
	var b := WorldMapData.BOUNDS
	var pm := PlaneMesh.new(); pm.size = b.size + Vector2(30, 30)
	var gm := Look.shader_mat("res://src/game/shaders/ground.gdshader")
	gm.set_shader_parameter("base", Color(0.27, 0.4, 0.2))
	gm.set_shader_parameter("alt", Color(0.32, 0.45, 0.22))
	add_child(Look.mesh(pm, gm, Vector3(b.get_center().x, 0, b.get_center().y), false))

func _solid_circle(c: Vector2, r: float) -> void:
	solids.append({"kind": "circle", "c": c, "r": r})

func _clear_of_features(p: Vector2, gap: float) -> bool:
	# keep nodes and the start spot clear, including the camera side (+z) so tall props never hide the hero
	var spots: Array = [WorldMapData.HERO_START]
	for n in WorldMapData.NODES:
		spots.append(n.pos)
	for s in spots:
		if p.distance_to(s) < gap + 2.5 or p.distance_to(s + Vector2(0, 3.0)) < gap + 2.5: return false
	if p.distance_to(WorldMapData.POND.c) < WorldMapData.POND.r + gap: return false
	if p.distance_to(WorldMapData.CAVE_ROCK.c) < WorldMapData.CAVE_ROCK.r + gap: return false
	for t in WorldMapData.TENTS:
		if p.distance_to(t) < 3.0 + gap: return false
	return true

func _build_props() -> void:
	var rng := SimRng.new(WorldMapData.SEED)
	var b := WorldMapData.BOUNDS
	# pond (solid)
	var pond: Dictionary = WorldMapData.POND
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.2, 0.45, 0.7, 0.85); water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.15; water.metallic_specular = 0.8
	add_child(Look.mesh(Look.cyl(pond.r, pond.r, 0.05, 32), water, Vector3(pond.c.x, 0.03, pond.c.y), false))
	add_child(Look.mesh(Look.cyl(pond.r + 0.35, pond.r + 0.45, 0.04, 32), Look.toon(Color(0.5, 0.45, 0.35)), Vector3(pond.c.x, 0.015, pond.c.y), false))
	_solid_circle(pond.c, pond.r)
	# Old Man's Cave: rock mound with a dark mouth (solid)
	var rock := Look.toon(Color(0.45, 0.43, 0.42))
	var cr: Dictionary = WorldMapData.CAVE_ROCK
	var mound := Look.mesh(Look.sphere(cr.r, 10), rock, Vector3(cr.c.x, 0.4, cr.c.y))
	mound.scale = Vector3(1.3, 0.85, 1.0)
	add_child(mound)
	var mouth := StandardMaterial3D.new(); mouth.albedo_color = Color(0.04, 0.03, 0.04)
	mouth.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var m := Look.mesh(Look.sphere(1.1, 10), mouth, Vector3(cr.c.x, 0.5, cr.c.y + cr.r * 0.9), false)
	m.scale = Vector3(1.0, 1.0, 0.35)
	add_child(m)
	solids.append({"kind": "rect", "rect": Rect2(cr.c.x - cr.r * 1.3, cr.c.y - cr.r, cr.r * 2.6, cr.r * 1.8)})
	# Billy's Camp tents (solid) and crates/barrels (walk-through)
	var tent := Look.toon(Color(0.55, 0.45, 0.3))
	for t in WorldMapData.TENTS:
		add_child(Look.mesh(Look.cyl(0.0, 1.8, 2.4, 6), tent, Vector3(t.x, 1.2, t.y)))
		_solid_circle(t, 1.5)
	var crate := Look.toon(Color(0.6, 0.44, 0.25))
	for p in [Vector2(25, 9), Vector2(29.5, 10.5), Vector2(22, 3.5)]:
		add_child(Look.mesh(Look.box(Vector3(0.7, 0.7, 0.7)), crate, Vector3(p.x, 0.35, p.y)))
	for p in [Vector2(30, 3), Vector2(24.5, 10)]:
		add_child(Look.mesh(Look.cyl(0.32, 0.32, 0.8, 10), Look.toon(Color(0.5, 0.33, 0.2)), Vector3(p.x, 0.4, p.y)))
	# trees: denser toward the forest node (north-east), solid trunks only
	var trunk := Look.toon(Color(0.4, 0.27, 0.16))
	var leaf_a := Look.toon(Color(0.2, 0.42, 0.2))
	var leaf_b := Look.toon(Color(0.16, 0.36, 0.22))
	var placed := 0
	var tries := 0
	while placed < 70 and tries < 2000:
		tries += 1
		var p := Vector2(rng.range_f(b.position.x + 1, b.end.x - 1), rng.range_f(b.position.y + 1, b.end.y - 1))
		var forest_bias := p.distance_to(Vector2(10, -14)) < 13.0
		if not forest_bias and rng.next_float() < 0.55:
			continue
		if not _clear_of_features(p, 2.0):
			continue
		var h := rng.range_f(2.2, 3.4)
		add_child(Look.mesh(Look.cyl(0.22, 0.3, h * 0.45, 8), trunk, Vector3(p.x, h * 0.225, p.y)))
		var leaf := leaf_a if placed % 2 == 0 else leaf_b
		var w := rng.range_f(1.1, 1.5)
		add_child(Look.mesh(Look.cyl(0.0, w, h * 0.6, 7), leaf, Vector3(p.x, h * 0.35 + h * 0.3, p.y)))
		add_child(Look.mesh(Look.cyl(0.0, w * 0.72, h * 0.5, 7), leaf, Vector3(p.x, h * 0.75 + h * 0.25, p.y)))
		_solid_circle(p, 0.35)
		placed += 1
	# boulders (solid), bushes and small stones (walk-through)
	for i in 14:
		var p := Vector2(rng.range_f(b.position.x + 2, b.end.x - 2), rng.range_f(b.position.y + 2, b.end.y - 2))
		if not _clear_of_features(p, 1.5): continue
		var r := rng.range_f(0.6, 1.1)
		var bo := Look.mesh(Look.sphere(r, 7), rock, Vector3(p.x, r * 0.5, p.y))
		bo.scale = Vector3(1.2, 0.8, 1.0)
		add_child(bo)
		_solid_circle(p, r * 1.1)
	var bush := Look.toon(Color(0.28, 0.5, 0.22))
	for i in 40:
		var p := Vector2(rng.range_f(b.position.x + 1, b.end.x - 1), rng.range_f(b.position.y + 1, b.end.y - 1))
		if not _clear_of_features(p, 0.5): continue
		var bu := Look.mesh(Look.sphere(rng.range_f(0.4, 0.65), 8), bush, Vector3(p.x, 0.25, p.y))
		bu.scale = Vector3(1.2, 0.75, 1.2)
		add_child(bu)
	var pebble := Look.toon(Color(0.55, 0.53, 0.5))
	for i in 30:
		var p := Vector2(rng.range_f(b.position.x + 1, b.end.x - 1), rng.range_f(b.position.y + 1, b.end.y - 1))
		add_child(Look.mesh(Look.sphere(rng.range_f(0.12, 0.22), 6), pebble, Vector3(p.x, 0.06, p.y), false))

func _build_nodes() -> void:
	for n in WorldMapData.NODES:
		var root := Node3D.new(); root.position = Vector3(n.pos.x, 0, n.pos.y); add_child(root)
		var col: Color = n.color
		if Main.instance and Main.instance.cleared.has(n.id):
			col = Color(1.0, 0.85, 0.4)
		root.add_child(_pedestal())
		var ring_mat := Look.glow(col, 1.4)
		var torus := TorusMesh.new(); torus.inner_radius = 0.95; torus.outer_radius = 1.12; torus.rings = 32
		root.add_child(Look.mesh(torus, ring_mat, Vector3(0, 0.3, 0), false))
		var beam_mat := Look.glow(col, 0.9, 0.14)
		beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		root.add_child(Look.mesh(Look.cyl(0.8, 0.95, 3.0, 20), beam_mat, Vector3(0, 1.6, 0), false))
		var light := OmniLight3D.new(); light.position = Vector3(0, 1.2, 0); light.light_color = col
		light.omni_range = 5.0; light.light_energy = 1.0
		root.add_child(light)
		var label := Label3D.new()
		label.text = n.name
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.fixed_size = true; label.pixel_size = 0.0009; label.font_size = 30
		label.outline_size = 10; label.outline_modulate = Color(0.04, 0.03, 0.06)
		label.position = Vector3(0, 3.7, 0)
		label.no_depth_test = true
		root.add_child(label)
		nodes.append({"data": n, "ring_mat": ring_mat, "beam_mat": beam_mat, "light": light, "label": label, "col": col})

## Blender-built pedestal (blender/make_node_pedestal.py); falls back to a primitive if missing.
func _pedestal() -> Node3D:
	const PATH := "res://assets/models/node_pedestal.glb"
	if ResourceLoader.exists(PATH):
		return load(PATH).instantiate()
	return Look.mesh(Look.cyl(1.25, 1.4, 0.2, 24), Look.toon(Color(0.5, 0.48, 0.45)), Vector3(0, 0.1, 0))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_enter_queued = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var g := cam.mouse_ground(event.position)
		for n in WorldMapData.NODES:
			if g.distance_to(n.pos) < 1.8:
				if hero.pos.distance_to(n.pos) <= NEAR_DIST + 0.6:
					_enter_queued = true
				else:
					Main.instance.say("Walk closer to enter.")

func _physics_process(dt: float) -> void:
	var mv := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var aim_pt := hero.pos + (mv if mv.length() > 0.1 else hero.aim)
	hero.step(dt, {"move": mv, "aim_point": aim_pt}, solids, WorldMapData.BOUNDS)
	if cam.hold and hero.pos.distance_to(_hold_origin) > 2.5:
		cam.hold = false
	near_id = ""
	for n in WorldMapData.NODES:
		if hero.pos.distance_to(n.pos) <= NEAR_DIST:
			near_id = n.id
	if _enter_queued and near_id != "":
		_enter(near_id)
	_enter_queued = false

func _enter(id: String) -> void:
	for n in WorldMapData.NODES:
		if n.id != id: continue
		if n.action == "arena":
			Main.instance.go_arena(id)
		else:
			Main.instance.say(n.text)

func _process(delta: float) -> void:
	hero_view.sync(hero, delta)
	for nd in nodes:
		var near: bool = nd.data.id == near_id
		var target_e := 1.8 if near else 1.0
		nd.light.light_energy = lerpf(nd.light.light_energy, target_e, 1.0 - exp(-8.0 * delta))
		nd.label.text = nd.data.name + ("\nE or click to enter" if near else "")
