extends Node3D

var world: CampWorld3D
var player: Player3D
var rag: RAGEngine
var audio_mgr: AudioManager
var ui: UIController

var npcs: Array = [] # Array of NPC3D
var smiley_npc: NPC3D
var hotspots: Array = [] # Array of Dictionaries {id, pos, radius, prompt}
var active_target: Dictionary = {}
var pending_click_interact: Dictionary = {}

func _ready() -> void:
	world = CampWorld3D.new()
	add_child(world)

	audio_mgr = AudioManager.new()
	add_child(audio_mgr)

	rag = RAGEngine.new()
	add_child(rag)
	rag.response_ready.connect(_on_rag_response)
	rag.smiley_sent_for_frog.connect(_on_smiley_sent_for_frog)
	rag.contest_requested.connect(_on_contest_requested)
	rag.side_wagers_requested.connect(func(): ui.open_side_wagers())
	rag.contest_prerequisites_missing.connect(_on_contest_prerequisites_missing)

	player = Player3D.new()
	player.position = Vector3(-11.5, 0.0, 2.6)
	add_child(player)
	player.view_mode_changed.connect(_on_view_mode_changed)
	player.arrived_at_destination.connect(_on_player_arrived)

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
	ui.view_switch_requested.connect(_on_view_switch_requested)
	ui.set_view_mode_label(player.get_view_mode_label(), player.view_mode == Player3D.MODE_FIRST_PERSON)

	player.movement_locked = true # Starts locked during intro card

func _spawn_npcs() -> void:
	var defs := [
		{"id": "wheeler", "name": "Simon Wheeler", "sub": "By the bar-room stove", "pos": Vector3(-20.2, 0.0, -11.0), "yaw": PI * 0.5},
		{"id": "twain", "name": "Stranger in White", "sub": "Porch rocking chair in the pines", "pos": CampWorld3D.TWAIN_PORCH_POS, "yaw": 0.0},
		{"id": "gus", "name": "Old Gus", "sub": "Tavern Barkeeper", "pos": Vector3(-18.5, 0.0, -20.0), "yaw": 0.0},
		{"id": "jed", "name": "Miner Jed", "sub": "Card table regular", "pos": Vector3(-14.0, 0.0, -8.8), "yaw": PI},
		{"id": "smiley", "name": "Jim Smiley", "sub": "Angel's Camp Gambler", "pos": Vector3(-5.2, 0.0, -1.8), "yaw": 0.0},
		{"id": "hiram", "name": "Hiram Briggs", "sub": "General Store Proprietor", "pos": Vector3(12.0, 0.0, -17.4), "yaw": 0.0},
		{"id": "parson", "name": "Parson Walker", "sub": "Camp-Meeting Preacher", "pos": Vector3(9.0, 0.0, 14.5), "yaw": PI},
		{"id": "pete", "name": "Sluice-Box Pete", "sub": "Angels Creek Prospector", "pos": Vector3(23.0, 0.0, -11.5), "yaw": PI * 0.5}
	]
	for d in defs:
		var n := NPC3D.new()
		n.setup(String(d["id"]), String(d["name"]), String(d["sub"]), d["pos"], float(d["yaw"]))
		add_child(n)
		npcs.append(n)
		if d["id"] == "smiley":
			smiley_npc = n
			smiley_npc.smiley_returned_with_frog.connect(_on_smiley_returned)

