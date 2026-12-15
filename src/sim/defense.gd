class_name Defense
extends RefCounted
## Hero defense stack for milestone 1: Barrier, then HP. Barrier refills only after a quiet gap.
## Resistance and Last Stand slot in here later (roadmap 2).

var max_hp := 100.0
var hp := 100.0
var max_barrier := 25.0
var barrier := 25.0
var refill_delay := 3.0
var refill_rate := 12.0
var invuln_after_hit := 1.0
var quiet := 0.0
var invuln := 0.0
var god_mode := false

func reset() -> void:
	hp = max_hp
	barrier = max_barrier
	quiet = 0.0
	invuln = 0.0

func is_dead() -> bool:
	return hp <= 0.0

## Returns {applied:bool, to_barrier:float, to_hp:float, dead:bool}.
func take_hit(amount: float) -> Dictionary:
	var out := {"applied": false, "to_barrier": 0.0, "to_hp": 0.0, "dead": false}
	if invuln > 0.0 or is_dead():
		return out
	out.applied = true
	quiet = 0.0
	invuln = invuln_after_hit
	var b: float = minf(barrier, amount)
	barrier -= b
	out.to_barrier = b
	var rest: float = amount - b
	if god_mode:
		rest = 0.0
	hp = maxf(0.0, hp - rest)
	out.to_hp = rest
	out.dead = hp <= 0.0
	return out

func step(dt: float) -> void:
	invuln = maxf(0.0, invuln - dt)
	quiet += dt
	if quiet >= refill_delay and barrier < max_barrier:
		barrier = minf(max_barrier, barrier + refill_rate * dt)
