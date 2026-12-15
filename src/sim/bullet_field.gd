class_name BulletField
extends RefCounted
## Pooled, fixed-capacity enemy bullets in flat packed arrays. No per-bolt allocation.
## Styles index the renderer's MultiMesh layers (see data/patterns.gd STYLE_*).

const CAPACITY := 1024

var count := 0
var pos := PackedVector2Array()
var vel := PackedVector2Array()
var radius := PackedFloat32Array()
var style := PackedInt32Array()
var grazed := PackedByteArray()
var age := PackedFloat32Array()

func _init() -> void:
	pos.resize(CAPACITY); vel.resize(CAPACITY); radius.resize(CAPACITY)
	style.resize(CAPACITY); grazed.resize(CAPACITY); age.resize(CAPACITY)

func spawn(p: Vector2, v: Vector2, r: float, s: int) -> void:
	if count >= CAPACITY:
		return
	pos[count] = p; vel[count] = v; radius[count] = r
	style[count] = s; grazed[count] = 0; age[count] = 0.0
	count += 1

func clear() -> void:
	count = 0

func _remove(i: int) -> void:
	count -= 1
	if i != count:
		pos[i] = pos[count]; vel[i] = vel[count]; radius[i] = radius[count]
		style[i] = style[count]; grazed[i] = grazed[count]; age[i] = age[count]

## Advance bullets, cull outside bounds grown by margin.
func step(dt: float, bounds: Rect2, margin: float = 0.5) -> void:
	var b := bounds.grow(margin)
	var i := 0
	while i < count:
		pos[i] += vel[i] * dt
		age[i] += dt
		if not b.has_point(pos[i]):
			_remove(i)
		else:
			i += 1

## Hero collision. Hits remove the bullet. Grazes mark it so each bullet grazes once.
## Returns {"hits": int, "grazes": PackedVector2Array of graze points}.
func collide_hero(hero: Vector2, hit_r: float, graze_band: float) -> Dictionary:
	var hits := 0
	var graze_pts := PackedVector2Array()
	var i := 0
	while i < count:
		var d := pos[i].distance_to(hero)
		var hr := hit_r + radius[i]
		if d < hr:
			hits += 1
			_remove(i)
			continue
		if grazed[i] == 0 and d < hr + graze_band:
			grazed[i] = 1
			graze_pts.append(pos[i])
		i += 1
	return {"hits": hits, "grazes": graze_pts}

## Remove bullets inside a circle (for clear effects). Returns removed positions.
func erase_in_circle(c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var i := 0
	while i < count:
		if pos[i].distance_to(c) < r:
			out.append(pos[i]); _remove(i)
		else:
			i += 1
	return out
