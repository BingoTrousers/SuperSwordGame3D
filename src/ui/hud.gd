class_name Hud
extends Control
## Arena HUD: hero HP with Barrier overlay, special meter, boss bar. Plain, centred, no clipping.

var hp_bar: ProgressBar
var barrier_bar: ProgressBar
var special_bar: ProgressBar
var boss_box: VBoxContainer
var boss_bar: ProgressBar
var boss_name: Label

static func _bar(fill: Color, h: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, h)
	var bg := StyleBoxFlat.new(); bg.bg_color = Color(0.06, 0.05, 0.09, 0.8)
	bg.set_corner_radius_all(3)
	var fg := StyleBoxFlat.new(); fg.bg_color = fill
	fg.set_corner_radius_all(3)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	return b

static func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.06))
	l.add_theme_constant_override("outline_size", 6)
	return l

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := VBoxContainer.new()
	left.anchor_top = 1.0; left.anchor_bottom = 1.0
	left.offset_left = 24; left.offset_right = 304
	left.offset_top = -118; left.offset_bottom = -20
	left.grow_vertical = Control.GROW_DIRECTION_BEGIN
	left.add_theme_constant_override("separation", 4)
	add_child(left)
	left.add_child(_label("Barrier", 14))
	barrier_bar = _bar(Color(0.55, 0.8, 1.0), 8); left.add_child(barrier_bar)
	left.add_child(_label("HP", 14))
	hp_bar = _bar(Color(0.9, 0.25, 0.3), 14); left.add_child(hp_bar)
	special_bar = _bar(Look.GRAZE_COLOR, 6); left.add_child(special_bar)
	boss_box = VBoxContainer.new()
	boss_box.anchor_left = 0.5; boss_box.anchor_right = 0.5
	boss_box.offset_left = -260; boss_box.offset_right = 260; boss_box.offset_top = 18
	boss_box.add_theme_constant_override("separation", 4)
	add_child(boss_box)
	boss_name = _label("", 20)
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_box.add_child(boss_name)
	boss_bar = _bar(Color(0.95, 0.55, 0.2), 12); boss_box.add_child(boss_bar)

func sync(hero: HeroSim, boss: BossSim, name_text: String) -> void:
	var d := hero.defense
	hp_bar.max_value = d.max_hp; hp_bar.value = d.hp
	barrier_bar.max_value = d.max_barrier; barrier_bar.value = d.barrier
	special_bar.max_value = 1.0; special_bar.value = hero.special_ready_frac()
	boss_box.visible = boss != null and not boss.is_dead()
	if boss:
		boss_name.text = name_text
		boss_bar.max_value = boss.max_hp; boss_bar.value = boss.hp
