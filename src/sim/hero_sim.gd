class_name HeroSim
extends RefCounted
## Hero movement, sword sweep and Whirlwind special. Scene-free; the view reads its state.
## Never slows or freezes movement for impact.

const SPEED := 6.0
const BODY_R := 0.35        # collision with map solids
const HIT_R := 0.15         # bullet hitbox (small, shown by the hitbox cue)
const GRAZE_BAND := 0.75    # extra distance that counts as a graze

# Sword sweep
const SWEEP_REACH := 2.3
const SWEEP_HALF_ANGLE := deg_to_rad(60.0)
const SWEEP_TIME := 0.16
const SWEEP_COOLDOWN := 0.34
const SWEEP_DAMAGE := 14.0
# Whirlwind
const WHIRL_TIME := 0.7
const WHIRL_TICK := 0.14
const WHIRL_RADIUS := 2.8
const WHIRL_DAMAGE := 10.0
const SPECIAL_COOLDOWN := 7.0
const GRAZE_CHARGE := 0.35  # seconds of special cooldown removed per graze

var pos := Vector2.ZERO
var aim := Vector2.UP       # unit vector on the ground plane (x, z)
var crit_pts := 10.0
var defense := Defense.new()

var swing_t := -1.0         # >= 0 while a sweep is active
var swing_dir := Vector2.UP
var attack_cd := 0.0
var swing_id := 0           # increments per sweep; targets are hit once per id
var whirl_t := -1.0
var whirl_tick_t := 0.0
var special_cd := 0.0

## input: {"move": Vector2, "aim_point": Vector2, "attack": bool, "special": bool}
## Returns events: Array of {"type": "swing"|"whirl_start"|"whirl_tick", ...}
func step(dt: float, input: Dictionary, solids: Array, bounds: Rect2) -> Array:
	var ev: Array = []
	var mv: Vector2 = input.get("move", Vector2.ZERO)
	if mv.length() > 1.0:
		mv = mv.normalized()
	pos = MapCollision.resolve(pos + mv * SPEED * dt, BODY_R, solids, bounds)
	var ap: Vector2 = input.get("aim_point", pos + aim)
	if ap.distance_to(pos) > 0.05:
		aim = (ap - pos).normalized()

	defense.step(dt)
	attack_cd = maxf(0.0, attack_cd - dt)
	special_cd = maxf(0.0, special_cd - dt)
	if swing_t >= 0.0:
		swing_t += dt
		if swing_t > SWEEP_TIME:
			swing_t = -1.0
	if whirl_t >= 0.0:
		whirl_t += dt
		whirl_tick_t += dt
		if whirl_tick_t >= WHIRL_TICK:
			whirl_tick_t -= WHIRL_TICK
			ev.append({"type": "whirl_tick"})
		if whirl_t > WHIRL_TIME:
			whirl_t = -1.0

	if input.get("special", false) and special_cd <= 0.0 and whirl_t < 0.0:
		whirl_t = 0.0
		whirl_tick_t = 0.0
		special_cd = SPECIAL_COOLDOWN
		ev.append({"type": "whirl_start"})
		ev.append({"type": "whirl_tick"})
	elif input.get("attack", false) and attack_cd <= 0.0 and whirl_t < 0.0:
		swing_t = 0.0
		swing_dir = aim
		swing_id += 1
		attack_cd = SWEEP_COOLDOWN
		ev.append({"type": "swing", "dir": swing_dir, "id": swing_id})
	return ev

func add_grazes(n: int) -> void:
	special_cd = maxf(0.0, special_cd - GRAZE_CHARGE * n)

func special_ready_frac() -> float:
	return 1.0 - special_cd / SPECIAL_COOLDOWN

func sweep_hits(target: Vector2, target_r: float) -> bool:
	return CombatMath.circle_in_wedge(pos, swing_dir, SWEEP_REACH, SWEEP_HALF_ANGLE, target, target_r)

func whirl_hits(target: Vector2, target_r: float) -> bool:
	return pos.distance_to(target) <= WHIRL_RADIUS + target_r
