class_name Patterns
extends RefCounted
## Data-driven bullet pattern emitter. Pattern definitions live in data/patterns.gd.
## plan() runs at telegraph start and locks every random or aimed choice, so the
## telegraph shows exactly what will fire. emit() turns a plan volley into bullets.

## Returns a plan Dictionary: the def merged with locked values (aim angle, gap, origin).
static func plan(def: Dictionary, origin: Vector2, hero: Vector2, rng: SimRng, arena: Rect2) -> Dictionary:
	var p := def.duplicate()
	p.origin = origin
	match def.type:
		"fan":
			p.aim = (hero - origin).angle()
		"ring":
			p.rot = rng.range_f(0.0, TAU / float(def.count))
		"wall":
			var half_gap: float = def.gap / 2.0
			p.gap_x = rng.range_f(arena.position.x + half_gap + 1.0, arena.end.x - half_gap - 1.0)
			p.start_z = arena.position.y
	return p

## Emit volley number v (0-based) of a plan into the bullet field.
static func emit(p: Dictionary, v: int, field: BulletField, arena: Rect2) -> void:
	match p.type:
		"fan":
			# even volleys: n bolts across the spread; odd volleys: n-1 bolts in the gaps (weave)
			var n: int = p.count
			var spread: float = deg_to_rad(p.spread)
			var step: float = spread / float(max(1, n - 1))
			var odd := v % 2 == 1 and n > 1
			var k := n - 1 if odd else n
			var start: float = p.aim - spread / 2.0 + (step * 0.5 if odd else 0.0)
			for i in k:
				var a: float = p.aim if n == 1 else start + step * i
				field.spawn(p.origin, Vector2.from_angle(a) * p.speed, p.radius, p.style)
		"ring":
			var n: int = p.count
			var step := TAU / float(n)
			var off: float = p.rot + step * 0.5 * (v % 2)
			for i in n:
				field.spawn(p.origin, Vector2.from_angle(off + step * i) * p.speed, p.radius, p.style)
		"wall":
			var x := arena.position.x + 0.3
			var half_gap: float = p.gap / 2.0
			while x <= arena.end.x - 0.3:
				if absf(x - p.gap_x) > half_gap:
					field.spawn(Vector2(x, p.start_z), Vector2(0, p.speed), p.radius, p.style)
				x += p.spacing
