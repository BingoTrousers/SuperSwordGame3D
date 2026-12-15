class_name MapCollision
extends RefCounted
## Solid-vs-walk-through movement resolution on the ground plane (x, z as Vector2).
## Solids: {"kind":"circle","c":Vector2,"r":float} or {"kind":"rect","rect":Rect2}.

static func resolve(pos: Vector2, radius: float, solids: Array, bounds: Rect2) -> Vector2:
	var p := pos
	for _iter in 2:
		for s in solids:
			if s.kind == "circle":
				var d: Vector2 = p - s.c
				var min_d: float = s.r + radius
				var len := d.length()
				if len < min_d:
					p = s.c + (d / len if len > 0.0001 else Vector2.RIGHT) * min_d
			else:
				var r: Rect2 = s.rect
				var q := Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
				var d2 := p - q
				var l2 := d2.length()
				if l2 < radius:
					if l2 > 0.0001:
						p = q + d2 / l2 * radius
					else:
						# center inside the rect: push out along the shallowest axis
						var left := p.x - r.position.x
						var right := r.end.x - p.x
						var top := p.y - r.position.y
						var bottom := r.end.y - p.y
						var m: float = min(min(left, right), min(top, bottom))
						if m == left: p.x = r.position.x - radius
						elif m == right: p.x = r.end.x + radius
						elif m == top: p.y = r.position.y - radius
						else: p.y = r.end.y + radius
	p.x = clampf(p.x, bounds.position.x + radius, bounds.end.x - radius)
	p.y = clampf(p.y, bounds.position.y + radius, bounds.end.y - radius)
	return p
