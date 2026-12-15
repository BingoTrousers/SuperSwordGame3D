class_name CombatMath
extends RefCounted
## Pure combat rules: crits, hit shapes.

const CRIT_MULT := 1.75
const CRIT_CAP_PTS := 75.0

## Direct hit. Returns {amount:int, crit:bool}. DoT ticks must not call this (they never crit).
static func roll_direct_hit(base: float, crit_pts: float, rng: SimRng) -> Dictionary:
	var chance: float = clampf(crit_pts, 0.0, CRIT_CAP_PTS) / 100.0
	var crit := rng.next_float() < chance
	var amount := base * (CRIT_MULT if crit else 1.0)
	return {"amount": int(round(amount)), "crit": crit}

## True if a circle (target, target_r) overlaps a wedge from origin along dir.
static func circle_in_wedge(origin: Vector2, dir: Vector2, reach: float, half_angle: float, target: Vector2, target_r: float) -> bool:
	var to := target - origin
	var d := to.length()
	if d > reach + target_r:
		return false
	if d <= target_r:
		return true
	var ang := absf(dir.angle_to(to))
	# widen the wedge by the angular size of the target
	var pad := asin(clampf(target_r / d, 0.0, 1.0))
	return ang <= half_angle + pad
