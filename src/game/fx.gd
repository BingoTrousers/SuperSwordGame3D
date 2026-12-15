class_name Fx
extends Node3D
## Pooled hit-feel effects: impact sparks, damage numbers, graze sparks.
## Visual only; never changes simulation timing.

const NUM_POOL := 24
const SPARK_POOL := 10

var _nums: Array[Label3D] = []
var _num_t: PackedFloat32Array
var _num_i := 0
var _sparks: Array[CPUParticles3D] = []
var _spark_i := 0
var _grazes: Array[CPUParticles3D] = []
var _graze_i := 0

func _ready() -> void:
	_num_t.resize(NUM_POOL)
	for i in NUM_POOL:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0008
		l.font_size = 34
		l.outline_size = 10
		l.outline_modulate = Color(0.05, 0.03, 0.08)
		l.visible = false
		l.render_priority = 20
		l.outline_render_priority = 19
		add_child(l)
		_nums.append(l)
	for i in SPARK_POOL:
		_sparks.append(_make_particles(Color(1.0, 0.85, 0.5), 18, 5.0, 0.35))
		_grazes.append(_make_particles(Look.GRAZE_COLOR, 6, 2.5, 0.25))

func _make_particles(c: Color, amount: int, speed: float, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.amount = amount
	p.lifetime = life
	p.explosiveness = 1.0
	p.direction = Vector3(0, 1, 0)
	p.spread = 80.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9.0, 0)
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.12
	var grad := Gradient.new()
	grad.set_color(0, Color(c.r, c.g, c.b, 1.0)); grad.set_color(1, Color(c.r, c.g, c.b, 0.0))
	p.color_ramp = grad
	var m := Look.sphere(1.0, 6)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(2.5, 2.5, 2.5)
	m.material = mat
	p.mesh = m
	add_child(p)
	return p

func impact(at: Vector3) -> void:
	var p := _sparks[_spark_i]; _spark_i = (_spark_i + 1) % SPARK_POOL
	p.global_position = at
	p.restart()

func graze(at: Vector3) -> void:
	var p := _grazes[_graze_i]; _graze_i = (_graze_i + 1) % SPARK_POOL
	p.global_position = at
	p.restart()

func number(at: Vector3, amount: int, crit: bool) -> void:
	var l := _nums[_num_i]
	_num_t[_num_i] = 0.0
	_num_i = (_num_i + 1) % NUM_POOL
	l.text = str(amount) + ("!" if crit else "")
	l.modulate = Look.CRIT_COLOR if crit else Color(1, 1, 1)
	l.font_size = 44 if crit else 34
	l.global_position = at + Vector3(float(_num_i % 3 - 1) * 0.25, 0, 0)
	l.visible = true

func _process(delta: float) -> void:
	for i in NUM_POOL:
		var l := _nums[i]
		if not l.visible:
			continue
		_num_t[i] += delta
		var k := _num_t[i] / 0.8
		l.position.y += delta * 1.6
		l.modulate.a = 1.0 - clampf((k - 0.6) / 0.4, 0.0, 1.0)
		if k >= 1.0:
			l.visible = false
