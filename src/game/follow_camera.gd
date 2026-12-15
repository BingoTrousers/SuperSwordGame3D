class_name FollowCamera
extends Camera3D
## 3/4 top-down camera: narrow-FOV perspective, fixed pitch, smooth follow, clamped to bounds.
## Shake is a small positional offset only; it never touches the simulation.

const PITCH_DEG := 58.0
var distance := 30.0
const SMOOTH := 5.0          # higher = tighter follow
const MAX_SHAKE := 0.18

var target: Node3D
var bounds := Rect2(-1000, -1000, 2000, 2000)  # clamp area for the look-at point (x, z)
var hold := false            # true: stay still until released
var _focus := Vector3.ZERO
var _trauma := 0.0
var _shake_t := 0.0

func _ready() -> void:
	fov = 30.0
	near = 1.0
	far = 120.0
	rotation_degrees = Vector3(-PITCH_DEG, 0, 0)

func snap_to_target() -> void:
	if target:
		_focus = _clamped(target.global_position)
		_apply(Vector3.ZERO)

func add_trauma(a: float) -> void:
	_trauma = minf(1.0, _trauma + a)

func _clamped(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, bounds.position.x, bounds.end.x), 0.0, clampf(p.z, bounds.position.y, bounds.end.y))

func _process(delta: float) -> void:
	if target and not hold:
		var goal := _clamped(target.global_position)
		_focus = _focus.lerp(goal, 1.0 - exp(-SMOOTH * delta))
	var off := Vector3.ZERO
	if _trauma > 0.0:
		_shake_t += delta * 40.0
		var s := _trauma * _trauma * MAX_SHAKE
		off = Vector3(sin(_shake_t * 1.3) * s, 0.0, cos(_shake_t * 1.7) * s)
		_trauma = maxf(0.0, _trauma - delta * 2.5)
	_apply(off)

func _apply(off: Vector3) -> void:
	var back := Vector3(0, sin(deg_to_rad(PITCH_DEG)), cos(deg_to_rad(PITCH_DEG))) * distance
	global_position = _focus + back + off

## Ground-plane point under the mouse (y = 0), as Vector2(x, z).
func mouse_ground(mouse: Vector2) -> Vector2:
	var o := project_ray_origin(mouse)
	var d := project_ray_normal(mouse)
	if absf(d.y) < 0.0001:
		return Vector2(o.x, o.z)
	var t := -o.y / d.y
	var p := o + d * t
	return Vector2(p.x, p.z)
