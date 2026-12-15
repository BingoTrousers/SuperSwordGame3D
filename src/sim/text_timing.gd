class_name TextTiming
extends RefCounted
## Auto-advance hold time for any caption, bubble or dialogue box. Use everywhere.

const FLOOR_MS := 1600
const LEAD_IN_MS := 700
const MS_PER_WORD := 260

static func reading_hold_ms(text: String) -> int:
	var words := text.strip_edges().split(" ", false).size()
	return max(FLOOR_MS, LEAD_IN_MS + words * MS_PER_WORD)