func _register_hotspots() -> void:
	hotspots = [
		{"id": "lattice_box", "pos": world.lattice_box_pos, "radius": 3.4, "prompt": "[E] Inspect Little Lattice Box"},
		{"id": "store_counter", "pos": Vector3(11.4, 0.0, -14.8), "radius": 3.4, "prompt": "[E] Browse Calaveras General Store"},
		{"id": "leonidas_letter", "pos": Vector3(14.8, 0.0, -14.8), "radius": 2.9, "prompt": "[E] Examine Unclaimed Letter on Counter"},
		{"id": "notice_board", "pos": Vector3(-1.5, 0.0, -3.2), "radius": 3.5, "prompt": "[E] Read Town Notice Board"},
		{"id": "bar_teaspoon", "pos": Vector3(-13.4, 0.0, -17.3), "radius": 3.2, "prompt": "[E] Pick up Tin Teaspoon"},
		{"id": "nag_corral", "pos": Vector3(-17.0, 0.0, 11.4), "radius": 4.2, "prompt": "[E] Look into Smiley's Corral"},
		{"id": "yellow_cow", "pos": Vector3(-8.2, 0.0, 21.5), "radius": 4.2, "prompt": "[E] Inspect Yeller One-Eyed Cow"},
		{"id": "pup_memorial", "pos": Vector3(-5.0, 0.0, 23.0), "radius": 4.2, "prompt": "[E] Inspect Andrew Jackson's Doghouse"},
		{"id": "covered_wagon", "pos": Vector3(-28.5, 0.0, 7.6), "radius": 4.5, "prompt": "[E] Peek Inside Covered Wagon"},
		{"id": "pond_view", "pos": Vector3(39.4, 0.0, -15.6), "radius": 4.5, "prompt": "[E] Go Frog-Catching at the Pond Dock"}
	]

func _process(_delta: float) -> void:
	world.update_for_player(player.position, player.view_mode)
	var zone := world.get_zone_at(player.position)
	GameState.set_location(String(zone["id"]), String(zone["name"]))

	if ui.is_modal_open():
		return
	_update_nearest_interactable()

func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))

