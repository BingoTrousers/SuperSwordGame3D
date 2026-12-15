class_name HeroView
extends Node3D
## Placeholder hero built from primitives. Model slot: assets/models/hero.glb (see docs/assets.md).
## No idle motion: the body only turns to face the aim and the sword only moves when swinging.

var body: Node3D
var sword_pivot: Node3D
var meter: MeshInstance3D
var meter_mat: ShaderMaterial
var _flash := 0.0
var _flash_mats: Array[StandardMaterial3D] = []
var _graze_flash := 0.0
var trail: MeshInstance3D
var trail_mat: StandardMaterial3D
var whirl_ring: MeshInstance3D

func _ready() -> void:
	body = Node3D.new(); add_child(body)
	var tunic := Look.toon(Look.HERO_COLOR)
	var skin := Look.toon(Look.SKIN)
	_flash_mats = [tunic, skin]
	var torso := CapsuleMesh.new(); torso.radius = 0.32; torso.height = 1.0
	body.add_child(Look.mesh(torso, tunic, Vector3(0, 0.55, 0)))
	body.add_child(Look.mesh(Look.sphere(0.26), skin, Vector3(0, 1.28, 0)))
	var hair := Look.toon(Color(0.35, 0.22, 0.12))
	body.add_child(Look.mesh(Look.sphere(0.27), hair, Vector3(0, 1.36, 0.05)))
	sword_pivot = Node3D.new(); sword_pivot.position = Vector3(0, 0.7, 0); body.add_child(sword_pivot)
	var blade := Look.mesh(Look.box(Vector3(0.09, 0.04, 1.05)), Look.toon(Color(0.85, 0.9, 0.98), 0.25), Vector3(0.38, 0, -0.75))
	sword_pivot.add_child(blade)
	sword_pivot.add_child(Look.mesh(Look.box(Vector3(0.32, 0.06, 0.07)), Look.toon(Color(0.75, 0.6, 0.2)), Vector3(0.38, 0, -0.2)))
	sword_pivot.rotation.y = deg_to_rad(-50)
	# hitbox cue: a small bright dot with a dark rim, drawn on top of everything
	var dot_mat := Look.glow(Color(1, 1, 1), 1.4)
	dot_mat.no_depth_test = true; dot_mat.render_priority = 10
	var rim_mat := StandardMaterial3D.new()
	rim_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim_mat.albedo_color = Color(0.05, 0.05, 0.1); rim_mat.no_depth_test = true; rim_mat.render_priority = 9
	add_child(Look.mesh(Look.sphere(HeroSim.HIT_R + 0.05, 10), rim_mat, Vector3(0, 0.8, 0), false))
	add_child(Look.mesh(Look.sphere(HeroSim.HIT_R, 10), dot_mat, Vector3(0, 0.8, 0), false))
	# special meter ring on the ground
	var q := PlaneMesh.new(); q.size = Vector2(2.2, 2.2)
	meter_mat = Look.shader_mat("res://src/game/shaders/meter_ring.gdshader")
	meter = Look.mesh(q, meter_mat, Vector3(0, 0.03, 0), false)
	add_child(meter)
	# swing trail: a flat wedge fan mesh, shown only during a swing
	trail_mat = Look.glow(Color(0.85, 0.95, 1.0), 1.3, 0.0)
	trail = Look.mesh(_wedge_mesh(HeroSim.SWEEP_REACH, HeroSim.SWEEP_HALF_ANGLE), trail_mat, Vector3(0, 0.55, 0), false)
	add_child(trail)
	whirl_ring = Look.mesh(_wedge_mesh(HeroSim.WHIRL_RADIUS, PI), Look.glow(Look.GRAZE_COLOR, 1.2, 0.0), Vector3(0, 0.5, 0), false)
	add_child(whirl_ring)

static func _wedge_mesh(reach: float, half: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 24
	var inner := reach * 0.35
	for i in segs:
		var a0 := -half + 2.0 * half * i / segs
		var a1 := -half + 2.0 * half * (i + 1) / segs
		# ground angle 0 points along -z (forward); x = sin, z = -cos
		var p0 := Vector3(sin(a0), 0, -cos(a0)); var p1 := Vector3(sin(a1), 0, -cos(a1))
		st.add_vertex(p0 * inner); st.add_vertex(p1 * reach); st.add_vertex(p0 * reach)
		st.add_vertex(p0 * inner); st.add_vertex(p1 * inner); st.add_vertex(p1 * reach)
	return st.commit()

func flash_hit() -> void:
	_flash = 0.12

func flash_graze() -> void:
	_graze_flash = 1.0

func sync(sim: HeroSim, delta: float) -> void:
	position = Vector3(sim.pos.x, 0, sim.pos.y)
	# face aim: aim (x, z) -> yaw where forward is -z
	body.rotation.y = atan2(-sim.aim.x, -sim.aim.y)
	trail.rotation.y = atan2(-sim.swing_dir.x, -sim.swing_dir.y)
	if sim.swing_t >= 0.0:
		var k := sim.swing_t / HeroSim.SWEEP_TIME
		sword_pivot.rotation.y = deg_to_rad(lerpf(70.0, -70.0, k))
		trail_mat.albedo_color.a = 0.55 * (1.0 - k)
	else:
		sword_pivot.rotation.y = move_toward(sword_pivot.rotation.y, deg_to_rad(-50), delta * 8.0)
		trail_mat.albedo_color.a = 0.0
	var wm: StandardMaterial3D = whirl_ring.material_override
	if sim.whirl_t >= 0.0:
		body.rotation.y += sim.whirl_t * TAU * 3.0
		wm.albedo_color.a = 0.35
		whirl_ring.rotation.y = sim.whirl_t * TAU * 3.0
	else:
		wm.albedo_color.a = 0.0
	meter_mat.set_shader_parameter("fill", sim.special_ready_frac())
	meter_mat.set_shader_parameter("ready", 1.0 if sim.special_cd <= 0.0 else 0.0)
	_graze_flash = maxf(0.0, _graze_flash - delta * 4.0)
	meter_mat.set_shader_parameter("flash", _graze_flash)
	_flash = maxf(0.0, _flash - delta)
	var inv := sim.defense.invuln > 0.0
	for m in _flash_mats:
		m.emission_enabled = _flash > 0.0
		m.emission = Color(1, 1, 1)
		m.emission_energy_multiplier = 2.0
	# blink while invulnerable after a hit so the state is readable
	body.visible = not inv or int(sim.defense.invuln * 14.0) % 2 == 0
