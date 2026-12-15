extends SceneTree
## Headless unit test runner: godot --headless --path . -s tests/run_tests.gd
## Runs every test_* method in tests/unit/test_*.gd. Methods return "" on pass or a failure message.

func _init() -> void:
	var failed := 0
	var passed := 0
	var dir := DirAccess.open("res://tests/unit")
	var files := Array(dir.get_files()).filter(func(f): return f.begins_with("test_") and f.ends_with(".gd"))
	files.sort()
	for f in files:
		var inst = load("res://tests/unit/" + f).new()
		for m in inst.get_method_list():
			if not String(m.name).begins_with("test_"):
				continue
			var msg = inst.call(m.name)
			if msg == "" or msg == null:
				passed += 1
			else:
				failed += 1
				printerr("FAIL %s.%s: %s" % [f, m.name, msg])
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
