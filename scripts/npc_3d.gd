extends Node3D
class_name NPC3D

signal smiley_returned_with_frog()

var npc_id: String = ""
var display_name: String = ""
var subtitle: String = ""
var home_pos: Vector3 = Vector3.ZERO
var interact_radius: float = 3.8

var _body_root: Node3D
var _name_label: Label3D
var _held_frog: MeshInstance3D
var _smoke_nodes: Array = []
var _smoke_mat: StandardMaterial3D
var _time: float = 0.0

# Smiley 3D walk-to-swamp state machine
var _fetch_state: String = "home"
var _waypoints: Array = []
var _wp_idx: int = 0
var _catch_wait: float = 0.0
const SMILEY_SPEED := 5.2

func setup(p_id: String, p_name: String, p_sub: String, p_pos: Vector3, face_yaw: float = 0.0) -> void:
	npc_id = p_id
	display_name = p_name
	subtitle = p_sub
	home_pos = p_pos
	position = p_pos
	rotation.y = face_yaw
	_build_model()

func _mat(col: Color, rough: float = 0.85, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 12
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _add_cyl(parent: Node3D, rt: float, rb: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _build_model() -> void:
	_body_root = Node3D.new()
	add_child(_body_root)

	var skin := _mat(Color(0.92, 0.78, 0.65))
	var pants := _mat(Color(0.24, 0.19, 0.14))
	var white_suit := _mat(Color(0.96, 0.95, 0.91))
	var white_hair := _mat(Color(0.96, 0.96, 0.97))

	# Legs (white trousers for Mark Twain!)
	var leg_mat := white_suit if npc_id == "twain" else pants
	_add_box(_body_root, Vector3(0.22, 0.72, 0.24), Vector3(-0.15, 0.36, 0), leg_mat)
	_add_box(_body_root, Vector3(0.22, 0.72, 0.24), Vector3(0.15, 0.36, 0), leg_mat)

	match npc_id:
		"twain":
			# Signature immaculate WHITE SUIT, dark string tie, wild white hair, white mustache, CORNCOB PIPE!
			_add_box(_body_root, Vector3(0.66, 0.86, 0.36), Vector3(0, 1.12, 0), white_suit)
			_add_box(_body_root, Vector3(0.08, 0.34, 0.38), Vector3(0, 1.32, 0.02), _mat(Color(0.14, 0.12, 0.12))) # String tie
			_add_sphere(_body_root, 0.23, Vector3(0, 1.74, 0), skin)
			# Wild shock of white hair!
			_add_sphere(_body_root, 0.22, Vector3(0, 1.88, -0.04), white_hair)
			_add_sphere(_body_root, 0.16, Vector3(-0.20, 1.82, -0.02), white_hair)
			_add_sphere(_body_root, 0.16, Vector3(0.20, 1.82, -0.02), white_hair)
			# Bushy white mustache
			_add_box(_body_root, Vector3(0.26, 0.08, 0.10), Vector3(0, 1.66, 0.21), white_hair)
			# Corncob pipe!
			_add_box(_body_root, Vector3(0.04, 0.04, 0.24), Vector3(0.10, 1.64, 0.30), _mat(Color(0.45, 0.28, 0.14)))
			_add_cyl(_body_root, 0.06, 0.05, 0.13, Vector3(0.10, 1.69, 0.40), _mat(Color(0.88, 0.74, 0.34))) # Corncob bowl
			_smoke_mat = _mat(Color(0.92, 0.92, 0.95), 0.95, 0.45)
			for i in range(4):
				var sm := _add_sphere(_body_root, 0.07, Vector3(0.10, 1.82 + float(i) * 0.2, 0.40), _smoke_mat)
				_smoke_nodes.append({"node": sm, "phase": float(i) * 0.55})

		"wheeler":
			# Fat, bald-headed, gentle-faced Simon Wheeler in suspenders
			_add_sphere(_body_root, 0.44, Vector3(0, 1.08, 0.04), _mat(Color(0.56, 0.48, 0.38))) # Round waistcoat
			_add_box(_body_root, Vector3(0.06, 0.74, 0.46), Vector3(-0.16, 1.16, 0.02), _mat(Color(0.32, 0.18, 0.10)))
			_add_box(_body_root, Vector3(0.06, 0.74, 0.46), Vector3(0.16, 1.16, 0.02), _mat(Color(0.32, 0.18, 0.10)))
			_add_sphere(_body_root, 0.25, Vector3(0, 1.72, 0), skin) # Bald dome
			_add_sphere(_body_root, 0.10, Vector3(-0.22, 1.72, -0.05), _mat(Color(0.82, 0.82, 0.84)))
			_add_sphere(_body_root, 0.10, Vector3(0.22, 1.72, -0.05), _mat(Color(0.82, 0.82, 0.84)))

		"smiley":
			# Jim Smiley: burgundy gambler's waistcoat, rolled sleeves, derby bowler hat
			_add_box(_body_root, Vector3(0.60, 0.84, 0.34), Vector3(0, 1.12, 0), _mat(Color(0.56, 0.15, 0.17)))
			_add_box(_body_root, Vector3(0.18, 0.58, 0.22), Vector3(-0.39, 1.16, 0), _mat(Color(0.92, 0.88, 0.80)))
			_add_box(_body_root, Vector3(0.18, 0.58, 0.22), Vector3(0.39, 1.16, 0), _mat(Color(0.92, 0.88, 0.80)))
			_add_sphere(_body_root, 0.22, Vector3(0, 1.73, 0), skin)
			_add_cyl(_body_root, 0.34, 0.36, 0.05, Vector3(0, 1.92, 0), _mat(Color(0.18, 0.14, 0.12)))
			_add_sphere(_body_root, 0.21, Vector3(0, 2.02, 0), _mat(Color(0.22, 0.18, 0.16)))
			# Swamp frog carried when returning!
			_held_frog = _add_sphere(_body_root, 0.16, Vector3(0.0, 1.18, 0.42), _mat(Color(0.26, 0.66, 0.24)))
			_held_frog.visible = false

		"gus":
			# Barkeeper in white apron
			_add_box(_body_root, Vector3(0.62, 0.84, 0.34), Vector3(0, 1.12, 0), _mat(Color(0.34, 0.26, 0.20)))
			_add_box(_body_root, Vector3(0.46, 0.82, 0.38), Vector3(0, 1.00, 0.02), _mat(Color(0.93, 0.91, 0.85)))
			_add_sphere(_body_root, 0.22, Vector3(0, 1.73, 0), skin)
			_add_box(_body_root, Vector3(0.24, 0.07, 0.09), Vector3(0, 1.65, 0.20), _mat(Color(0.36, 0.24, 0.14)))

		"hiram":
			# Storekeeper in green vest & brass spectacles
			_add_box(_body_root, Vector3(0.60, 0.84, 0.34), Vector3(0, 1.12, 0), _mat(Color(0.20, 0.40, 0.28)))
			_add_sphere(_body_root, 0.22, Vector3(0, 1.73, 0), skin)
			_add_box(_body_root, Vector3(0.26, 0.06, 0.05), Vector3(0, 1.75, 0.22), _mat(Color(0.84, 0.72, 0.30)))

		"parson":
			# Dignified preacher in black frock coat & white collar
			_add_box(_body_root, Vector3(0.62, 0.96, 0.36), Vector3(0, 1.08, 0), _mat(Color(0.14, 0.14, 0.16)))
			_add_box(_body_root, Vector3(0.20, 0.10, 0.38), Vector3(0, 1.50, 0.01), white_hair)
			_add_sphere(_body_root, 0.22, Vector3(0, 1.74, 0), skin)
			_add_cyl(_body_root, 0.36, 0.38, 0.05, Vector3(0, 1.94, 0), _mat(Color(0.12, 0.12, 0.14)))
			_add_cyl(_body_root, 0.20, 0.22, 0.22, Vector3(0, 2.06, 0), _mat(Color(0.12, 0.12, 0.14)))

		"pete":
			# Sluice-Box Pete in red flannel, beard & slouch hat
			_add_box(_body_root, Vector3(0.62, 0.84, 0.36), Vector3(0, 1.12, 0), _mat(Color(0.68, 0.22, 0.18)))
			_add_sphere(_body_root, 0.22, Vector3(0, 1.73, 0), skin)
			_add_sphere(_body_root, 0.19, Vector3(0, 1.60, 0.08), _mat(Color(0.66, 0.64, 0.62))) # Beard
			_add_cyl(_body_root, 0.40, 0.42, 0.06, Vector3(0, 1.94, 0), _mat(Color(0.45, 0.33, 0.19)))
			_add_cyl(_body_root, 0.20, 0.24, 0.20, Vector3(0, 2.05, 0), _mat(Color(0.45, 0.33, 0.19)))

		_:
			# Miner Jed
			_add_box(_body_root, Vector3(0.60, 0.84, 0.34), Vector3(0, 1.12, 0), _mat(Color(0.55, 0.41, 0.24)))
			_add_sphere(_body_root, 0.22, Vector3(0, 1.73, 0), skin)
			_add_cyl(_body_root, 0.36, 0.38, 0.05, Vector3(0, 1.93, 0), _mat(Color(0.32, 0.22, 0.14)))

	# Floating billboard nameplate (Mark Twain stays understated as "Stranger in White" until discovered!)
	_name_label = Label3D.new()
	_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_label.position = Vector3(0, 2.48, 0)
	_name_label.pixel_size = 0.0085
	_name_label.font_size = 34
	_name_label.outline_size = 8
	_name_label.outline_modulate = Color(0.08, 0.05, 0.03)
	_refresh_nameplate()
	add_child(_name_label)

func _refresh_nameplate() -> void:
	if _name_label == null:
		return
	_name_label.text = get_effective_name()
	if npc_id == "twain" and not GameState.twain_identity_known:
		_name_label.modulate = Color(0.86, 0.84, 0.78, 0.72)
	else:
		_name_label.modulate = Color(0.98, 0.90, 0.70, 0.95)

func get_effective_name() -> String:
	if npc_id == "twain":
		return "Mark Twain" if GameState.twain_identity_known else "Stranger in White"
	return display_name

func start_frog_fetch() -> void:
	if npc_id != "smiley":
		return
	_fetch_state = "going_out"
	_waypoints = [
		Vector3(6.0, 0.0, 2.2),
		Vector3(28.5, 0.0, 2.2),
		Vector3(36.0, 0.0, -2.5),
		Vector3(41.5, 0.0, -11.5)
	]
	_wp_idx = 0
	_catch_wait = 14.0

func hurry_smiley_back() -> void:
	if npc_id != "smiley" or _fetch_state == "home":
		return
	_fetch_state = "returning"
	_waypoints = [home_pos]
	_wp_idx = 0
	position = home_pos + Vector3(8.0, 0.0, 2.0)

func is_away_fetching() -> bool:
	return npc_id == "smiley" and _fetch_state != "home"

func _process(delta: float) -> void:
	_time += delta
	_refresh_nameplate()

	# Subtle idle breathing / walking bob
	if _fetch_state == "going_out" or _fetch_state == "returning":
		_body_root.position.y = absf(sin(_time * 10.0)) * 0.12
	else:
		_body_root.position.y = sin(_time * 2.1 + home_pos.x) * 0.03

	# Animated corncob pipe smoke puffs for Mark Twain!
	if npc_id == "twain":
		for sn in _smoke_nodes:
			var t := fmod(_time * 0.45 + float(sn["phase"]), 1.0)
			var n: MeshInstance3D = sn["node"]
			n.position = Vector3(0.10 + sin(_time + float(sn["phase"])) * 0.08, 1.78 + t * 0.95, 0.40 + t * 0.15)
			n.scale = Vector3.ONE * (0.65 + t * 1.4)

	# Show frog in Smiley's hands when returning or ready for contest
	if _held_frog:
		_held_frog.visible = (_fetch_state == "returning" or GameState.contest_state == GameState.CONTEST_READY)

	# Update Smiley's 3D walk to the swamp & back
	if npc_id == "smiley" and _fetch_state != "home":
		_update_smiley_fetch(delta)

func _update_smiley_fetch(delta: float) -> void:
	if _fetch_state == "going_out":
		var target: Vector3 = _waypoints[_wp_idx]
		var diff := target - position
		diff.y = 0.0
		if diff.length() < 0.6:
			_wp_idx += 1
			if _wp_idx >= _waypoints.size():
				_fetch_state = "catching"
		else:
			var dir := diff.normalized()
			position += dir * SMILEY_SPEED * delta
			rotation.y = atan2(dir.x, dir.z)
	elif _fetch_state == "catching":
		position.x += sin(_time * 4.0) * 0.6 * delta
		_catch_wait -= delta
		if _catch_wait <= 0.0:
			_fetch_state = "returning"
			_waypoints = [
				Vector3(36.0, 0.0, -2.5),
				Vector3(28.5, 0.0, 2.2),
				Vector3(6.0, 0.0, 2.2),
				home_pos
			]
			_wp_idx = 0
	elif _fetch_state == "returning":
		var target2: Vector3 = _waypoints[_wp_idx]
		var diff2 := target2 - position
		diff2.y = 0.0
		if diff2.length() < 0.6:
			_wp_idx += 1
			if _wp_idx >= _waypoints.size():
				position = home_pos
				rotation.y = 0.0
				_fetch_state = "home"
				GameState.set_contest_state(GameState.CONTEST_READY)
				smiley_returned_with_frog.emit()
		else:
			var dir2 := diff2.normalized()
			position += dir2 * (SMILEY_SPEED * 1.15) * delta
			rotation.y = atan2(dir2.x, dir2.z)
