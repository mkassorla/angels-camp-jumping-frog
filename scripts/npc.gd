extends Node2D
class_name NPCEntity

signal smiley_returned_with_frog()

var npc_id: String = ""
var display_name: String = ""
var subtitle: String = ""
var home_pos: Vector2 = Vector2.ZERO
var interact_radius: float = 72.0

var _time: float = 0.0
var _smoke_puffs: Array = []

# Smiley frog-fetch waypoint state machine
var _fetch_state: String = "home" # "home", "going_out", "catching", "returning"
var _waypoints: Array = []
var _wp_idx: int = 0
var _catch_wait: float = 0.0
const SMILEY_SPEED := 105.0

func setup(p_id: String, p_name: String, p_sub: String, p_pos: Vector2) -> void:
	npc_id = p_id
	display_name = p_name
	subtitle = p_sub
	home_pos = p_pos
	position = p_pos
	z_index = 4

func start_frog_fetch() -> void:
	if npc_id != "smiley":
		return
	_fetch_state = "going_out"
	_waypoints = [
		Vector2(1150, 745),
		Vector2(1585, 780),
		Vector2(1790, 725),
		Vector2(1900, 520)
	]
	_wp_idx = 0
	_catch_wait = 14.0

func hurry_smiley_back() -> void:
	if npc_id != "smiley" or _fetch_state == "home":
		return
	# Fast-forward Smiley close to home so the player never has to sit idle once ready
	_fetch_state = "returning"
	_waypoints = [home_pos]
	_wp_idx = 0
	position = home_pos + Vector2(180, 15)

func is_away_fetching() -> bool:
	return npc_id == "smiley" and _fetch_state != "home"

func get_effective_name() -> String:
	if npc_id == "twain":
		return "Mark Twain" if GameState.twain_identity_known else "Stranger in White"
	return display_name

func _process(delta: float) -> void:
	_time += delta

	# Corncob pipe smoke wisps for Mark Twain!
	if npc_id == "twain":
		if randf() < delta * 2.4:
			_smoke_puffs.append({"pos": Vector2(10, -14), "age": 0.0, "drift": randf_range(-5, 9)})
		var idx := _smoke_puffs.size() - 1
		while idx >= 0:
			_smoke_puffs[idx]["age"] += delta
			_smoke_puffs[idx]["pos"] += Vector2(float(_smoke_puffs[idx]["drift"]) * delta, -16.0 * delta)
			if float(_smoke_puffs[idx]["age"]) > 2.2:
				_smoke_puffs.remove_at(idx)
			idx -= 1

	# Smiley's physical walk to the swamp & back
	if npc_id == "smiley" and _fetch_state != "home":
		_update_smiley_fetch(delta)

	queue_redraw()

func _update_smiley_fetch(delta: float) -> void:
	if _fetch_state == "going_out":
		var target: Vector2 = _waypoints[_wp_idx]
		var diff := target - position
		if diff.length() < 8.0:
			_wp_idx += 1
			if _wp_idx >= _waypoints.size():
				_fetch_state = "catching"
		else:
			position += diff.normalized() * SMILEY_SPEED * delta
	elif _fetch_state == "catching":
		# Slopping around in the mud at the pond edge
		position.x += sin(_time * 4.0) * 12.0 * delta
		_catch_wait -= delta
		if _catch_wait <= 0.0:
			_fetch_state = "returning"
			_waypoints = [
				Vector2(1790, 725),
				Vector2(1585, 780),
				Vector2(1150, 745),
				home_pos
			]
			_wp_idx = 0
	elif _fetch_state == "returning":
		var target2: Vector2 = _waypoints[_wp_idx]
		var diff2 := target2 - position
		if diff2.length() < 8.0:
			_wp_idx += 1
			if _wp_idx >= _waypoints.size():
				position = home_pos
				_fetch_state = "home"
				GameState.set_contest_state(GameState.CONTEST_READY)
				smiley_returned_with_frog.emit()
		else:
			position += diff2.normalized() * (SMILEY_SPEED * 1.15) * delta

