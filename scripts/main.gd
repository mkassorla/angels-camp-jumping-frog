extends Node2D

var world: WorldRenderer
var player: PlayerController
var rag: RAGEngine
var audio_mgr: AudioManager
var ui: UIController

var npcs: Array = [] # Array of NPCEntity
var smiley_npc: NPCEntity
var hotspots: Array = [] # Array of Dictionaries {id, pos, radius, prompt}
var active_target: Dictionary = {}

func _ready() -> void:
	world = WorldRenderer.new()
	add_child(world)

	audio_mgr = AudioManager.new()
	add_child(audio_mgr)

	rag = RAGEngine.new()
	add_child(rag)
	rag.response_ready.connect(_on_rag_response)
	rag.smiley_sent_for_frog.connect(_on_smiley_sent_for_frog)
	rag.contest_requested.connect(_on_contest_requested)

	player = PlayerController.new()
	player.position = Vector2(510, 755)
	add_child(player)

	_spawn_npcs()
	_register_hotspots()

	ui = UIController.new()
	ui.audio_mgr = audio_mgr
	add_child(ui)
	ui.dialogue_submitted.connect(_on_dialogue_submitted)
	ui.store_requested.connect(func(): ui.open_store())
	ui.hurry_smiley_requested.connect(_on_hurry_smiley)
	ui.start_contest_requested.connect(_on_contest_requested)
	ui.modal_state_changed.connect(_on_modal_state_changed)

	player.movement_locked = true # Starts locked during intro card

func _spawn_npcs() -> void:
	var defs := [
		{"id": "wheeler", "name": "Simon Wheeler", "sub": "By the bar-room stove", "pos": Vector2(395, 465)},
		{"id": "twain", "name": "Stranger in White", "sub": "Quiet corner booth", "pos": Vector2(692, 322)},
		{"id": "gus", "name": "Old Gus", "sub": "Tavern Barkeeper", "pos": Vector2(435, 272)},
		{"id": "jed", "name": "Miner Jed", "sub": "Card table regular", "pos": Vector2(578, 512)},
		{"id": "smiley", "name": "Jim Smiley", "sub": "Angel's Camp Gambler", "pos": Vector2(790, 712)},
		{"id": "hiram", "name": "Hiram Briggs", "sub": "General Store Proprietor", "pos": Vector2(1140, 305)},
		{"id": "parson", "name": "Parson Walker", "sub": "Camp-Meeting Preacher", "pos": Vector2(915, 1140)},
		{"id": "pete", "name": "Sluice-Box Pete", "sub": "Angels Creek Prospector", "pos": Vector2(1490, 455)}
	]
	for d in defs:
		var n := NPCEntity.new()
		n.setup(String(d["id"]), String(d["name"]), String(d["sub"]), d["pos"])
		add_child(n)
		npcs.append(n)
		if d["id"] == "smiley":
			smiley_npc = n
			smiley_npc.smiley_returned_with_frog.connect(_on_smiley_returned)

func _register_hotspots() -> void:
	hotspots = [
		{"id": "lattice_box", "pos": world.lattice_box_pos, "radius": 62.0, "prompt": "[E] Inspect Little Lattice Box"},
		{"id": "store_counter", "pos": Vector2(1140, 372), "radius": 68.0, "prompt": "[E] Browse Calaveras General Store"},
		{"id": "notice_board", "pos": Vector2(805, 652), "radius": 60.0, "prompt": "[E] Read Town Notice Board"},
		{"id": "bar_teaspoon", "pos": world.bar_teaspoon_pos, "radius": 56.0, "prompt": "[E] Pick up Tin Teaspoon"},
		{"id": "nag_corral", "pos": Vector2(420, 1020), "radius": 72.0, "prompt": "[E] Look into Smiley's Corral"},
		{"id": "pup_memorial", "pos": Vector2(648, 1270), "radius": 62.0, "prompt": "[E] Read Small Wooden Marker"},
		{"id": "pond_view", "pos": Vector2(1900, 445), "radius": 76.0, "prompt": "[E] Rest Beneath the Pines & Aspens"}
	]

func _process(_delta: float) -> void:
	world.player_pos = player.position
	var zone := world.get_zone_at(player.position)
	GameState.set_location(String(zone["id"]), String(zone["name"]))

	if ui.is_modal_open():
		return
	_update_nearest_interactable()

func _update_nearest_interactable() -> void:
	var best_dist := 99999.0
	var best: Dictionary = {}

	# Check NPCs
	for n in npcs:
		var d := player.position.distance_to(n.position)
		if d <= n.interact_radius and d < best_dist:
			best_dist = d
			best = {
				"kind": "npc",
				"npc": n,
				"prompt": "[E] Talk to " + n.get_effective_name()
			}

	# Check World Hotspots
	for h in hotspots:
		if String(h["id"]) == "bar_teaspoon" and GameState.picked_bar_teaspoon:
			continue
		var d2 := player.position.distance_to(h["pos"])
		if d2 <= float(h["radius"]) and d2 < best_dist:
			best_dist = d2
			best = {
				"kind": "hotspot",
				"id": String(h["id"]),
				"prompt": String(h["prompt"])
			}

	active_target = best
	if best.is_empty():
		ui.set_interact_prompt("")
	else:
		ui.set_interact_prompt(String(best["prompt"]))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and ui.is_modal_open():
			ui.close_all_modals()
			return
		if ui.is_modal_open():
			return
		if event.keycode == KEY_E or event.keycode == KEY_SPACE:
			_trigger_active_interactable()
			return
		if event.keycode == KEY_I:
			ui.open_inventory()
			return
		if event.keycode == KEY_J:
			ui.open_journal()
			return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if ui.is_modal_open():
			return
		var world_click := get_global_mouse_position()
		# Check if player clicked directly on a nearby NPC or hotspot
		for n in npcs:
			if world_click.distance_to(n.position) < 28.0 and player.position.distance_to(n.position) <= n.interact_radius + 36.0:
				_open_npc_dialogue(n)
				return
		for h in hotspots:
			if String(h["id"]) == "bar_teaspoon" and GameState.picked_bar_teaspoon:
				continue
			if world_click.distance_to(h["pos"]) < 28.0 and player.position.distance_to(h["pos"]) <= float(h["radius"]) + 36.0:
				_trigger_hotspot(String(h["id"]))
				return
		player.set_click_destination(world_click)

