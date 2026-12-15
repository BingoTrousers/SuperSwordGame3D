class_name ControlsOverlay
extends Control
## First-launch controls card. Click or any key to dismiss.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(dim)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.07, 0.06, 0.1, 0.95)
	sb.set_corner_radius_all(8); sb.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", sb)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH; panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var title := Label.new(); title.text = "Controls"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	v.add_child(title)
	var grid := GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 28); grid.add_theme_constant_override("v_separation", 6)
	v.add_child(grid)
	for row in [["WASD", "Move"], ["Mouse", "Aim"], ["Left click (hold)", "Sword sweep"],
			["Right click", "Whirlwind special"], ["E or click", "Enter a glowing level"], ["F1", "Debug menu"]]:
		var k := Label.new(); k.text = row[0]; k.add_theme_color_override("font_color", Look.GRAZE_COLOR)
		var d := Label.new(); d.text = row[1]
		grid.add_child(k); grid.add_child(d)
	var tip := Label.new(); tip.text = "Near misses charge your special."
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tip)
	var hint := Label.new(); hint.text = "Click to continue"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	v.add_child(hint)

func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventKey) and event.pressed:
		get_viewport().set_input_as_handled()
		Main.instance.mark_controls_seen()
		queue_free()
