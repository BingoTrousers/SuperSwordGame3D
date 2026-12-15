class_name DeathPanel
extends Control
## Death screen. No gold is lost, so none is shown. Click returns to the map.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new(); dim.color = Color(0.05, 0.0, 0.02, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(dim)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	var t := Label.new(); t.text = "You fell"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 40)
	v.add_child(t)
	var h := Label.new(); h.text = "Click to return to the map"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	v.add_child(h)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		Main.instance.go_map(Main.instance.return_node)
