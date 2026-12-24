extends RefCounted
class_name FrogFactory

static var _skin_mat: StandardMaterial3D
static var _belly_mat: StandardMaterial3D
static var _eye_iris_mat: StandardMaterial3D
static var _pupil_mat: StandardMaterial3D
static var _dark_mat: StandardMaterial3D

static func _ensure_mats() -> void:
	if _skin_mat != null:
		return
	# Mottled Calaveras bullfrog skin texture (emerald-olive with dark leopard spots!)
	var sz := 64
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var base := Color(0.24, 0.52, 0.20)
	var spot := Color(0.11, 0.28, 0.10)
	for y in range(sz):
		for x in range(sz):
			var col := base
			var n := sin(float(x) * 0.28) * cos(float(y) * 0.28)
			if n > 0.45:
				col = col.lerp(spot, (n - 0.45) * 1.4)
			elif n < -0.5:
				col = col.lightened(0.12)
			img.set_pixel(x, y, col)
	var tex := ImageTexture.create_from_image(img)

	_skin_mat = StandardMaterial3D.new()
	_skin_mat.albedo_texture = tex
	_skin_mat.roughness = 0.32 # Moist amphibious sheen!

	_belly_mat = StandardMaterial3D.new()
	_belly_mat.albedo_color = Color(0.84, 0.86, 0.58)
	_belly_mat.roughness = 0.45

	_eye_iris_mat = StandardMaterial3D.new()
	_eye_iris_mat.albedo_color = Color(0.95, 0.78, 0.18)
	_eye_iris_mat.roughness = 0.18
	_eye_iris_mat.emission_enabled = true
	_eye_iris_mat.emission = Color(0.35, 0.28, 0.04)

	_pupil_mat = StandardMaterial3D.new()
	_pupil_mat.albedo_color = Color(0.05, 0.05, 0.06)
	_pupil_mat.roughness = 0.10

	_dark_mat = StandardMaterial3D.new()
	_dark_mat.albedo_color = Color(0.14, 0.34, 0.12)
	_dark_mat.roughness = 0.35

static func _sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, scl: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _cap(parent: Node3D, r: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = h
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func create_frog_3d(scale_factor: float = 1.0) -> Node3D:
	_ensure_mats()
	var root := Node3D.new()
	root.scale = Vector3.ONE * scale_factor

	# Sloped, pear-shaped bullfrog torso (facing +Z)
	_sphere(root, 0.20, Vector3(0, 0.13, -0.02), _skin_mat, Vector3(1.12, 0.72, 1.38), Vector3(-0.22, 0, 0))
	# Pale cream-yellow underbelly & throat sac
	_sphere(root, 0.17, Vector3(0, 0.09, 0.04), _belly_mat, Vector3(1.02, 0.56, 1.24))
	_sphere(root, 0.10, Vector3(0, 0.11, 0.20), _belly_mat, Vector3(1.05, 0.70, 0.95))

	# Broad flat frog head & rounded snout
	_sphere(root, 0.145, Vector3(0, 0.19, 0.20), _skin_mat, Vector3(1.22, 0.62, 1.15))
	# Wide mouth crease along snout
	_sphere(root, 0.13, Vector3(0, 0.155, 0.23), _dark_mat, Vector3(1.24, 0.14, 1.05))
	# Tiny nostrils
	_sphere(root, 0.015, Vector3(-0.045, 0.22, 0.34), _pupil_mat)
	_sphere(root, 0.015, Vector3(0.045, 0.22, 0.34), _pupil_mat)

	# Bulging golden frog eye-mounds on top of head with dark slit pupils!
	for sx in [-1.0, 1.0]:
		_sphere(root, 0.068, Vector3(sx * 0.095, 0.275, 0.19), _skin_mat, Vector3(0.95, 1.05, 1.05))
		_sphere(root, 0.052, Vector3(sx * 0.108, 0.285, 0.22), _eye_iris_mat)
		_sphere(root, 0.028, Vector3(sx * 0.116, 0.288, 0.258), _pupil_mat, Vector3(1.1, 0.65, 0.6))

		# Muscular folded crouching hind thigh + calf + webbed hind foot!
		_sphere(root, 0.10, Vector3(sx * 0.19, 0.11, -0.10), _skin_mat, Vector3(0.75, 0.75, 1.48), Vector3(0.28, sx * 0.28, 0))
		_cap(root, 0.045, 0.24, Vector3(sx * 0.21, 0.07, -0.09), _dark_mat, Vector3(1.38, sx * 0.18, 0))
		# Webbed hind toes (3 fanned toes!)
		for toe in [-0.28, 0.0, 0.28]:
			_cap(root, 0.018, 0.14, Vector3(sx * 0.22 + toe * 0.08, 0.022, 0.06), _skin_mat, Vector3(PI * 0.5, toe + sx * 0.2, 0))

		# Front forelegs & webbed fore-paws!
		_cap(root, 0.036, 0.22, Vector3(sx * 0.14, 0.10, 0.18), _skin_mat, Vector3(0.25, 0, sx * 0.22))
		for ftoe in [-0.24, 0.0, 0.24]:
			_cap(root, 0.015, 0.10, Vector3(sx * 0.15 + ftoe * 0.06, 0.02, 0.27), _skin_mat, Vector3(PI * 0.5, ftoe, 0))

	MeshBatcher.merge_into_single(root, [], "BullfrogMesh")
	return root
