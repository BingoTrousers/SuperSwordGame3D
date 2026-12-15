class_name SimRng
extends RefCounted
## Deterministic xorshift32 RNG. All simulation randomness goes through this, never randf().

var state: int

func _init(seed_value: int = 1) -> void:
	state = seed_value & 0xFFFFFFFF
	if state == 0:
		state = 0x9E3779B9

func next_u32() -> int:
	var x := state
	x ^= (x << 13) & 0xFFFFFFFF
	x ^= x >> 17
	x ^= (x << 5) & 0xFFFFFFFF
	state = x & 0xFFFFFFFF
	return state

## Float in [0, 1).
func next_float() -> float:
	return float(next_u32()) / 4294967296.0

func range_f(lo: float, hi: float) -> float:
	return lo + (hi - lo) * next_float()
