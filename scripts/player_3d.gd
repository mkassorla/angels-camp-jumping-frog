extends CharacterBody3D
class_name Player3D

signal view_mode_changed(mode_index: int, mode_label: String)
signal arrived_at_destination()

const MODE_FIRST_PERSON := 0
const MODE_THIRD_PERSON := 1
const MODE_OVERVIEW := 2

const MOVE_SPEED := 7.8
const TURN_SPEED := 2.2
const GRAVITY := 18.0

var movement_locked: bool = false
var view_mode: int = MODE_FIRST_PERSON

var _yaw: float = 0.0 # 0 = facing -Z (north toward Angel's Tavern & General Store!)
var _pitch: float = -0.05
var _dragging_look: bool = false
var _drag_distance: float = 0.0
var _walk_bob: float = 0.0
var _zoom_offset: float = 0.0

# Mouse Click-to-Walk state
var _has_move_target: bool = false
var _move_target: Vector3 = Vector3.ZERO
var _stop_radius: float = 0.55
var _stuck_timer: float = 0.0
var _dest_marker: MeshInstance3D

var _cam_pivot: Node3D
var _camera: Camera3D
var _avatar: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _right_arm: Node3D

func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)

	_build_avatar()
	_build_destination_marker()

	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(0, 1.65, 0)
	add_child(_cam_pivot)

	_camera = Camera3D.new()
	_camera.fov = 66.0
	_camera.near = 0.12
	_camera.far = 220.0
	_camera.current = true
	_cam_pivot.add_child(_camera)

	_apply_view_visibility()

func _build_destination_marker() -> void:
	# Glowing golden ring on the ground showing where you clicked to walk
	_dest_marker = MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 0.52
	ring.bottom_radius = 0.52
	ring.height = 0.04
	ring.radial_segments = 20
	_dest_marker.mesh = ring
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.35, 0.65)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.82, 0.30)
	mat.emission_energy_multiplier = 1.6
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dest_marker.material_override = mat
	_dest_marker.top_level = true
	_dest_marker.visible = false
	add_child(_dest_marker)

func _build_avatar() -> void:
	_avatar = Node3D.new()
	add_child(_avatar)

	var coat_mat := StandardMaterial3D.new()
	coat_mat.albedo_texture = TextureFactory.get_fabric("player_coat", Color(0.20, 0.28, 0.42), Color(0.14, 0.20, 0.32))
	coat_mat.roughness = 0.85
	var vest_mat := StandardMaterial3D.new()
	vest_mat.albedo_texture = TextureFactory.get_fabric("player_vest", Color(0.76, 0.68, 0.54), Color(0.64, 0.55, 0.42))
	var pants_mat := StandardMaterial3D.new()
	pants_mat.albedo_texture = TextureFactory.get_denim("player_denim", 0.18)
	pants_mat.roughness = 0.92
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.92, 0.78, 0.64)
	var hat_mat := StandardMaterial3D.new()
	hat_mat.albedo_color = Color(0.34, 0.22, 0.13)
	var band_mat := StandardMaterial3D.new()
	band_mat.albedo_color = Color(0.84, 0.66, 0.26)
	var boot_mat := StandardMaterial3D.new()
	boot_mat.albedo_color = Color(0.18, 0.11, 0.06)

	# Sculpted legs & boots
	_left_leg = Node3D.new()
	_left_leg.position = Vector3(-0.14, 0.76, 0)
	_avatar.add_child(_left_leg)
	_left_leg.add_child(_make_cap(0.10, 0.64, Vector3(0, -0.32, 0), pants_mat))
	_left_leg.add_child(_make_cyl(0.105, 0.10, 0.24, Vector3(0, -0.62, 0), boot_mat))

	_right_leg = Node3D.new()
	_right_leg.position = Vector3(0.14, 0.76, 0)
	_avatar.add_child(_right_leg)
	_right_leg.add_child(_make_cap(0.10, 0.64, Vector3(0, -0.32, 0), pants_mat))
	_right_leg.add_child(_make_cyl(0.105, 0.10, 0.24, Vector3(0, -0.62, 0), boot_mat))

	# Tapered duster coat, shoulders, coat skirt & vest
	_avatar.add_child(_make_cyl(0.28, 0.23, 0.62, Vector3(0, 1.12, 0), coat_mat))
	_avatar.add_child(_make_cyl(0.24, 0.30, 0.36, Vector3(0, 0.74, 0), coat_mat))
	_avatar.add_child(_make_cyl(0.14, 0.10, 0.42, Vector3(0, 1.18, -0.14), vest_mat))
	_avatar.add_child(_make_cyl(0.25, 0.25, 0.06, Vector3(0, 0.88, 0), boot_mat))

	# Sculpted arms
	_left_arm = Node3D.new()
	_left_arm.position = Vector3(-0.33, 1.38, 0)
	_avatar.add_child(_left_arm)
	_left_arm.add_child(_make_cap(0.08, 0.54, Vector3(0, -0.24, 0), coat_mat))

	_right_arm = Node3D.new()
	_right_arm.position = Vector3(0.33, 1.38, 0)
	_avatar.add_child(_right_arm)
	_right_arm.add_child(_make_cap(0.08, 0.54, Vector3(0, -0.24, 0), coat_mat))

	# Neck, Head & Wide-Brimmed Frontier Hat
	_avatar.add_child(_make_cyl(0.08, 0.09, 0.16, Vector3(0, 1.50, 0), skin_mat))
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.20
	hs.height = 0.42
	head.mesh = hs
	head.material_override = skin_mat
	head.position = Vector3(0, 1.68, 0)
	_avatar.add_child(head)

	_avatar.add_child(_make_cyl(0.39, 0.41, 0.045, Vector3(0, 1.84, 0), hat_mat))
	_avatar.add_child(_make_cyl(0.18, 0.22, 0.22, Vector3(0, 1.96, 0), hat_mat))
	_avatar.add_child(_make_cyl(0.225, 0.225, 0.045, Vector3(0, 1.88, 0), band_mat))

	MeshBatcher.merge_into_single(_left_leg, [], "PlayerLeftLeg")
	MeshBatcher.merge_into_single(_right_leg, [], "PlayerRightLeg")
	MeshBatcher.merge_into_single(_left_arm, [], "PlayerLeftArm")
	MeshBatcher.merge_into_single(_right_arm, [], "PlayerRightArm")
	MeshBatcher.merge_into_single(_avatar, [_left_leg, _right_leg, _left_arm, _right_arm], "PlayerBody")

