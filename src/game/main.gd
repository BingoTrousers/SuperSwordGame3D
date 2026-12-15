class_name Main
extends Node
## Root: swaps between the world map and arena levels, owns the UI layer
## (fade, captions, debug menu, controls overlay). Starts straight on the world map.

const MAP_SCENE := preload("res://src/game/world_map.gd")
const ARENA_SCENE := preload("res://src/game/arena.gd")
const SEEN_CONTROLS_FLAG := "user://seen_controls"

static var instance: Main

var invulnerable := false
var cleared := {}               # level id -> true, session only until the save system exists
var return_node := ""           # map node the hero entered from
var current: Node
var ui: CanvasLayer
var caption: Caption
var fade: ColorRect
var debug_menu: DebugMenu
var _switching := false

func _ready() -> void:
	instance = self
	ui = CanvasLayer.new(); ui.layer = 10; add_child(ui)
	caption = Caption.new(); ui.add_child(caption)
	fade = ColorRect.new(); fade.color = Color(0.02, 0.02, 0.04, 1.0)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade)
	debug_menu = DebugMenu.new(); ui.add_child(debug_menu)
	go_map("", true)
	if not FileAccess.file_exists(SEEN_CONTROLS_FLAG) and not "--no-overlay" in OS.get_cmdline_user_args():
		ui.add_child(ControlsOverlay.new())
	_attach_test_driver()

func _attach_test_driver() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--driver="):
			var d: Node = load(a.trim_prefix("--driver=")).new()
			add_child(d)

func mark_controls_seen() -> void:
	var f := FileAccess.open(SEEN_CONTROLS_FLAG, FileAccess.WRITE)
	if f: f.store_string("1")

func go_map(from_node: String = "", instant := false) -> void:
	return_node = from_node
	_switch(func(): return MAP_SCENE.new(from_node), instant)

func go_arena(level_id: String) -> void:
	return_node = level_id
	_switch(func(): return ARENA_SCENE.new(level_id), false)

func _switch(make: Callable, instant: bool) -> void:
	if _switching:
		return
	_switching = true
	if not instant:
		var tw := create_tween()
		tw.tween_property(fade, "color:a", 1.0, 0.35)
		await tw.finished
	if current:
		current.queue_free()
		await get_tree().process_frame
	current = make.call()
	add_child(current)
	move_child(current, 0)
	var tw2 := create_tween()
	fade.color.a = 1.0
	tw2.tween_property(fade, "color:a", 0.0, 0.45)
	_switching = false

func say(text: String) -> void:
	caption.show_text(text)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_menu"):
		debug_menu.toggle()
	elif event is InputEventMouseButton and event.pressed and caption.is_busy():
		caption.skip()
