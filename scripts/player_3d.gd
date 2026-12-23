extends CharacterBody3D
class_name Player3D

signal view_mode_changed(mode_index: int, mode_label: String)

const MODE_FIRST_PERSON := 0
const MODE_THIRD_PERSON := 1
const MODE_OVERVIEW := 2

const MOVE_SPEED := 7.6
const TURN_SPEED := 2.2
const GRAVITY := 18.0

var movement_locked: bool = false
var view_mode: int = MODE_FIRST_PERSON

var _yaw: float = 0.0 # 0 = facing -Z (north toward Angel's Tavern & General Store!)
var _pitch: float = -0.05
var _dragging_look: bool = false
var _drag_distance: float = 0.0
var _walk_bob: float = 0.0

var _cam_pivot: Node3D
var _camera: Camera3D
var _avatar: Node3D
var _left_boot: MeshInstance3D
var _right_boot: MeshInstance3D

func _ready() -> void:
	# Capsule collision
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)

	# Build visible 3D Gold-Rush Traveler avatar (shown in 3rd Person & Overview!)
	_build_avatar()

	# Camera rig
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

func _build_avatar() -> void:
	_avatar = Node3D.new()
	add_child(_avatar)

	var coat_mat := StandardMaterial3D.new()
	coat_mat.albedo_color = Color(0.20, 0.28, 0.42)
	var vest_mat := StandardMaterial3D.new()
	vest_mat.albedo_color = Color(0.76, 0.68, 0.54)
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.92, 0.78, 0.64)
	var hat_mat := StandardMaterial3D.new()
	hat_mat.albedo_color = Color(0.36, 0.23, 0.13)
	var boot_mat := StandardMaterial3D.new()
	boot_mat.albedo_color = Color(0.20, 0.12, 0.07)

	# Boots
	_left_boot = _make_mesh_box(Vector3(0.22, 0.48, 0.28), Vector3(-0.16, 0.24, 0), boot_mat)
	_right_boot = _make_mesh_box(Vector3(0.22, 0.48, 0.28), Vector3(0.16, 0.24, 0), boot_mat)
	_avatar.add_child(_left_boot)
	_avatar.add_child(_right_boot)

	# Duster coat & vest
	_avatar.add_child(_make_mesh_box(Vector3(0.62, 0.88, 0.36), Vector3(0, 0.92, 0), coat_mat))
	_avatar.add_child(_make_mesh_box(Vector3(0.26, 0.70, 0.38), Vector3(0, 0.96, -0.02), vest_mat))

	# Head
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.22
	hs.height = 0.44
	head.mesh = hs
	head.material_override = skin_mat
	head.position = Vector3(0, 1.56, 0)
	_avatar.add_child(head)

	# Wide-brimmed frontier hat
	var brim := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.40
	bm.bottom_radius = 0.42
	bm.height = 0.06
	brim.mesh = bm
	brim.material_override = hat_mat
	brim.position = Vector3(0, 1.76, 0)
	_avatar.add_child(brim)

	var crown := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.20
	cm.bottom_radius = 0.24
	cm.height = 0.22
	crown.mesh = cm
	crown.material_override = hat_mat
	crown.position = Vector3(0, 1.88, 0)
	_avatar.add_child(crown)

func _make_mesh_box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	return mi

func cycle_view_mode() -> void:
	view_mode = (view_mode + 1) % 3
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

	elif event is InputEventMouseMotion and _dragging_look:
		_drag_distance += event.relative.length()
		_yaw -= event.relative.x * 0.0055
		if view_mode != MODE_OVERVIEW:
			_pitch = clampf(_pitch - event.relative.y * 0.0045, -0.72, 0.55)

func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector3.ZERO
		return

	# Keyboard smooth turning (Left/Right arrows in 1st/3rd person)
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
	var move_dir := (fwd * forward_in + right * strafe_in)
	if move_dir.length() > 0.01:
		move_dir = move_dir.normalized()
		velocity.x = move_dir.x * MOVE_SPEED
		velocity.z = move_dir.z * MOVE_SPEED
		_walk_bob += delta * 10.5
		if view_mode == MODE_OVERVIEW:
			_avatar.rotation.y = atan2(-move_dir.x, -move_dir.z)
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

	move_and_slide()

	# Animate boots
	var stride := sin(_walk_bob) * 0.14
	_left_boot.position.z = stride
	_right_boot.position.z = -stride

	# Smooth camera transition across 1st Person / 3rd Person / Overview!
	_cam_pivot.rotation.y = _yaw
	var target_cam_pos := Vector3.ZERO
	var target_pitch := _pitch

	if view_mode == MODE_FIRST_PERSON:
		var bob_y := absf(sin(_walk_bob)) * 0.045 if move_dir.length() > 0.01 else 0.0
		target_cam_pos = Vector3(0.0, bob_y, 0.0)
	elif view_mode == MODE_THIRD_PERSON:
		target_cam_pos = Vector3(0.0, 1.35, 4.6)
		target_pitch = clampf(_pitch, -0.55, 0.15)
	else:
		target_cam_pos = Vector3(0.0, 19.5, 13.5)
		target_pitch = -0.96

	_camera.position = _camera.position.lerp(target_cam_pos, clampf(delta * 8.0, 0.0, 1.0))
	_camera.rotation.x = lerpf(_camera.rotation.x, target_pitch, clampf(delta * 10.0, 0.0, 1.0))
