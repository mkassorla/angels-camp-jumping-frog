extends SceneTree

func _count_visuals(node: Node, stats: Dictionary) -> void:
	if node is VisualInstance3D:
		stats["visuals"] = int(stats["visuals"]) + 1
	if node is MeshInstance3D:
		stats["meshes"] = int(stats["meshes"]) + 1
		var mi: MeshInstance3D = node
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			stats["empty_meshes"] = int(stats["empty_meshes"]) + 1
		else:
			stats["surfaces"] = int(stats["surfaces"]) + mi.mesh.get_surface_count()
	elif node is Label3D:
		stats["labels"] = int(stats["labels"]) + 1
	for ch in node.get_children():
		_count_visuals(ch, stats)

func _initialize() -> void:
	var targets := [
		"res://scripts/game_state.gd",
		"res://scripts/mesh_batcher.gd",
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

	if not failed:
		# Ensure GameState autoload exists before instantiating Main.tscn headless
		var added_gs: Node = null
		if root.get_node_or_null("GameState") == null:
			var gs_script: Script = ResourceLoader.load("res://scripts/game_state.gd") as Script
			if gs_script != null:
				added_gs = gs_script.new()
				added_gs.name = "GameState"
				root.add_child(added_gs)

		var main_scene: PackedScene = ResourceLoader.load("res://scenes/Main.tscn") as PackedScene
		if main_scene == null:
			printerr("CI CHECK FAILED: Main.tscn is not a PackedScene")
			failed = true
		else:
			var main_inst: Node = main_scene.instantiate()
			root.add_child(main_inst)
			var stats := {
				"visuals": 0,
				"meshes": 0,
				"labels": 0,
				"surfaces": 0,
				"empty_meshes": 0
			}
			_count_visuals(main_inst, stats)
			print(
				"CI SCENE STATS: MeshInstance3D=", stats["meshes"],
				" Label3D=", stats["labels"],
				" TotalVisualInstance3D=", stats["visuals"],
				" Surfaces=", stats["surfaces"],
				" EmptyMeshes=", stats["empty_meshes"]
			)
			if int(stats["empty_meshes"]) > 0:
				printerr("CI CHECK FAILED: Found empty MeshInstance3D nodes: ", stats["empty_meshes"])
				failed = true
			if int(stats["meshes"]) < 30:
				printerr("CI CHECK FAILED: Too few MeshInstance3D nodes (expected >= 30): ", stats["meshes"])
				failed = true
			if int(stats["visuals"]) >= 500:
				printerr("CI CHECK FAILED: VisualInstance3D count (", stats["visuals"], ") >= 500 safety limit for Godot 4.3 WebGL (#96968)!")
				failed = true

			root.remove_child(main_inst)
			main_inst.free()

		if added_gs != null:
			root.remove_child(added_gs)
			added_gs.free()

	quit(1 if failed else 0)