func _draw() -> void:
	var idle_bob := sin(_time * 2.2 + home_pos.x * 0.02) * 1.2
	if _fetch_state == "going_out" or _fetch_state == "returning":
		idle_bob = absf(sin(_time * 10.0)) * 2.5

	# Shadow
	draw_circle(Vector2(0, 12), 13.0, Color(0, 0, 0, 0.28))

	match npc_id:
		"twain":
			# Signature immaculate WHITE SUIT, wild white hair, white mustache, corncob pipe!
			draw_rect(Rect2(-11, -8 - idle_bob, 22, 19), Color(0.95, 0.94, 0.90))
			draw_rect(Rect2(-11, -8 - idle_bob, 22, 19), Color(0.75, 0.73, 0.68), false, 1.5)
			draw_line(Vector2(0, -6 - idle_bob), Vector2(0, 8 - idle_bob), Color(0.18, 0.16, 0.16), 2.0) # Dark string tie
			# Face
			draw_circle(Vector2(0, -15 - idle_bob), 8.2, Color(0.92, 0.79, 0.68))
			# Wild shock of white hair!
			draw_circle(Vector2(-7, -20 - idle_bob), 5.5, Color(0.95, 0.95, 0.96))
			draw_circle(Vector2(7, -20 - idle_bob), 5.5, Color(0.95, 0.95, 0.96))
			draw_circle(Vector2(0, -23 - idle_bob), 7.0, Color(0.96, 0.96, 0.97))
			# Bushy white mustache
			draw_rect(Rect2(-5, -13 - idle_bob, 10, 3), Color(0.96, 0.96, 0.97))
			# Corncob pipe!
			draw_line(Vector2(4, -12 - idle_bob), Vector2(12, -11 - idle_bob), Color(0.45, 0.28, 0.14), 2.0)
			draw_rect(Rect2(10, -15 - idle_bob, 5, 6), Color(0.86, 0.72, 0.36)) # Corncob bowl
			# Rising pipe smoke wisps
			for p in _smoke_puffs:
				var a := clampf(1.0 - float(p["age"]) / 2.2, 0.0, 0.55)
				var r := 2.2 + float(p["age"]) * 3.5
				draw_circle(p["pos"], r, Color(0.90, 0.90, 0.94, a))

		"wheeler":
			# Fat, bald-headed, gentle-faced Simon Wheeler by the bar-room stove
			draw_circle(Vector2(0, 1 - idle_bob), 13.0, Color(0.48, 0.39, 0.30)) # Round waist
			draw_line(Vector2(-5, -8 - idle_bob), Vector2(-5, 9 - idle_bob), Color(0.32, 0.18, 0.10), 2.0) # Suspenders
			draw_line(Vector2(5, -8 - idle_bob), Vector2(5, 9 - idle_bob), Color(0.32, 0.18, 0.10), 2.0)
			# Bald head with soft side fringe
			draw_circle(Vector2(0, -14 - idle_bob), 9.0, Color(0.94, 0.80, 0.68))
			draw_circle(Vector2(-8, -14 - idle_bob), 3.0, Color(0.82, 0.82, 0.84))
			draw_circle(Vector2(8, -14 - idle_bob), 3.0, Color(0.82, 0.82, 0.84))
			draw_circle(Vector2(-2, -18 - idle_bob), 2.5, Color(1.0, 0.92, 0.84, 0.6)) # Bald shine

		"smiley":
			# Jim Smiley: burgundy gambler's waistcoat, rolled white sleeves, derby hat
			draw_rect(Rect2(-10, -8 - idle_bob, 20, 19), Color(0.56, 0.16, 0.18))
			draw_rect(Rect2(-13, -7 - idle_bob, 4, 12), Color(0.92, 0.88, 0.80))
			draw_rect(Rect2(9, -7 - idle_bob, 4, 12), Color(0.92, 0.88, 0.80))
			draw_circle(Vector2(0, -15 - idle_bob), 8.0, Color(0.91, 0.76, 0.62))
			# Gambler's bowler/derby hat
			draw_circle(Vector2(0, -21 - idle_bob), 10.5, Color(0.18, 0.14, 0.12))
			draw_circle(Vector2(0, -23 - idle_bob), 7.0, Color(0.24, 0.19, 0.16))
			# If returning with the swamp frog, show little green frog in his hands!
			if _fetch_state == "returning" or GameState.contest_state == GameState.CONTEST_READY:
				draw_circle(Vector2(10, -2 - idle_bob), 5.0, Color(0.28, 0.68, 0.24))

		"gus":
			# Barkeeper in crisp apron
			draw_rect(Rect2(-10, -8 - idle_bob, 20, 19), Color(0.32, 0.26, 0.22))
			draw_rect(Rect2(-7, -5 - idle_bob, 14, 15), Color(0.92, 0.90, 0.84)) # Apron
			draw_circle(Vector2(0, -15 - idle_bob), 8.0, Color(0.88, 0.72, 0.58))
			draw_rect(Rect2(-6, -13 - idle_bob, 12, 3), Color(0.36, 0.24, 0.14)) # Mustache

		"hiram":
			# Storekeeper in green vest & spectacles
			draw_rect(Rect2(-10, -8 - idle_bob, 20, 19), Color(0.22, 0.40, 0.28))
			draw_circle(Vector2(0, -15 - idle_bob), 8.0, Color(0.92, 0.78, 0.65))
			draw_circle(Vector2(-3, -15 - idle_bob), 2.5, Color(0.82, 0.88, 0.95), false, 1.2)
			draw_circle(Vector2(3, -15 - idle_bob), 2.5, Color(0.82, 0.88, 0.95), false, 1.2)

		"parson":
			# Parson Walker in solemn black coat & white collar
			draw_rect(Rect2(-10, -8 - idle_bob, 20, 20), Color(0.14, 0.14, 0.16))
			draw_rect(Rect2(-3, -8 - idle_bob, 6, 4), Color(0.96, 0.96, 0.96)) # Collar
			draw_circle(Vector2(0, -15 - idle_bob), 8.0, Color(0.92, 0.79, 0.68))
			draw_circle(Vector2(0, -21 - idle_bob), 11.0, Color(0.12, 0.12, 0.14))

		"pete":
			# Sluice-Box Pete in red flannel & grizzled beard
			draw_rect(Rect2(-10, -8 - idle_bob, 20, 19), Color(0.68, 0.22, 0.18))
			draw_circle(Vector2(0, -15 - idle_bob), 8.0, Color(0.88, 0.72, 0.58))
			draw_circle(Vector2(0, -10 - idle_bob), 6.5, Color(0.66, 0.64, 0.62)) # Beard
			draw_circle(Vector2(0, -21 - idle_bob), 11.5, Color(0.45, 0.34, 0.20))

		_:
			# Miner Jed
			draw_rect(Rect2(-10, -8 - idle_bob, 20, 19), Color(0.55, 0.42, 0.24))
			draw_circle(Vector2(0, -15 - idle_bob), 8.0, Color(0.90, 0.75, 0.60))
			draw_circle(Vector2(0, -20 - idle_bob), 10.0, Color(0.32, 0.22, 0.14))

	# Subtle nameplate above NPC (Twain stays subtle as "Stranger in White" until discovered!)
	var label := get_effective_name()
	var name_col := Color(0.95, 0.90, 0.74, 0.88)
	if npc_id == "twain" and not GameState.twain_identity_known:
		name_col = Color(0.84, 0.82, 0.76, 0.62) # Extra understated easter egg!
	var font := ThemeDB.fallback_font
	var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_rect(Rect2(-tw * 0.5 - 5, -42, tw + 10, 16), Color(0.08, 0.06, 0.04, 0.58))
	draw_string(font, Vector2(-tw * 0.5, -30), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, name_col)
