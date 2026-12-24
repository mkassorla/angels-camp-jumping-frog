extends RefCounted
class_name AnimalFactory

static var _mats: Dictionary = {}

static func _mat(key: String, col: Color, rough: float = 0.82, tex: Texture2D = null) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.WHITE if tex != null else col
	m.roughness = rough
	if tex != null:
		m.albedo_texture = tex
	_mats[key] = m
	return m

static func _make_coat_tex(key: String, c1: Color, c2: Color, spots: bool = false) -> ImageTexture:
	var sz := 64
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var n := sin(float(x) * 0.22 + float(y) * 0.14) * cos(float(y) * 0.20 - float(x) * 0.08)
			var col := c1
			if spots and n > 0.35:
				col = c2
			else:
				col = c1.lerp(c2, clampf((n + 1.0) * 0.35, 0.0, 1.0))
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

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

static func _cyl(parent: Node3D, rt: float, rb: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _cap(parent: Node3D, r: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = r
	cap.height = h
	mi.mesh = cap
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func create_fifteen_minute_nag() -> Dictionary:
	# Detailed asthmatic bay mare with arched neck, mane, ears, muzzle, eyes, hooves, leather saddle, & swishing tail!
	var root := Node3D.new()
	var bay_tex := _make_coat_tex("bay_mare", Color(0.48, 0.27, 0.14), Color(0.36, 0.19, 0.10), false)
	var coat := _mat("nag_coat", Color.WHITE, 0.78, bay_tex)
	var mane := _mat("nag_mane", Color(0.14, 0.09, 0.06), 0.90)
	var hoof := _mat("hoof", Color(0.12, 0.10, 0.09), 0.55)
	var saddle := _mat("saddle", Color(0.28, 0.16, 0.08), 0.68)
	var eye_w := _mat("eye_w", Color(0.96, 0.95, 0.92), 0.25)
	var pupil := _mat("pupil", Color(0.06, 0.05, 0.05), 0.15)
	var muzzle_m := _mat("muzzle", Color(0.32, 0.22, 0.16), 0.75)

	# Barrel torso, chest & hindquarters (facing +X)
	_sphere(root, 0.56, Vector3(0.0, 1.32, 0.0), coat, Vector3(1.85, 0.88, 0.78))
	_sphere(root, 0.44, Vector3(0.68, 1.34, 0.0), coat, Vector3(1.05, 0.92, 0.88)) # Chest
	_sphere(root, 0.46, Vector3(-0.68, 1.35, 0.0), coat, Vector3(1.10, 0.94, 0.90)) # Rump
	# Worn Western saddle & saddle blanket
	_sphere(root, 0.50, Vector3(-0.04, 1.50, 0.0), _mat("blanket", Color(0.64, 0.20, 0.16)), Vector3(1.0, 0.56, 0.94))
	_sphere(root, 0.44, Vector3(-0.04, 1.62, 0.0), saddle, Vector3(0.92, 0.42, 0.88))
	_cyl(root, 0.06, 0.08, 0.22, Vector3(0.26, 1.82, 0.0), saddle) # Saddle horn

	# Sculpted legs, knees & hooves
	for lx in [-0.72, 0.68]:
		for lz in [-0.26, 0.26]:
			_cap(root, 0.095, 0.62, Vector3(lx, 0.92, lz), coat)
			_sphere(root, 0.09, Vector3(lx, 0.62, lz), coat)
			_cap(root, 0.072, 0.52, Vector3(lx, 0.36, lz), coat)
			_cyl(root, 0.085, 0.10, 0.14, Vector3(lx, 0.07, lz), hoof)

	# Head & Neck pivot (for gentle breathing / wheezing nod!)
	var head_pivot := Node3D.new()
	head_pivot.position = Vector3(0.88, 1.48, 0.0)
	root.add_child(head_pivot)
	_cap(head_pivot, 0.20, 0.88, Vector3(0.22, 0.26, 0.0), coat, Vector3(0, 0, -0.58))
	# Shaggy dark mane tufts along neck
	for mi in range(5):
		_sphere(head_pivot, 0.11, Vector3(0.06 + float(mi) * 0.09, 0.18 + float(mi) * 0.12, 0.0), mane, Vector3(0.75, 1.25, 0.48))
	# Sculpted equine head, snout, white blaze, nostrils, ears & expressive eyes
	_sphere(head_pivot, 0.22, Vector3(0.54, 0.62, 0.0), coat, Vector3(1.25, 0.95, 0.82))
	_cap(head_pivot, 0.14, 0.44, Vector3(0.76, 0.52, 0.0), muzzle_m, Vector3(0, 0, -1.25))
	_sphere(head_pivot, 0.04, Vector3(0.95, 0.52, -0.08), pupil) # Nostrils
	_sphere(head_pivot, 0.04, Vector3(0.95, 0.52, 0.08), pupil)
	for ez in [-0.11, 0.11]:
		_cyl(head_pivot, 0.015, 0.06, 0.24, Vector3(0.46, 0.86, ez), coat, Vector3(ez * 1.4, 0, 0.2)) # Pointed ears!
		_sphere(head_pivot, 0.055, Vector3(0.62, 0.66, ez * 1.55), eye_w)
		_sphere(head_pivot, 0.036, Vector3(0.64, 0.66, ez * 1.78), pupil)

	# Swishing dark horse tail
	var tail_pivot := Node3D.new()
	tail_pivot.position = Vector3(-1.12, 1.46, 0.0)
	root.add_child(tail_pivot)
	_cap(tail_pivot, 0.08, 0.86, Vector3(-0.14, -0.38, 0.0), mane, Vector3(0, 0, 0.28))

	# Asthma wheeze puff!
	var puff := _sphere(head_pivot, 0.18, Vector3(1.08, 0.48, 0.0), _mat("nag_puff", Color(0.94, 0.92, 0.88), 0.95))
	MeshBatcher.merge_into_single(head_pivot, [puff], "NagHeadMesh")
	MeshBatcher.merge_into_single(tail_pivot, [], "NagTailMesh")
	MeshBatcher.merge_into_single(root, [head_pivot, tail_pivot], "NagBodyMesh")
	return {"root": root, "head": head_pivot, "tail": tail_pivot, "puff": puff}

static func create_yellow_one_eyed_cow() -> Dictionary:
	# Simon Wheeler's legendary "yeller one-eyed cow that didn't have no tail, only jest a short stump like a bannanner"!
	var root := Node3D.new()
	var cow_tex := _make_coat_tex("yellow_cow", Color(0.86, 0.70, 0.28), Color(0.95, 0.90, 0.72), true)
	var hide := _mat("cow_hide", Color.WHITE, 0.84, cow_tex)
	var pink_snout := _mat("cow_snout", Color(0.88, 0.66, 0.64), 0.72)
	var horn_m := _mat("horn", Color(0.88, 0.84, 0.72), 0.55)
	var hoof := _mat("hoof", Color(0.12, 0.10, 0.09), 0.55)
	var eye_w := _mat("eye_w", Color(0.96, 0.95, 0.92), 0.25)
	var pupil := _mat("pupil", Color(0.06, 0.05, 0.05), 0.15)
	var banana_m := _mat("banana_stump", Color(0.90, 0.74, 0.24), 0.78)

	# Plump dairy cow torso, udder & legs (facing +X)
	_sphere(root, 0.60, Vector3(0.0, 1.24, 0.0), hide, Vector3(1.75, 0.96, 0.88))
	_sphere(root, 0.28, Vector3(-0.35, 0.78, 0.0), pink_snout, Vector3(1.0, 0.72, 0.92)) # Udder
	for lx in [-0.66, 0.64]:
		for lz in [-0.28, 0.28]:
			_cap(root, 0.10, 0.88, Vector3(lx, 0.52, lz), hide)
			_cyl(root, 0.095, 0.11, 0.14, Vector3(lx, 0.07, lz), hoof)

	# Cow head, broad pink muzzle, curved horns, ONE bright eye + ONE closed scarred eye!
	var head := Node3D.new()
	head.position = Vector3(0.96, 1.44, 0.0)
	root.add_child(head)
	_sphere(head, 0.28, Vector3(0.24, 0.06, 0.0), hide, Vector3(1.18, 0.96, 0.92))
	_sphere(head, 0.20, Vector3(0.52, -0.05, 0.0), pink_snout, Vector3(0.88, 0.78, 1.10))
	_sphere(head, 0.04, Vector3(0.66, -0.02, -0.09), pupil)
	_sphere(head, 0.04, Vector3(0.66, -0.02, 0.09), pupil)
	for hz in [-1.0, 1.0]:
		_cyl(head, 0.02, 0.06, 0.30, Vector3(0.18, 0.30, hz * 0.22), horn_m, Vector3(hz * 0.55, 0, -0.22)) # Curved horns!
		_sphere(head, 0.09, Vector3(0.14, 0.12, hz * 0.28), hide, Vector3(0.6, 0.5, 1.5)) # Cow ears!
	# Right side (+Z): ONE good expressive eye!
	_sphere(head, 0.062, Vector3(0.34, 0.12, 0.22), eye_w)
	_sphere(head, 0.040, Vector3(0.36, 0.12, 0.26), pupil)
	# Left side (-Z): Closed/missing eye (dark slit scar — canonically one-eyed!)
	_cap(head, 0.018, 0.11, Vector3(0.35, 0.12, -0.22), _mat("scar", Color(0.36, 0.22, 0.14)), Vector3(0, 0, PI * 0.5))

	# THE FAMOUS SHORT STUMP TAIL SHAPED LIKE A BANANA!
	var stump := Node3D.new()
	stump.position = Vector3(-1.02, 1.38, 0.0)
	root.add_child(stump)
	_cap(stump, 0.065, 0.32, Vector3(-0.14, -0.06, 0.0), banana_m, Vector3(0, 0, 0.95))
	_cap(stump, 0.055, 0.22, Vector3(-0.28, -0.18, 0.0), banana_m, Vector3(0, 0, 0.45)) # Curved banana tip!

	MeshBatcher.merge_into_single(head, [], "CowHeadMesh")
	MeshBatcher.merge_into_single(stump, [], "CowStumpMesh")
	MeshBatcher.merge_into_single(root, [head, stump], "CowBodyMesh")
	return {"root": root, "head": head, "stump": stump}

static func create_rooster() -> Node3D:
	# Smiley's prized fighting chicken cock strutting by the corral!
	var root := Node3D.new()
	var body_m := _mat("rooster_body", Color(0.72, 0.28, 0.12), 0.78)
	var neck_m := _mat("rooster_neck", Color(0.92, 0.64, 0.18), 0.72)
	var tail_m := _mat("rooster_tail", Color(0.12, 0.26, 0.22), 0.48)
	var red_m := _mat("rooster_red", Color(0.86, 0.12, 0.12), 0.62)
	var beak_m := _mat("beak", Color(0.94, 0.76, 0.20), 0.60)
	var pupil := _mat("pupil", Color(0.06, 0.05, 0.05), 0.15)

	_sphere(root, 0.22, Vector3(0, 0.36, 0), body_m, Vector3(1.25, 0.95, 0.85))
	_cap(root, 0.11, 0.28, Vector3(0.18, 0.54, 0), neck_m, Vector3(0, 0, -0.35))
	_sphere(root, 0.10, Vector3(0.26, 0.68, 0), red_m)
	# Red comb & wattle + yellow beak
	for cx in [0.22, 0.26, 0.30]:
		_sphere(root, 0.04, Vector3(cx, 0.78, 0), red_m)
	_sphere(root, 0.045, Vector3(0.32, 0.60, 0), red_m)
	_cyl(root, 0.01, 0.045, 0.12, Vector3(0.37, 0.67, 0), beak_m, Vector3(0, 0, -PI * 0.5))
	_sphere(root, 0.022, Vector3(0.28, 0.70, 0.08), pupil)
	_sphere(root, 0.022, Vector3(0.28, 0.70, -0.08), pupil)
	# Iridescent arched tail plumes
	for ti in [-0.25, 0.0, 0.25]:
		_cap(root, 0.045, 0.38, Vector3(-0.26, 0.56, ti * 0.25), tail_m, Vector3(ti, 0, 0.68))
	# Yellow legs
	_cyl(root, 0.02, 0.02, 0.24, Vector3(0, 0.12, -0.07), beak_m)
	_cyl(root, 0.02, 0.02, 0.24, Vector3(0, 0.12, 0.07), beak_m)
	MeshBatcher.merge_into_single(root, [], "RoosterMesh")
	return root

static func create_tomcat() -> Node3D:
	# Smiley's sly striped alley tom-cat perched outside Angel's Tavern!
	var root := Node3D.new()
	var cat_tex := _make_coat_tex("tabby_cat", Color(0.56, 0.38, 0.22), Color(0.24, 0.16, 0.10), true)
	var fur := _mat("cat_fur", Color.WHITE, 0.85, cat_tex)
	var green_eye := _mat("cat_eye", Color(0.45, 0.86, 0.26), 0.18)
	var pupil := _mat("pupil", Color(0.06, 0.05, 0.05), 0.15)

	# Seated cat haunches, chest & paws
	_sphere(root, 0.19, Vector3(0, 0.20, -0.04), fur, Vector3(0.95, 1.15, 1.15))
	_sphere(root, 0.14, Vector3(0, 0.38, 0.08), fur, Vector3(0.92, 1.10, 0.95))
	_cap(root, 0.045, 0.28, Vector3(-0.08, 0.16, 0.14), fur)
	_cap(root, 0.045, 0.28, Vector3(0.08, 0.16, 0.14), fur)
	# Head, pointed ears, green eyes & curling tail!
	_sphere(root, 0.135, Vector3(0, 0.54, 0.12), fur)
	for sx in [-1.0, 1.0]:
		_cyl(root, 0.01, 0.055, 0.12, Vector3(sx * 0.085, 0.67, 0.12), fur, Vector3(0, 0, -sx * 0.25))
		_sphere(root, 0.032, Vector3(sx * 0.055, 0.56, 0.23), green_eye)
		_sphere(root, 0.016, Vector3(sx * 0.055, 0.56, 0.255), pupil)
	_cap(root, 0.032, 0.42, Vector3(0.14, 0.24, -0.18), fur, Vector3(-0.55, 0, -0.6))
	MeshBatcher.merge_into_single(root, [], "TomcatMesh")
	return root

static func create_fence_bird(col: Color) -> Node3D:
	var root := Node3D.new()
	var bm := _mat("bird_" + str(col.to_html()), col, 0.78)
	var beak := _mat("beak", Color(0.94, 0.76, 0.20), 0.60)
	_sphere(root, 0.11, Vector3(0, 0.12, 0), bm, Vector3(1.25, 0.90, 0.85))
	_sphere(root, 0.075, Vector3(0.12, 0.20, 0), bm)
	_cyl(root, 0.008, 0.028, 0.08, Vector3(0.20, 0.20, 0), beak, Vector3(0, 0, -PI * 0.5))
	_cap(root, 0.03, 0.16, Vector3(-0.15, 0.16, 0), bm, Vector3(0, 0, 0.85))
	MeshBatcher.merge_into_single(root, [], "FenceBirdMesh")
	return root
