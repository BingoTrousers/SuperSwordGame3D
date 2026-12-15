extends RefCounted

const ARENA := Rect2(-12, -9, 24, 18)

func test_rng_deterministic() -> String:
	var a := SimRng.new(42); var b := SimRng.new(42)
	for i in 100:
		if a.next_u32() != b.next_u32(): return "diverged at %d" % i
	var f := SimRng.new(7).next_float()
	return "" if f >= 0.0 and f < 1.0 else "float out of range"

func test_reading_hold() -> String:
	if TextTiming.reading_hold_ms("Hi") != TextTiming.FLOOR_MS: return "floor not applied"
	var long := "one two three four five six seven eight nine ten"
	return "" if TextTiming.reading_hold_ms(long) == 700 + 10 * 260 else "formula wrong"

func test_crit_cap_and_mult() -> String:
	var rng := SimRng.new(1)
	var crits := 0
	for i in 2000:
		var h := CombatMath.roll_direct_hit(10.0, 500.0, rng)
		if h.crit:
			crits += 1
			if h.amount != 18: return "crit amount %d" % h.amount
	var rate := crits / 2000.0
	return "" if rate > 0.7 and rate < 0.8 else "cap not applied, rate %f" % rate

func test_wedge() -> String:
	if not CombatMath.circle_in_wedge(Vector2.ZERO, Vector2.UP, 2.0, deg_to_rad(60), Vector2(0, -1.5), 0.2): return "front miss"
	if CombatMath.circle_in_wedge(Vector2.ZERO, Vector2.UP, 2.0, deg_to_rad(60), Vector2(0, 1.5), 0.2): return "behind hit"
	return ""

func test_barrier_then_hp() -> String:
	var d := Defense.new()
	var r := d.take_hit(30.0)
	if r.to_barrier != 25.0 or r.to_hp != 5.0: return "split wrong %s" % r
	if d.take_hit(10.0).applied: return "invuln ignored"
	d.step(1.1)
	d.step(1.5)
	if d.barrier != 0.0: return "barrier refilled before quiet gap"
	d.step(1.0)
	return "" if d.barrier > 0.0 else "barrier never refilled"

func test_hero_diagonal_not_faster() -> String:
	var h := HeroSim.new()
	h.step(1.0, {"move": Vector2(1, 1)}, [], Rect2(-100, -100, 200, 200))
	return "" if absf(h.pos.length() - HeroSim.SPEED) < 0.01 else "diagonal speed %f" % h.pos.length()

func test_solid_blocks_walkthrough_doesnt() -> String:
	var solids := [{"kind": "circle", "c": Vector2(0, -2), "r": 1.0}]
	var h := HeroSim.new()
	for i in 60: h.step(1.0 / 60.0, {"move": Vector2.UP}, solids, Rect2(-50, -50, 100, 100))
	return "" if h.pos.y > -2.0 + 1.0 + HeroSim.BODY_R - 0.01 - 2.0 and h.pos.distance_to(Vector2(0, -2)) >= 1.0 + HeroSim.BODY_R - 0.01 else "walked into solid %s" % h.pos

func test_fan_and_ring_counts() -> String:
	var f := BulletField.new(); var rng := SimRng.new(3)
	var p := Patterns.plan(PatternData.PATTERNS.fan_slow, Vector2.ZERO, Vector2(0, 5), rng, ARENA)
	Patterns.emit(p, 0, f, ARENA)
	if f.count != 7: return "fan even volley %d" % f.count
	Patterns.emit(p, 1, f, ARENA)
	if f.count != 13: return "fan odd volley %d" % f.count
	f.clear()
	Patterns.emit(Patterns.plan(PatternData.PATTERNS.ring, Vector2.ZERO, Vector2.ZERO, rng, ARENA), 0, f, ARENA)
	return "" if f.count == 20 else "ring %d" % f.count

func test_wall_has_gap() -> String:
	var f := BulletField.new()
	var p := Patterns.plan(PatternData.PATTERNS.wall_gap, Vector2.ZERO, Vector2.ZERO, SimRng.new(9), ARENA)
	Patterns.emit(p, 0, f, ARENA)
	for i in f.count:
		if absf(f.pos[i].x - p.gap_x) <= p.gap / 2.0: return "bullet inside gap"
	return "" if f.count > 20 else "wall too sparse %d" % f.count

func test_graze_once_and_hit() -> String:
	var f := BulletField.new()
	f.spawn(Vector2(0.6, 0), Vector2.ZERO, 0.15, 0)
	f.spawn(Vector2(0.1, 0), Vector2.ZERO, 0.15, 0)
	var r := f.collide_hero(Vector2.ZERO, HeroSim.HIT_R, HeroSim.GRAZE_BAND)
	if r.hits != 1 or r.grazes.size() != 1: return "first pass %s" % r
	r = f.collide_hero(Vector2.ZERO, HeroSim.HIT_R, HeroSim.GRAZE_BAND)
	return "" if r.grazes.size() == 0 and f.count == 1 else "grazed twice"

func test_graze_charges_special() -> String:
	var h := HeroSim.new()
	h.step(0.016, {"special": true}, [], ARENA)
	var before := h.special_cd
	h.add_grazes(4)
	return "" if absf(before - h.special_cd - 4 * HeroSim.GRAZE_CHARGE) < 0.001 else "no charge"

func test_boss_deterministic_and_phases() -> String:
	var runs := []
	for k in 2:
		var b := BossSim.new(PatternData.BOSS_BILLY, 1234, ARENA, Vector2(0, -5))
		var f := BulletField.new()
		var phase_seen := false
		for i in 60 * 12:
			if i == 60 * 6: b.take_damage(b.max_hp * 0.5)
			for e in b.step(1.0 / 60.0, Vector2(0, 5), f):
				if e.type == "phase": phase_seen = true
			f.step(1.0 / 60.0, ARENA)
		if not phase_seen: return "phase 2 not reached"
		runs.append([f.count, b.pos])
	return "" if runs[0] == runs[1] else "not deterministic %s" % [runs]
