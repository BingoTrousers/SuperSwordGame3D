class_name PatternData
extends RefCounted
## Pattern definitions and boss attack tables. Add patterns here, not in enemy code.

const STYLE_BOLT := 0   # elongated, orange-red: fans
const STYLE_ORB := 1    # round, magenta: rings
const STYLE_SHARD := 2  # diamond, cyan: walls

const PATTERNS := {
	"fan_slow": {"type": "fan", "count": 7, "spread": 70.0, "speed": 6.0, "radius": 0.14,
		"style": STYLE_BOLT, "volleys": 3, "volley_gap": 0.28, "telegraph": 0.65},
	"fan_wide": {"type": "fan", "count": 9, "spread": 110.0, "speed": 6.5, "radius": 0.14,
		"style": STYLE_BOLT, "volleys": 4, "volley_gap": 0.24, "telegraph": 0.6},
	"ring": {"type": "ring", "count": 20, "speed": 4.2, "radius": 0.18,
		"style": STYLE_ORB, "volleys": 2, "volley_gap": 0.45, "telegraph": 0.7},
	"ring_dense": {"type": "ring", "count": 26, "speed": 4.6, "radius": 0.18,
		"style": STYLE_ORB, "volleys": 3, "volley_gap": 0.4, "telegraph": 0.7},
	"wall_gap": {"type": "wall", "gap": 3.4, "spacing": 0.75, "speed": 3.6, "radius": 0.16,
		"style": STYLE_SHARD, "volleys": 1, "volley_gap": 0.0, "telegraph": 1.0},
}

## Billy (ogre): easy, slow fans and rings, plus a gapped wall. Phases by HP fraction.
const BOSS_BILLY := {
	"name": "Billy",
	"max_hp": 2000.0,
	"radius": 1.3,
	"move_speed": 1.2,
	"entrance_line": "Billy: Tiny thing come to Billy's camp? Billy smash!",
	"phases": [
		{"above": 0.55, "rest": 1.1, "attacks": ["fan_slow", "ring", "fan_slow", "wall_gap"]},
		{"above": 0.0, "rest": 0.8, "caption": "Billy is angry!",
			"attacks": ["fan_wide", "wall_gap", "ring_dense", "fan_wide", "ring"]},
	],
}
