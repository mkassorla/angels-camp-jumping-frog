extends SceneTree

func _initialize() -> void:
	var targets := [
		"res://scripts/game_state.gd",
		"res://scripts/texture_factory.gd",
		"res://scripts/portrait_factory.gd",
		"res://scripts/frog_factory.gd",
		"res://scripts/animal_factory.gd",
		"res://scripts/audio_manager.gd",
		"res://scripts/rag_engine.gd",
		"res://scripts/world_3d.gd",
		"res://scripts/player_3d.gd",
		"res://scripts/npc_3d.gd",
		"res://scripts/ui_controller.gd",
		"res://scripts/main.gd",
		"res://scenes/Main.tscn"
	]
	var failed := false
	for p in targets:
		var res := ResourceLoader.load(p)
		if res == null:
			printerr("CI CHECK FAILED: Could not load ", p)
			failed = true
		elif res is Script and not res.can_instantiate():
			printerr("CI CHECK FAILED: Script cannot instantiate (parse/compile error): ", p)
			failed = true
		else:
			print("CI OK: ", p)
	quit(1 if failed else 0)
