class_name BulletRenderer
extends Node3D
## Draws a BulletField with one MultiMesh per style. Distinct silhouettes per pattern:
## bolts are stretched along travel, orbs are round, shards are diamonds.

var layers: Array[MultiMeshInstance3D] = []
const HEIGHT := 0.55
const VIS_SCALE := 1.35  # visuals a bit larger than hitboxes; the hero hitbox is the small dot

func _ready() -> void:
	var colors := [Look.BOLT_COLOR, Look.ORB_COLOR, Look.SHARD_COLOR]
	var meshes: Array[Mesh] = [Look.sphere(1.0, 10), Look.sphere(1.0, 12), _diamond()]
	for i in 3:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[i]
		mm.instance_count = BulletField.CAPACITY
		mm.visible_instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := Look.shader_mat("res://src/game/shaders/bullet.gdshader")
		mat.set_shader_parameter("tint", colors[i])
		mmi.material_override = mat
		add_child(mmi)
		layers.append(mmi)

static func _diamond() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(0, 0.8, 0); var bot := Vector3(0, -0.8, 0)
	var ring := [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)]
	for i in 4:
		var a: Vector3 = ring[i]; var b: Vector3 = ring[(i + 1) % 4]
		st.add_vertex(top); st.add_vertex(b); st.add_vertex(a)
		st.add_vertex(bot); st.add_vertex(a); st.add_vertex(b)
	st.generate_normals()
	return st.commit()

func sync(f: BulletField) -> void:
	var n := [0, 0, 0]
	for i in f.count:
		var s := f.style[i]
		var mm := layers[s].multimesh
		var r := f.radius[i] * VIS_SCALE
		var p := f.pos[i]
		var basis: Basis
		if s == PatternData.STYLE_BOLT:
			var v := f.vel[i]
			var yaw := atan2(v.x, v.y)
			basis = Basis(Vector3.UP, yaw).scaled(Vector3(r, r, r * 2.4))
		elif s == PatternData.STYLE_SHARD:
			basis = Basis.from_scale(Vector3(r * 1.2, r * 1.4, r * 1.2))
		else:
			basis = Basis.from_scale(Vector3(r, r, r))
		mm.set_instance_transform(n[s], Transform3D(basis, Vector3(p.x, HEIGHT, p.y)))
		n[s] += 1
	for s in 3:
		layers[s].multimesh.visible_instance_count = n[s]
