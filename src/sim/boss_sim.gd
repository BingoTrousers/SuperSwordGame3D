class_name BossSim
extends RefCounted
## Boss brain: drifts between seeded waypoints, cycles a data-driven attack table per HP phase.
## States: rest -> telegraph (plan locked) -> firing volleys -> rest.

var def: Dictionary
var rng: SimRng
var arena: Rect2
var pos := Vector2.ZERO
var hp := 0.0
var max_hp := 0.0
var radius := 1.0
var phase := 0
var attack_i := 0
var state := "rest"
var t := 0.0
var plan: Dictionary = {}
var volley := 0
var waypoint := Vector2.ZERO
var last_hit_swing := -1

func _init(boss_def: Dictionary, seed_value: int, arena_rect: Rect2, start: Vector2) -> void:
	def = boss_def
	rng = SimRng.new(seed_value)
	arena = arena_rect
	pos = start
	waypoint = start
	max_hp = def.max_hp
	hp = max_hp
	radius = def.radius
	t = 1.2  # first rest is a little longer

func is_dead() -> bool:
	return hp <= 0.0

func hp_frac() -> float:
	return hp / max_hp

## Returns events: {"type": "telegraph", "plan": Dictionary} | {"type": "fire"} | {"type": "phase", "caption": String}
func step(dt: float, hero: Vector2, field: BulletField) -> Array:
	var ev: Array = []
	if is_dead():
		return ev
	var phases: Array = def.phases
	while phase < phases.size() - 1 and hp_frac() <= phases[phase].above:
		phase += 1
		attack_i = 0
		ev.append({"type": "phase", "caption": phases[phase].get("caption", "")})
	var ph: Dictionary = phases[phase]
	match state:
		"rest":
			_drift(dt)
			t -= dt
			if t <= 0.0:
				var atk_name: String = ph.attacks[attack_i % ph.attacks.size()]
				attack_i += 1
				plan = Patterns.plan(PatternData.PATTERNS[atk_name], pos, hero, rng, arena)
				plan.name = atk_name
				state = "telegraph"
				t = plan.telegraph
				ev.append({"type": "telegraph", "plan": plan})
		"telegraph":
			t -= dt
			if t <= 0.0:
				state = "fire"
				volley = 0
				t = 0.0
		"fire":
			t -= dt
			if t <= 0.0:
				Patterns.emit(plan, volley, field, arena)
				ev.append({"type": "fire", "plan": plan})
				volley += 1
				t = plan.volley_gap
				if volley >= plan.volleys:
					state = "rest"
					t = ph.rest
	return ev

func _drift(dt: float) -> void:
	if pos.distance_to(waypoint) < 0.2:
		waypoint = Vector2(rng.range_f(-7.0, 7.0), rng.range_f(arena.position.y + 2.5, arena.position.y + 6.5))
	pos = pos.move_toward(waypoint, def.move_speed * dt)

func take_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
