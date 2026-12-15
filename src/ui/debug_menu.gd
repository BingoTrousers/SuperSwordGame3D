class_name DebugMenu
extends PanelContainer
## F1 debug menu. Pauses the game while open (a menu, not hit-stop).
## Every new zone, quest beat or gated content adds a shortcut here in the same commit.

var invuln_btn: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	anchor_left = 0.5; anchor_right = 0.5; anchor_top = 0.5; anchor_bottom = 0.5
	offset_left = -170; offset_right = 170; offset_top = -170; offset_bottom = 170
	grow_horizontal = Control.GROW_DIRECTION_BOTH; grow_vertical = Control.GROW_DIRECTION_BOTH
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.07, 0.06, 0.1, 0.94)
	sb.set_corner_radius_all(6); sb.set_content_margin_all(16)
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8)
	add_child(v)
	var title := Label.new(); title.text = "Debug"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	v.add_child(title)
	_btn(v, "World map", func(): Main.instance.go_map(""))
	_btn(v, "Enter Billy's Camp (boss)", func(): Main.instance.go_arena("billys_camp"))
	_btn(v, "Spawn boss", _spawn_boss)
	_btn(v, "Kill boss", _kill_boss)
	invuln_btn = _btn(v, "", _toggle_invuln)
	_btn(v, "Close (F1)", toggle)
	_refresh()

func _btn(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new(); b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func():
		cb.call()
		if text != "" and b != invuln_btn and text != "Close (F1)":
			toggle())
	parent.add_child(b)
	return b

func _refresh() -> void:
	invuln_btn.text = "Invulnerable: %s" % ("on" if Main.instance.invulnerable else "off")

func _toggle_invuln() -> void:
	Main.instance.invulnerable = not Main.instance.invulnerable
	_refresh()

func _spawn_boss() -> void:
	var cur = Main.instance.current
	if cur is Arena:
		cur.spawn_boss()
	else:
		Main.instance.go_arena("billys_camp")

func _kill_boss() -> void:
	var cur = Main.instance.current
	if cur is Arena and cur.boss:
		cur.boss.take_damage(cur.boss.hp)

func toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	_refresh()
