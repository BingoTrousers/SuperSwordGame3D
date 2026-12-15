class_name Look
extends RefCounted
## Shared visual setup: palette, environment, lights, toon materials. One place to tune the look.

const HERO_COLOR := Color(0.25, 0.48, 0.95)
const SKIN := Color(0.96, 0.8, 0.66)
const BOLT_COLOR := Color(1.0, 0.42, 0.18)
const ORB_COLOR := Color(1.0, 0.3, 0.85)
const SHARD_COLOR := Color(0.3, 0.95, 1.0)
const GRAZE_COLOR := Color(0.55, 1.0, 0.95)
const CRIT_COLOR := Color(1.0, 0.6, 0.1)

static func make_environment(sky_top: Color, ground_ambient: Color) -> WorldEnvironment:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky_top
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ground_ambient
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.set_glow_level(0, 0.0); env.set_glow_level(1, 1.0); env.set_glow_level(2, 0.6)
	env.set_glow_level(3, 0.3); env.set_glow_level(4, 0.0)
	var we := WorldEnvironment.new()
	we.environment = env
	return we

static func make_sun() -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-55, -35, 0)
	l.light_color = Color(1.0, 0.95, 0.85)
	l.light_energy = 1.1
	l.shadow_enabled = true
	l.shadow_blur = 1.5
	l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	l.directional_shadow_max_distance = 60.0
	l.shadow_opacity = 0.6
	return l

static func toon(c: Color, emission: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 1.0
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	return m

static func glow(c: Color, energy: float = 2.0, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(c.r * energy, c.g * energy, c.b * energy, alpha)
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m

static func mesh(m: Mesh, mat: Material, pos := Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func sphere(r: float, segs := 12) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0
	s.radial_segments = segs; s.rings = max(4, segs / 2)
	return s

static func cyl(top: float, bottom: float, h: float, segs := 10) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = top; c.bottom_radius = bottom; c.height = h
	c.radial_segments = segs; c.rings = 1
	return c

static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new(); b.size = size
	return b

static func shader_mat(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	return m
