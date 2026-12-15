class_name TelegraphView
extends Node3D
## Ground telegraph for one planned attack. Shows exactly what the locked plan will fire.

var plan: Dictionary
var duration := 1.0
var t := 0.0
var mat: ShaderMaterial
const SIZE := 40.0

func setup(p: Dictionary, arena: Rect2) -> void:
	plan = p
	duration = p.telegraph
	var q := PlaneMesh.new(); q.size = Vector2(SIZE, SIZE)
	mat = Look.shader_mat("res://src/game/shaders/telegraph.gdshader")
	mat.set_shader_parameter("size", SIZE)
	var mi := Look.mesh(q, mat, Vector3.ZERO, false)
	add_child(mi)
	var o: Vector2 = p.origin
	match p.type:
		"fan":
			position = Vector3(o.x, 0.04, o.y)
			mat.set_shader_parameter("mode", 0)
			mat.set_shader_parameter("tint", Look.BOLT_COLOR)
			mat.set_shader_parameter("aim", p.aim)
			mat.set_shader_parameter("spread", deg_to_rad(p.spread))
			mat.set_shader_parameter("rays", float(p.count))
			mat.set_shader_parameter("reach", 9.0)
		"ring":
			position = Vector3(o.x, 0.04, o.y)
			mat.set_shader_parameter("mode", 1)
			mat.set_shader_parameter("tint", Look.ORB_COLOR)
		"wall":
			var c := arena.get_center()
			position = Vector3(c.x, 0.04, c.y)
			mat.set_shader_parameter("mode", 2)
			mat.set_shader_parameter("tint", Look.SHARD_COLOR)
			mat.set_shader_parameter("gap_x", p.gap_x - c.x)
			mat.set_shader_parameter("gap_w", p.gap)
			mat.set_shader_parameter("strip_z", p.start_z - c.y + 0.4)
			mat.set_shader_parameter("lane_len", arena.size.y)
			mat.set_shader_parameter("half_w", arena.size.x / 2.0)

## Returns false when finished.
func advance(delta: float) -> bool:
	t += delta
	mat.set_shader_parameter("progress", clampf(t / duration, 0.0, 1.0))
	return t < duration
