class_name WorldMapData
extends RefCounted
## Prototype world map layout. Level nodes, solid and walk-through props.
## Map rules: trees, boulders, tents, water, cave rock are solid; bushes, stones, crates, barrels are walk-through.
## No drawn paths in new zones.

const BOUNDS := Rect2(-40, -24, 80, 48)
const HERO_START := Vector2(-25, 14)
const SEED := 77

## action: "arena" enters an arena level; "caption" shows a one-line placeholder.
const NODES := [
	{"id": "old_mans_cave", "name": "Old Man's Cave", "pos": Vector2(-28, 9), "color": Color(0.6, 0.8, 1.0),
		"action": "caption", "text": "Old Man: You're awake. Come in, I have a favour to ask."},
	{"id": "green_grassland_1", "name": "Green Grassland 1", "pos": Vector2(-10, 3), "color": Color(0.6, 1.0, 0.5),
		"action": "caption", "text": "Green Grassland 1 opens in a later milestone."},
	{"id": "whispering_forest_1", "name": "Whispering Forest 1", "pos": Vector2(9, -9), "color": Color(0.5, 1.0, 0.8),
		"action": "caption", "text": "Whispering Forest 1 opens in a later milestone."},
	{"id": "billys_camp", "name": "Billy's Camp", "pos": Vector2(27, 5), "color": Color(1.0, 0.45, 0.2),
		"action": "arena", "boss": true},
]

const POND := {"c": Vector2(-1, -13), "r": 5.0}
const CAVE_ROCK := {"c": Vector2(-28, 5.2), "r": 3.2}
const TENTS := [Vector2(31, 1), Vector2(23, 0.5), Vector2(32, 8.5)]