func _update_nearest_interactable() -> void:
	var best_dist := 99999.0
	var best: Dictionary = {}

	for n in npcs:
		if n.npc_id == "twain" and GameState.dog_homage_quest_state != "complete":
			continue
		var d := _flat_dist(player.position, n.position)
		if d <= n.interact_radius and d < best_dist:
			best_dist = d
			best = {
				"kind": "npc",
				"npc": n,
				"prompt": "[E] Talk to " + n.get_effective_name()
			}

	for h in hotspots:
		if String(h["id"]) == "bar_teaspoon" and GameState.picked_bar_teaspoon:
			continue
		var d2 := _flat_dist(player.position, h["pos"])
		if d2 <= float(h["radius"]) and d2 < best_dist:
			best_dist = d2
			var h_prompt := String(h["prompt"])
			if String(h["id"]) == "pup_memorial" and GameState.dog_homage_quest_state == "carrying":
				h_prompt = "[E] Post Hand-Written Homage on Andrew Jackson's Doghouse"
			best = {
				"kind": "hotspot",
				"id": String(h["id"]),
				"prompt": h_prompt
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
		if event.keycode == KEY_V:
			_on_view_switch_requested()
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

	# Clean click-on-character/hotspot interaction (only on a quick click, not a camera drag!)
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if ui.is_modal_open() or player.was_recent_drag():
			return
		_try_click_interact(event.position)

func _try_click_interact(screen_pos: Vector2) -> void:
	var cam := player.get_active_camera()
	if cam == null:
		return
	var best_px := 78.0
	var chosen_npc: NPC3D = null
	var chosen_hotspot := ""
	var chosen_hpos := Vector3.ZERO
	var chosen_hradius := 3.0

	# 1. Check if player clicked on an NPC (can click from up to 24m away to walk over & talk!)
	for n in npcs:
		if n.npc_id == "twain" and GameState.dog_homage_quest_state != "complete":
			continue
		if _flat_dist(player.position, n.position) > 24.0:
			continue
		var world_p: Vector3 = n.position + Vector3(0, 1.3, 0)
		if cam.is_position_behind(world_p):
			continue
		var proj := cam.unproject_position(world_p)
		var dist_px := proj.distance_to(screen_pos)
		if dist_px < best_px:
			best_px = dist_px
			chosen_npc = n
			chosen_hotspot = ""

	# 2. Check if player clicked on an interactive hotspot
	for h in hotspots:
		if String(h["id"]) == "bar_teaspoon" and GameState.picked_bar_teaspoon:
			continue
		if _flat_dist(player.position, h["pos"]) > 22.0:
			continue
		var world_hp: Vector3 = h["pos"] + Vector3(0, 1.0, 0)
		if cam.is_position_behind(world_hp):
			continue
		var proj2 := cam.unproject_position(world_hp)
		var dist_px2 := proj2.distance_to(screen_pos)
		if dist_px2 < best_px:
			best_px = dist_px2
			chosen_npc = null
			chosen_hotspot = String(h["id"])
			chosen_hpos = h["pos"]
			chosen_hradius = float(h["radius"])

	if chosen_npc != null:
		if audio_mgr: audio_mgr.play_ui_click()
		if _flat_dist(player.position, chosen_npc.position) <= chosen_npc.interact_radius + 0.8:
			pending_click_interact = {}
			_open_npc_dialogue(chosen_npc)
		else:
			pending_click_interact = {"kind": "npc", "npc": chosen_npc}
			player.set_move_destination(chosen_npc.position, chosen_npc.interact_radius * 0.72)
		return

	if not chosen_hotspot.is_empty():
		if audio_mgr: audio_mgr.play_ui_click()
		if _flat_dist(player.position, chosen_hpos) <= chosen_hradius + 0.8:
			pending_click_interact = {}
			_trigger_hotspot(chosen_hotspot)
		else:
			pending_click_interact = {"kind": "hotspot", "id": chosen_hotspot}
			player.set_move_destination(chosen_hpos, chosen_hradius * 0.65)
		return

	# 3. Otherwise, Click-to-Walk smoothly to where you clicked on the ground!
	pending_click_interact = {}
	var ray_origin := cam.project_ray_origin(screen_pos)
	var ray_dir := cam.project_ray_normal(screen_pos)
	var ground := Plane(Vector3.UP, 0.0)
	var hit: Variant = ground.intersects_ray(ray_origin, ray_dir)
	if hit is Vector3:
		player.set_move_destination(hit, 0.55)

func _on_player_arrived() -> void:
	if pending_click_interact.is_empty() or ui.is_modal_open():
		pending_click_interact = {}
		return
	var target := pending_click_interact
	pending_click_interact = {}
	if String(target["kind"]) == "npc":
		var n: NPC3D = target["npc"]
		if _flat_dist(player.position, n.position) <= n.interact_radius + 1.4:
			_open_npc_dialogue(n)
	else:
		_trigger_hotspot(String(target["id"]))

func _trigger_active_interactable() -> void:
	if active_target.is_empty():
		return
	if audio_mgr:
		audio_mgr.play_ui_click()
	if String(active_target["kind"]) == "npc":
		_open_npc_dialogue(active_target["npc"])
	else:
		_trigger_hotspot(String(active_target["id"]))

func _open_npc_dialogue(n: NPC3D) -> void:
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
		"leonidas_letter":
			GameState.unlock_achievement("mystery_leonidas_ledger")
			ui.open_info(
				"Unclaimed Letter — General Store Post Window",
				"A dusty cream envelope sealed with red wax sits unclaimed on Hiram's counter, postmarked back East:\n\n"
				+ "[b]To: Rev. Leonidas W. Smiley — Angel's Camp, Calaveras County[/b]\n\n"
				+ "Penciled across the corner in Hiram Briggs's neat hand: [i]\"Held since Winter '49. No such Reverend known to Parson Walker. Jim Smiley laughed his head off when shown this envelope and muttered something about Simon Wheeler!\"[/i]"
			)
		"bar_teaspoon":
			if not GameState.picked_bar_teaspoon:
				GameState.picked_bar_teaspoon = true
				GameState.add_item("teaspoon", 1)
				if audio_mgr: audio_mgr.play_coin()
				GameState.notification_posted.emit("Picked Up: Tin Teaspoon", "A small stamped-tin spoon from the corner of the bar.", false)
		"notice_board":
			ui.open_info(
				"Angel's Camp Town Notice Board — Spring 1850",
				"[b][color=#ffd966]★ LOST: ONE PRIZE STRADDLE-BUG — $5 REWARD! ★[/color][/b]\n"
				+ "[i]\"My champion straddle-bug wandered off somewhere around Angel's Camp before we could settle where he was bound! Safe return to [b]Jim Smiley[/b] pays FIVE DOLLARS CASH on the spot!\"[/i]\n\n"
				+ "[b]CALAVERAS COUNTY BROADSIDES[/b]\n"
				+ "• [b]SUNDAY CAMP-MEETING:[/b] South of Main Street. Parson Walker preaching—his wife is recovering nicely by Providence!\n"
				+ "• [b]BIG FLUME CONSTRUCTION:[/b] Timber crew needed along Angels Creek to finish the water flume.\n"
				+ "• [b]CALAVERAS GENERAL STORE:[/b] Fresh cornmeal, gold pans, birdshot, candles, and camp tools now stocked by Hiram Briggs.\n"
				+ "• [b]STAGECOACH SCHEDULE:[/b] Weekly coaches from Sonora and Mokelumne Hill—weather and mud permitting."
			)
		"covered_wagon":
			if GameState.bug_quest_state == "lost":
				GameState.bug_quest_state = "carrying"
				GameState.add_item("straddle_bug", 1)
				GameState.unlock_achievement("egg_found_bug")
				if audio_mgr: audio_mgr.play_points()
				ui.open_info(
					"Inside the Covered Wagon — A Stowaway!",
					"You lift the dusty canvas flap of the prairie schooner wagon and peer inside—and there, curled up fast asleep on a folded red wool blanket, is [b]Jim Smiley's missing straddle-bug[/b]!\n\n"
					+ "Looks like he wasn't headed for Mexico after all—just sneaking a cozy afternoon nap out of the Sierra sun.\n\n"
					+ "You gently scoop the [color=#ffd966]Sleeping Straddle-Bug[/color] into your satchel. Return him to [b]Jim Smiley[/b] on Main Street for your [color=#9be894]$5 reward[/color]!"
				)
			elif GameState.bug_quest_state == "carrying":
				ui.open_info(
					"Inside the Covered Wagon",
					"Only dusty flour sacks, coiled rope, and the folded red wool blanket remain—Jim Smiley's sleeping straddle-bug is safely tucked inside your satchel!"
				)
			else:
				ui.open_info(
					"Prairie Schooner Covered Wagon",
					"A sturdy Gold-Rush freight wagon parked along the south edge of Main Street, stocked with canvas tarps, tools, and blankets for the Sonora trail."
				)
		"nag_corral":
			ui.open_info(
				"Smiley's Corral — The Fifteen-Minute Nag & Fence Birds",
				"A wheezing bay mare stands inside the split-rail corral with a worn Western saddle—the camp boys call her [i]'the fifteen-minute nag'[/i], swearing she coughs and scatters her legs to finish a neck ahead at the fag-end of every race.\n\nNearby, a proud fighting rooster struts in the dust while two little birds perch on the fence—just waiting for Jim Smiley to bet which one will fly first!"
			)
		"yellow_cow":
			GameState.unlock_achievement("know_yellow_cow")
			ui.open_info(
				"Smiley's Yeller One-Eyed Cow",
				"Sure enough—just as Simon Wheeler tried to tell you at the tavern door! Standing lazily in the corral is Jim Smiley's [b]yeller one-eyed cow[/b], swatting flies with nothing for a tail but [i]\"a short stump like a bannanner.\"[/i]"
			)
		"pup_memorial":
			if GameState.dog_homage_quest_state == "carrying" and GameState.has_item("dog_homage"):
				GameState.remove_item("dog_homage", 1)
				GameState.dog_homage_quest_state = "posted"
				GameState.unlock_achievement("quest_dog_homage_posted")
				if audio_mgr: audio_mgr.play_points()
				ui.open_info(
					"Homage Posted on Andrew Jackson's Doghouse!",
					"With a brass tack, you pin Sluice-Box Pete's hand-written homage squarely onto the weathered pine boards of Andrew Jackson's empty doghouse:\n\n"
					+ "[i][color=#f2d17b]\"Here's to Andrew Jackson — the gamest little bull-pup in Calaveras County. Never barked, never bragged, and never quit till fate dealt him an unfair fight. Sleep easy, old boy. — Sluice-Box Pete\"[/color][/i]\n\n"
					+ "[b]Return to Sluice-Box Pete[/b] up by the Big Flume on Angels Creek to let him know his homage is posted!"
				)
			elif GameState.dog_homage_quest_state == "posted" or GameState.dog_homage_quest_state == "complete":
				ui.open_info(
					"Andrew Jackson's Doghouse & Hand-Written Homage",
					"Pinned neatly to the front of the weathered doghouse beside the wooden cross is Sluice-Box Pete's hand-written tribute:\n\n"
					+ "[i][color=#f2d17b]\"Here's to Andrew Jackson — the gamest little bull-pup in Calaveras County. Never barked, never bragged, and never quit till fate dealt him an unfair fight. Sleep easy, old boy. — Sluice-Box Pete\"[/color][/i]"
				)
			else:
				ui.open_info(
					"Andrew Jackson's Empty Doghouse & Wooden Marker",
					"An empty weathered pine doghouse stands quietly beside Smiley's corral, next to a small hand-carved marker:\n\n"
					+ "[i]\"Here lies Andrew Jackson — a little small bull-pup with genius, who never let go of a hind-leg holt till fate dealt him an unfair hand.\"[/i]\n\n"
					+ "Old camp hands say Sluice-Box Pete up by the Big Flume was mighty fond of that little pup."
				)
		"pond_view":
			if audio_mgr: audio_mgr.play_croak(0.45)
			ui.open_frog_catching()

func _on_view_switch_requested() -> void:
	if audio_mgr:
		audio_mgr.play_ui_click()
	player.cycle_view_mode()

func _on_view_mode_changed(mode_index: int, mode_label: String) -> void:
	ui.set_view_mode_label(mode_label, mode_index == Player3D.MODE_FIRST_PERSON)

func _on_dialogue_submitted(npc_id: String, text: String) -> void:
	rag.ask_npc(npc_id, text)

func _on_rag_response(npc_id: String, reply: String, retrieved: Array, mode_used: String) -> void:
	var npc_name := npc_id
	for n in npcs:
		if n.npc_id == npc_id:
			npc_name = n.get_effective_name()
			break
	var hist: Array = rag.conversation_history.get(npc_id, [])
	var last_asked := ""
	for i in range(hist.size() - 1, -1, -1):
		if String(hist[i].get("role", "")) == "user":
			last_asked = String(hist[i].get("text", ""))
			break
	if not last_asked.is_empty():
		GameState.record_dialogue(npc_name, last_asked, reply)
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

func _on_contest_prerequisites_missing(missing_items: bool, missing_pond: bool) -> void:
	if audio_mgr:
		audio_mgr.play_thud()
	var bullets: Array = []
	if missing_items:
		bullets.append("• [b]Missing Items:[/b] You don't yet have everything in your satchel that you'll need to pull off Mark Twain's trick while Smiley is away.")
	if missing_pond:
		bullets.append("• [b]Frog Pond Challenge Incomplete:[/b] You must win the Frog Pond challenge beneath the pines and aspens first so only the best jumper remains.")
	ui.open_info(
		"⚠ Game Notice — Not Ready for the Contest Yet",
		"You cannot start the $40 Jumping Frog Contest just yet:\n\n"
		+ "\n\n".join(bullets)
		+ "\n\n[i]Keep exploring Angel's Camp and come back to Jim Smiley once you're prepared![/i]"
	)

func _on_modal_state_changed(is_open: bool) -> void:
	player.movement_locked = is_open