func _trigger_active_interactable() -> void:
	if active_target.is_empty():
		return
	if audio_mgr:
		audio_mgr.play_ui_click()
	if String(active_target["kind"]) == "npc":
		_open_npc_dialogue(active_target["npc"])
	else:
		_trigger_hotspot(String(active_target["id"]))

func _open_npc_dialogue(n: NPCEntity) -> void:
	player.stop_movement()
	var greeting := rag.get_greeting(n.npc_id)
	ui.open_dialogue(n.npc_id, n.get_effective_name(), greeting)

func _trigger_hotspot(hid: String) -> void:
	player.stop_movement()
	match hid:
		"lattice_box":
			var smiley_away := smiley_npc != null and smiley_npc.is_away_fetching()
			ui.open_lattice_box(smiley_away)
		"store_counter":
			ui.open_store()
		"bar_teaspoon":
			if not GameState.picked_bar_teaspoon:
				GameState.picked_bar_teaspoon = true
				GameState.add_item("teaspoon", 1)
				if audio_mgr: audio_mgr.play_coin()
				GameState.notification_posted.emit("Picked Up: Tin Teaspoon", "A small stamped-tin spoon from the corner of the bar.", false)
		"notice_board":
			ui.open_info(
				"Angel's Camp Town Notice Board — Spring 1850",
				"[b]CALAVERAS COUNTY BROADSIDES[/b]\n\n"
				+ "• [b]SUNDAY CAMP-MEETING:[/b] South of Main Street. Parson Walker preaching—his wife is recovering nicely by Providence!\n"
				+ "• [b]BIG FLUME CONSTRUCTION:[/b] Timber crew needed along Angels Creek to finish the water flume.\n"
				+ "• [b]CALAVERAS GENERAL STORE:[/b] Fresh cornmeal, gold pans, birdshot, candles, and camp tools now stocked by Hiram Briggs.\n"
				+ "• [b]STAGECOACH SCHEDULE:[/b] Weekly coaches from Sonora and Mokelumne Hill—weather and mud permitting."
			)
		"nag_corral":
			ui.open_info(
				"Smiley's Corral — The Fifteen-Minute Nag",
				"A scruffy, slow-looking bay mare stands in the dusty paddock, giving an occasional wheezing cough. The camp boys call her [i]'the fifteen-minute nag'[/i]—though folks swear that at the fag-end of a race she kicks up more dust and sneezes her way across the finish line a neck ahead."
			)
		"pup_memorial":
			ui.open_info(
				"A Small Wooden Marker Beside the Corral",
				"Carved neatly into a pine plank beside an empty doghouse:\n\n[i]\"Here lies Andrew Jackson — a little small bull-pup with genius, who never let go of a hind-leg holt till fate dealt him an unfair hand.\"[/i]"
			)
		"pond_view":
			if audio_mgr: audio_mgr.play_croak(0.45)
			ui.open_info(
				"The Frog Pond Beneath the Pines & Aspens",
				"Cool dappled shade falls from tall Sierra Ponderosa pines and trembling golden-green aspens onto a tranquil emerald pond at the quiet edge of Angel's Camp.\n\nGreen frogs sun themselves on lily pads while dragonflies skim the ripples—far from the dust, clinking coins, and restless wagers of Main Street."
			)

func _on_dialogue_submitted(npc_id: String, text: String) -> void:
	rag.ask_npc(npc_id, text)

func _on_rag_response(npc_id: String, reply: String, retrieved: Array, mode_used: String) -> void:
	var npc_name := npc_id
	for n in npcs:
		if n.npc_id == npc_id:
			npc_name = n.get_effective_name()
			break
	ui.append_npc_reply(npc_id, npc_name, reply, retrieved, mode_used)

func _on_smiley_sent_for_frog() -> void:
	if smiley_npc:
		smiley_npc.start_frog_fetch()
	if audio_mgr:
		audio_mgr.play_coin()

func _on_hurry_smiley() -> void:
	if smiley_npc:
		smiley_npc.hurry_smiley_back()

func _on_smiley_returned() -> void:
	if audio_mgr:
		audio_mgr.play_croak(0.42)
	GameState.notification_posted.emit("Jim Smiley Returned!", "Smiley is back on Main Street with a swamp frog for you.", false)

func _on_contest_requested() -> void:
	ui.play_contest_sequence()

func _on_modal_state_changed(is_open: bool) -> void:
	player.movement_locked = is_open