func _make_cap(r: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	mi.mesh = c
	mi.material_override = mat
	mi.position = pos
	return mi

func _make_cyl(rt: float, rb: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	return mi

func set_move_destination(world_pos: Vector3, stop_dist: float = 0.55) -> void:
	if movement_locked:
		return
	_move_target = Vector3(
		clampf(world_pos.x, -40.0, 62.0),
		0.0,
		clampf(world_pos.z, -32.0, 32.0)
	)
	_stop_radius = maxf(0.45, stop_dist)
	_has_move_target = true
	_stuck_timer = 0.0
	if _dest_marker:
		_dest_marker.global_position = Vector3(_move_target.x, 0.14, _move_target.z)
		_dest_marker.visible = true

func clear_move_destination() -> void:
	_has_move_target = false
	_stuck_timer = 0.0
	if _dest_marker:
		_dest_marker.visible = false

func cycle_view_mode() -> void:
	view_mode = (view_mode + 1) % 3
	_zoom_offset = 0.0
	if view_mode == MODE_OVERVIEW:
		_pitch = -0.95
	elif view_mode == MODE_THIRD_PERSON:
		_pitch = -0.22
	else:
		_pitch = -0.04
	_apply_view_visibility()
	view_mode_changed.emit(view_mode, get_view_mode_label())

func get_view_mode_label() -> String:
	match view_mode:
		MODE_FIRST_PERSON: return "1st Person"
		MODE_THIRD_PERSON: return "3rd Person"
		_: return "Overview"

func get_active_camera() -> Camera3D:
	return _camera

func was_recent_drag() -> bool:
	return _drag_distance > 8.0

func _apply_view_visibility() -> void:
	if _avatar:
		_avatar.visible = (view_mode != MODE_FIRST_PERSON)

func stop_movement() -> void:
	velocity = Vector3.ZERO
	_dragging_look = false
	clear_move_destination()

func _unhandled_input(event: InputEvent) -> void:
	if movement_locked:
		_dragging_look = false
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				_dragging_look = true
				_drag_distance = 0.0
			else:
				_dragging_look = false
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_offset = clampf(_zoom_offset - 1.5, -5.0, 7.0)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_offset = clampf(_zoom_offset + 1.5, -5.0, 7.0)

	elif event is InputEventMouseMotion and _dragging_look:
		_drag_distance += event.relative.length()
		_yaw -= event.relative.x * 0.0055
		if view_mode != MODE_OVERVIEW:
			_pitch = clampf(_pitch - event.relative.y * 0.0045, -0.72, 0.55)

func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector3.ZERO
		clear_move_destination()
		return

	if view_mode != MODE_OVERVIEW:
		if Input.is_key_pressed(KEY_LEFT):
			_yaw += TURN_SPEED * delta
		if Input.is_key_pressed(KEY_RIGHT):
			_yaw -= TURN_SPEED * delta

	var forward_in := 0.0
	var strafe_in := 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		forward_in += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		forward_in -= 1.0

	if view_mode == MODE_OVERVIEW:
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			strafe_in -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			strafe_in += 1.0
	else:
		if Input.is_key_pressed(KEY_A):
			strafe_in -= 1.0
		if Input.is_key_pressed(KEY_D):
			strafe_in += 1.0

	var basis_yaw := Basis(Vector3.UP, _yaw)
	var fwd := -basis_yaw.z
	var right := basis_yaw.x
	var move_dir := Vector3.ZERO

	if absf(forward_in) > 0.01 or absf(strafe_in) > 0.01:
		# Manual keyboard input overrides click-to-walk cleanly
		clear_move_destination()
		move_dir = (fwd * forward_in + right * strafe_in).normalized()
	elif _has_move_target:
		var flat_diff := Vector2(_move_target.x - position.x, _move_target.z - position.z)
		if flat_diff.length() <= _stop_radius:
			clear_move_destination()
			arrived_at_destination.emit()
		else:
			var n2 := flat_diff.normalized()
			move_dir = Vector3(n2.x, 0.0, n2.y)
			# Gently face toward where you're walking when not dragging camera
			var desired_yaw := atan2(-move_dir.x, -move_dir.z)
			if not _dragging_look and view_mode == MODE_FIRST_PERSON:
				_yaw = lerp_angle(_yaw, desired_yaw, clampf(delta * 4.2, 0.0, 1.0))

	if move_dir.length() > 0.01:
		velocity.x = move_dir.x * MOVE_SPEED
		velocity.z = move_dir.z * MOVE_SPEED
		_walk_bob += delta * 10.5
		if _has_move_target or view_mode == MODE_OVERVIEW:
			_avatar.rotation.y = lerp_angle(_avatar.rotation.y, atan2(-move_dir.x, -move_dir.z), clampf(delta * 10.0, 0.0, 1.0))
		else:
			_avatar.rotation.y = _yaw
	else:
		velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 14.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 14.0, 0.0, 1.0))
		_walk_bob = 0.0
		if view_mode != MODE_OVERVIEW:
			_avatar.rotation.y = _yaw

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	var prev_pos := position
	move_and_slide()

	# Prevent endlessly walking into a wall if player clicked behind one
	if _has_move_target:
		var moved := Vector2(position.x - prev_pos.x, position.z - prev_pos.z).length()
		if moved < 0.025:
			_stuck_timer += delta
			if _stuck_timer > 0.65:
				clear_move_destination()
		else:
			_stuck_timer = 0.0

	# Animate swinging limbs & destination ring pulse
	var stride := sin(_walk_bob) * 0.45
	_left_leg.rotation.x = stride
	_right_leg.rotation.x = -stride
	_left_arm.rotation.x = -stride * 0.65
	_right_arm.rotation.x = stride * 0.65
	if _dest_marker and _dest_marker.visible:
		var pulse := 0.9 + 0.16 * sin(Time.get_ticks_msec() * 0.008)
		_dest_marker.scale = Vector3(pulse, 1.0, pulse)

	# Smooth camera transition across 1st Person / 3rd Person / Overview!
	_cam_pivot.rotation.y = _yaw
	var target_cam_pos := Vector3.ZERO
	var target_pitch := _pitch

	if view_mode == MODE_FIRST_PERSON:
		var bob_y := absf(sin(_walk_bob)) * 0.045 if move_dir.length() > 0.01 else 0.0
		target_cam_pos = Vector3(0.0, bob_y, 0.0)
	elif view_mode == MODE_THIRD_PERSON:
		var dist3 := clampf(4.6 + _zoom_offset * 0.4, 2.6, 8.5)
		target_cam_pos = Vector3(0.0, 1.35 + _zoom_offset * 0.1, dist3)
		target_pitch = clampf(_pitch, -0.55, 0.15)
	else:
		var ov_h := clampf(19.5 + _zoom_offset * 1.1, 12.0, 28.0)
		var ov_z := clampf(13.5 + _zoom_offset * 0.8, 8.0, 20.0)
		target_cam_pos = Vector3(0.0, ov_h, ov_z)
		target_pitch = -0.96

	_camera.position = _camera.position.lerp(target_cam_pos, clampf(delta * 8.0, 0.0, 1.0))
	_camera.rotation.x = lerpf(_camera.rotation.x, target_pitch, clampf(delta * 10.0, 0.0, 1.0))
