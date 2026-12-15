class_name Caption
extends Label
## In-world style caption near the top of the view. Hold time from TextTiming.reading_hold_ms.
## Click skips the current caption.

var _queue: Array[String] = []
var _t := 0.0
var _hold := 0.0

func _ready() -> void:
	# bottom centre, clear of the HUD bars (left) and the arena rim
	anchor_left = 0.0; anchor_right = 1.0; anchor_top = 1.0; anchor_bottom = 1.0
	offset_left = 320; offset_right = -320; offset_top = -78; offset_bottom = -30
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_theme_font_size_override("font_size", 24)
	add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.06))
	add_theme_constant_override("outline_size", 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0

func show_text(text: String) -> void:
	_queue.append(text)
	if _hold <= 0.0:
		_next()

func is_busy() -> bool:
	return _hold > 0.0

func skip() -> void:
	if _hold > 0.0:
		_t = _hold

func _next() -> void:
	if _queue.is_empty():
		_hold = 0.0
		return
	text = _queue.pop_front()
	_t = 0.0
	_hold = TextTiming.reading_hold_ms(text) / 1000.0

func _process(delta: float) -> void:
	if _hold <= 0.0:
		modulate.a = maxf(0.0, modulate.a - delta * 4.0)
		return
	_t += delta
	var fade_in := clampf(_t / 0.2, 0.0, 1.0)
	var fade_out := clampf((_hold - _t) / 0.3, 0.0, 1.0)
	modulate.a = minf(fade_in, fade_out)
	if _t >= _hold:
		_next()
