class_name BillyView
extends Node3D
## Placeholder Billy the ogre. Model slot: assets/models/billy.glb. Stays upright when hit; no idle motion.

var _mats: Array[StandardMaterial3D] = []
var _flash := 0.0

func _ready() -> void:
	var skin := Look.toon(Color(0.45, 0.6, 0.3))
	var cloth := Look.toon(Color(0.45, 0.3, 0.18))
	_mats = [skin, cloth]
	var torso := CapsuleMesh.new(); torso.radius = 1.0; torso.height = 2.6
	add_child(Look.mesh(torso, skin, Vector3(0, 1.3, 0)))
	add_child(Look.mesh(Look.cyl(1.05, 1.1, 0.8, 14), cloth, Vector3(0, 0.75, 0)))
	add_child(Look.mesh(Look.sphere(0.6), skin, Vector3(0, 2.85, -0.1)))
	var eye := Look.glow(Color(1.0, 0.85, 0.3), 1.5)
	add_child(Look.mesh(Look.sphere(0.09, 8), eye, Vector3(-0.22, 2.95, 0.43), false))
	add_child(Look.mesh(Look.sphere(0.09, 8), eye, Vector3(0.22, 2.95, 0.43), false))
	var club := Look.mesh(Look.cyl(0.32, 0.14, 2.0), Look.toon(Color(0.4, 0.27, 0.15)), Vector3(1.35, 1.6, 0.2))
	club.rotation_degrees = Vector3(25, 0, -20)
	add_child(club)
	for x in [-0.5, 0.5]:
		add_child(Look.mesh(Look.cyl(0.32, 0.35, 0.7), skin, Vector3(x, 0.3, 0)))

func flash() -> void:
	_flash = 0.08

func sync(sim: BossSim, hero_pos: Vector2, delta: float) -> void:
	position = Vector3(sim.pos.x, 0, sim.pos.y)
	var to := hero_pos - sim.pos
	if to.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(to.x, to.y), 1.0 - exp(-4.0 * delta))
	_flash = maxf(0.0, _flash - delta)
	for m in _mats:
		m.emission_enabled = _flash > 0.0
		m.emission = Color(1, 0.95, 0.85)
		m.emission_energy_multiplier = 1.2
