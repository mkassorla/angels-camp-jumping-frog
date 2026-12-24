extends Node3D
class_name NPC3D

signal smiley_returned_with_frog()

var npc_id: String = ""
var display_name: String = ""
var subtitle: String = ""
var home_pos: Vector3 = Vector3.ZERO
var interact_radius: float = 3.8

var _body_root: Node3D
var _head_pivot: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _name_label: Label3D
var _held_frog: Node3D
var _smoke_nodes: Array = []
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
	_build_sculpted_character()

func _mat(col: Color, rough: float = 0.82, metal: float = 0.0, tex: Texture2D = null, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha) if tex == null else Color(1, 1, 1, alpha)
	m.roughness = rough
	m.metallic = metal
	if tex != null:
		m.albedo_texture = tex
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _add_capsule(parent: Node3D, r: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = r
	cap.height = h
	cap.radial_segments = 14
	cap.rings = 6
	mi.mesh = cap
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

func _add_cyl(parent: Node3D, rt: float, rb: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	cm.radial_segments = 16
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 16
	sm.rings = 10
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

func _build_sculpted_character() -> void:
	_body_root = Node3D.new()
	add_child(_body_root)

	# Character-specific palette & fabric textures
	var skin_col := Color(0.92, 0.77, 0.63)
	var eye_col := Color(0.24, 0.36, 0.48)
	var hair_col := Color(0.32, 0.22, 0.14)
	var coat_mat: StandardMaterial3D
	var sleeve_mat: StandardMaterial3D
	# Authentic Gold-Rush old faded blue denim jeans for mining-camp locals!
	var denim_tex := TextureFactory.get_denim("denim_" + npc_id, 0.25 if npc_id in ["pete", "jed", "wheeler"] else 0.10)
	var pants_mat := _mat(Color.WHITE, 0.92, 0.0, denim_tex)
	var boot_mat := _mat(Color(0.24, 0.15, 0.08), 0.78)
	var shirt_mat := _mat(Color(0.92, 0.88, 0.78), 0.90)
	var brass_mat := _mat(Color(0.86, 0.70, 0.26), 0.30, 0.80)
	var skin_mat := _mat(skin_col, 0.78)
	var belt_mat := _mat(Color(0.24, 0.14, 0.07), 0.72)

	var has_stache := false
	var has_beard := false
	var has_glasses := false
	var is_formal_coat := false
	var has_suspenders := false
	var has_neckerchief := false
	var torso_scale := Vector3(1.0, 1.0, 0.82)

	match npc_id:
		"twain":
			# The ONE guy in a spotless white suit — stands out naturally in a camp of flannel & denim!
			var linen := TextureFactory.get_fabric("twain_linen", Color(0.96, 0.95, 0.90), Color(0.88, 0.86, 0.80))
			coat_mat = _mat(Color.WHITE, 0.82, 0.0, linen)
			sleeve_mat = coat_mat
			pants_mat = coat_mat
			hair_col = Color(0.95, 0.95, 0.97)
			has_stache = true
			is_formal_coat = true
		"wheeler":
			# Faded blue-gray & cream flannel work shirt + suspenders + old denim jeans!
			var flannel_w := TextureFactory.get_fabric("wheeler_flannel", Color(0.46, 0.52, 0.56), Color(0.22, 0.26, 0.30), true)
			coat_mat = _mat(Color.WHITE, 0.92, 0.0, flannel_w)
			sleeve_mat = coat_mat
			hair_col = Color(0.82, 0.82, 0.84)
			has_suspenders = true
			torso_scale = Vector3(1.26, 1.0, 1.14)
		"smiley":
			# Rugged gold/burgundy flannel shirt + worn camp gambler vest + dusty denim jeans!
			var flannel_s := TextureFactory.get_fabric("smiley_flannel", Color(0.56, 0.18, 0.18), Color(0.26, 0.10, 0.09), true)
			coat_mat = _mat(Color.WHITE, 0.88, 0.0, flannel_s)
			sleeve_mat = _mat(Color.WHITE, 0.90, 0.0, TextureFactory.get_fabric("smiley_slv", Color(0.84, 0.78, 0.66), Color(0.56, 0.18, 0.18), true))
			hair_col = Color(0.28, 0.18, 0.11)
			has_stache = true
		"hiram":
			# Forest-green plaid flannel shirt + suspenders + worn denim jeans!
			var flannel_h := TextureFactory.get_fabric("hiram_flannel", Color(0.22, 0.42, 0.28), Color(0.10, 0.20, 0.13), true)
			coat_mat = _mat(Color.WHITE, 0.90, 0.0, flannel_h)
			sleeve_mat = coat_mat
			hair_col = Color(0.45, 0.36, 0.26)
			has_glasses = true
			has_suspenders = true
		"parson":
			# Dusty frontier circuit-preacher black frock coat over dark worn denim!
			var black_wool := TextureFactory.get_fabric("parson_coat", Color(0.16, 0.16, 0.18), Color(0.10, 0.10, 0.12))
			coat_mat = _mat(Color.WHITE, 0.88, 0.0, black_wool)
			sleeve_mat = coat_mat
			hair_col = Color(0.64, 0.62, 0.60)
			has_beard = true
			is_formal_coat = true
		"gus":
			# Warm tan/brown plaid flannel shirt + canvas bar apron + old denim jeans!
			var flannel_g := TextureFactory.get_fabric("gus_flannel", Color(0.58, 0.42, 0.28), Color(0.32, 0.20, 0.12), true)
			coat_mat = _mat(Color.WHITE, 0.90, 0.0, flannel_g)
			sleeve_mat = coat_mat
			hair_col = Color(0.34, 0.24, 0.16)
			has_stache = true
		"pete":
			# Classic deep red-and-black lumberjack plaid flannel + suspenders + old faded denim jeans!
			var plaid := TextureFactory.get_fabric("pete_plaid", Color(0.68, 0.18, 0.14), Color(0.14, 0.10, 0.09), true)
			coat_mat = _mat(Color.WHITE, 0.92, 0.0, plaid)
			sleeve_mat = coat_mat
			hair_col = Color(0.68, 0.66, 0.63)
			has_stache = true
			has_beard = true
			has_suspenders = true
		_:
			# Miner Jed: ochre/rust plaid flannel + red bandanna + old faded denim jeans!
			var flannel_j := TextureFactory.get_fabric("jed_flannel", Color(0.68, 0.44, 0.20), Color(0.34, 0.18, 0.09), true)
			coat_mat = _mat(Color.WHITE, 0.92, 0.0, flannel_j)
			sleeve_mat = coat_mat
			hair_col = Color(0.34, 0.22, 0.13)
			has_suspenders = true
			has_neckerchief = true

	var hair_mat := _mat(hair_col, 0.85)

	# ---- SCULPTED LEGS & LEATHER BOOTS ----
	_left_leg = Node3D.new()
	_left_leg.position = Vector3(-0.14, 0.78, 0)
	_body_root.add_child(_left_leg)
	_add_capsule(_left_leg, 0.105, 0.66, Vector3(0, -0.32, 0), pants_mat)
	_add_cyl(_left_leg, 0.11, 0.105, 0.24, Vector3(0, -0.64, 0.01), boot_mat)
	_add_sphere(_left_leg, 0.105, Vector3(0, -0.72, 0.09), boot_mat, Vector3(0.95, 0.65, 1.35))

	_right_leg = Node3D.new()
	_right_leg.position = Vector3(0.14, 0.78, 0)
	_body_root.add_child(_right_leg)
	_add_capsule(_right_leg, 0.105, 0.66, Vector3(0, -0.32, 0), pants_mat)
	_add_cyl(_right_leg, 0.11, 0.105, 0.24, Vector3(0, -0.64, 0.01), boot_mat)
	_add_sphere(_right_leg, 0.105, Vector3(0, -0.72, 0.09), boot_mat, Vector3(0.95, 0.65, 1.35))

	# ---- SCULPTED TAPERED TORSO, COAT SKIRT, BELT & LAPELS ----
	var torso := Node3D.new()
	torso.position = Vector3(0, 1.12, 0)
	torso.scale = torso_scale
	_body_root.add_child(torso)

	# Chest & waist taper
	_add_cyl(torso, 0.29, 0.24, 0.64, Vector3(0, 0.04, 0), coat_mat)
	# Rounded shoulders
	_add_sphere(torso, 0.28, Vector3(0, 0.26, 0), coat_mat, Vector3(1.18, 0.52, 0.95))
	# Only formal coats (Twain & Parson) get coat tails; flannel shirts tuck cleanly into denim jeans!
	if is_formal_coat:
		_add_cyl(torso, 0.25, 0.29, 0.34, Vector3(0, -0.34, 0), coat_mat)
		_add_cyl(torso, 0.13, 0.07, 0.34, Vector3(0, 0.22, 0.15), shirt_mat)
		_add_box(torso, Vector3(0.08, 0.30, 0.04), Vector3(-0.11, 0.20, 0.24), coat_mat, Vector3(0, 0, -0.24))
		_add_box(torso, Vector3(0.08, 0.30, 0.04), Vector3(0.11, 0.20, 0.24), coat_mat, Vector3(0, 0, 0.24))
	else:
		# Denim jeans waistband + flannel shirt front placket & wooden buttons!
		_add_cyl(torso, 0.25, 0.26, 0.14, Vector3(0, -0.30, 0), pants_mat)
		_add_box(torso, Vector3(0.05, 0.52, 0.03), Vector3(0, 0.06, 0.25), coat_mat)
		for by in [0.22, 0.08, -0.06]:
			_add_sphere(torso, 0.018, Vector3(0, by, 0.27), _mat(Color(0.86, 0.80, 0.66)))

	# Worn leather belt & brass buckle
	_add_cyl(torso, 0.258, 0.258, 0.07, Vector3(0, -0.23, 0), belt_mat)
	_add_box(torso, Vector3(0.10, 0.08, 0.05), Vector3(0, -0.23, 0.255), brass_mat)

	# Rugged suspenders & miner neckerchief
	if has_suspenders:
		_add_box(torso, Vector3(0.045, 0.58, 0.04), Vector3(-0.13, 0.07, 0.245), belt_mat)
		_add_box(torso, Vector3(0.045, 0.58, 0.04), Vector3(0.13, 0.07, 0.245), belt_mat)
	if has_neckerchief:
		_add_cyl(torso, 0.15, 0.18, 0.11, Vector3(0, 0.36, 0.03), _mat(Color(0.72, 0.18, 0.14)))

	# Character-specific clothing details
	if npc_id == "twain":
		_add_box(torso, Vector3(0.045, 0.22, 0.04), Vector3(0, 0.22, 0.25), _mat(Color(0.12, 0.11, 0.11)))
		_add_box(torso, Vector3(0.14, 0.035, 0.04), Vector3(0, 0.31, 0.25), _mat(Color(0.12, 0.11, 0.11)))
	elif npc_id == "gus":
		# Rugged canvas barkeeper apron over flannel & denim
		_add_cyl(torso, 0.26, 0.28, 0.62, Vector3(0, -0.32, 0.06), shirt_mat)
	elif npc_id == "parson":
		_add_cyl(torso, 0.125, 0.13, 0.08, Vector3(0, 0.39, 0.01), _mat(Color(0.97, 0.97, 0.98)))
	elif npc_id == "smiley":
		_add_box(torso, Vector3(0.18, 0.02, 0.02), Vector3(0.08, -0.05, 0.265), brass_mat, Vector3(0, 0, -0.25))

	# ---- SCULPTED ARMS & HANDS ----
	var arm_x := 0.34 * torso_scale.x
	_left_arm = Node3D.new()
	_left_arm.position = Vector3(-arm_x, 1.40, 0)
	_body_root.add_child(_left_arm)
	_add_capsule(_left_arm, 0.085, 0.54, Vector3(0, -0.24, 0), sleeve_mat)
	_add_sphere(_left_arm, 0.075, Vector3(0, -0.54, 0.02), skin_mat)

	_right_arm = Node3D.new()
	_right_arm.position = Vector3(arm_x, 1.40, 0)
	_body_root.add_child(_right_arm)
	_add_capsule(_right_arm, 0.085, 0.54, Vector3(0, -0.24, 0), sleeve_mat)
	_add_sphere(_right_arm, 0.075, Vector3(0, -0.54, 0.02), skin_mat)

	# ---- SCULPTED NECK, HEAD, EXPRESSIVE FACE, HAIR & HATS ----
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0, 1.54, 0)
	_body_root.add_child(_head_pivot)

	# Neck & sculpted oval cranium + ears + nose
	_add_cyl(_head_pivot, 0.085, 0.095, 0.16, Vector3(0, 0.04, 0), skin_mat)
	_add_sphere(_head_pivot, 0.20, Vector3(0, 0.24, 0), skin_mat, Vector3(0.92, 1.08, 0.96))
	_add_sphere(_head_pivot, 0.045, Vector3(-0.185, 0.23, -0.01), skin_mat, Vector3(0.55, 1.15, 0.85))
	_add_sphere(_head_pivot, 0.045, Vector3(0.185, 0.23, -0.01), skin_mat, Vector3(0.55, 1.15, 0.85))
	_add_sphere(_head_pivot, 0.036, Vector3(0, 0.22, 0.195), skin_mat, Vector3(0.85, 1.15, 1.10)) # Nose!

	# Expressive Painted Face Decal curved across front of head!
	var face_tex := TextureFactory.get_face_texture(npc_id, skin_col, eye_col, hair_col, hair_col, has_stache, has_beard, has_glasses)
	var face_plate := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.28, 0.30)
	face_plate.mesh = quad
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = face_tex
	fmat.roughness = 0.78
	face_plate.material_override = fmat
	face_plate.position = Vector3(0, 0.23, 0.186)
	_head_pivot.add_child(face_plate)

	# Distinct Sculpted Hair, Mustaches, Beards & Period Hats
	match npc_id:
		"twain":
			# Billowing wild white hair + bushy walrus mustache + curved CORNCOB PIPE!
			_add_sphere(_head_pivot, 0.19, Vector3(0, 0.38, -0.05), hair_mat, Vector3(1.25, 0.82, 1.10))
			_add_sphere(_head_pivot, 0.13, Vector3(-0.17, 0.33, -0.04), hair_mat, Vector3(0.9, 1.15, 1.0))
			_add_sphere(_head_pivot, 0.13, Vector3(0.17, 0.33, -0.04), hair_mat, Vector3(0.9, 1.15, 1.0))
			_add_sphere(_head_pivot, 0.14, Vector3(0, 0.28, -0.15), hair_mat, Vector3(1.25, 1.1, 0.8))
			# 3D Walrus mustache
			_add_capsule(_head_pivot, 0.042, 0.19, Vector3(0, 0.165, 0.20), hair_mat, Vector3(0, 0, PI * 0.5))
			# Corncob pipe with glowing ember & curling smoke puffs!
			_add_cyl(_head_pivot, 0.015, 0.018, 0.24, Vector3(0.09, 0.14, 0.28), _mat(Color(0.45, 0.28, 0.14)), Vector3(PI * 0.45, 0.22, 0))
			_add_cyl(_head_pivot, 0.055, 0.045, 0.12, Vector3(0.12, 0.19, 0.39), _mat(Color(0.88, 0.74, 0.34)))
			_add_cyl(_head_pivot, 0.045, 0.045, 0.02, Vector3(0.12, 0.255, 0.39), _mat(Color(1.0, 0.46, 0.14)))
			var smoke_m := _mat(Color(0.94, 0.94, 0.96), 0.95, 0.0, null, 0.38)
			for i in range(5):
				var sm := _add_sphere(_head_pivot, 0.055, Vector3(0.12, 0.32 + float(i) * 0.16, 0.39), smoke_m)
				_smoke_nodes.append({"node": sm, "phase": float(i) * 0.42})

		"wheeler":
			# Bald shining crown + soft silver fringe around sides/back
			_add_sphere(_head_pivot, 0.09, Vector3(-0.17, 0.25, -0.05), hair_mat)
			_add_sphere(_head_pivot, 0.09, Vector3(0.17, 0.25, -0.05), hair_mat)
			_add_sphere(_head_pivot, 0.13, Vector3(0, 0.23, -0.14), hair_mat, Vector3(1.25, 0.85, 0.75))

		"smiley":
			# Jaunty gambler's derby hat with burgundy hatband + sculpted mustache!
			var hat_m := _mat(Color(0.17, 0.13, 0.11), 0.78)
			_add_cyl(_head_pivot, 0.32, 0.34, 0.04, Vector3(0, 0.41, 0), hat_m, Vector3(0.05, 0, -0.06))
			_add_sphere(_head_pivot, 0.20, Vector3(0, 0.46, 0), hat_m, Vector3(1.0, 0.92, 1.05))
			_add_cyl(_head_pivot, 0.205, 0.205, 0.05, Vector3(0, 0.44, 0), coat_mat)
			_add_capsule(_head_pivot, 0.032, 0.15, Vector3(0, 0.17, 0.195), hair_mat, Vector3(0, 0, PI * 0.5))
			# Sculpted 3D bullfrog held in Smiley's hands when returning!
			_held_frog = FrogFactory.create_frog_3d(0.82)
			_held_frog.position = Vector3(0, 1.06, 0.42)
			_body_root.add_child(_held_frog)
			_held_frog.visible = false

		"parson":
			# Tall flat-topped black preacher hat + trimmed gray beard
			var phat := _mat(Color(0.12, 0.12, 0.14), 0.85)
			_add_cyl(_head_pivot, 0.36, 0.38, 0.04, Vector3(0, 0.41, 0), phat)
			_add_cyl(_head_pivot, 0.19, 0.21, 0.24, Vector3(0, 0.53, 0), phat)
			_add_sphere(_head_pivot, 0.13, Vector3(0, 0.10, 0.12), hair_mat, Vector3(1.05, 0.95, 0.8))

		"pete":
			# Floppy worn slouch prospector hat + full grizzled beard
			var shat := _mat(Color(0.42, 0.30, 0.17), 0.92)
			_add_cyl(_head_pivot, 0.38, 0.40, 0.045, Vector3(0, 0.41, 0), shat, Vector3(-0.06, 0, 0.07))
			_add_cyl(_head_pivot, 0.17, 0.22, 0.20, Vector3(0, 0.51, 0), shat)
			_add_sphere(_head_pivot, 0.16, Vector3(0, 0.09, 0.13), hair_mat, Vector3(1.1, 1.15, 0.85))

		"jed":
			# Dusty cowboy/miner hat
			var mhat := _mat(Color(0.32, 0.22, 0.13), 0.90)
			_add_cyl(_head_pivot, 0.36, 0.38, 0.04, Vector3(0, 0.41, 0), mhat, Vector3(0.04, 0, 0.04))
			_add_cyl(_head_pivot, 0.17, 0.21, 0.20, Vector3(0, 0.51, 0), mhat)
			_add_cyl(_head_pivot, 0.215, 0.215, 0.04, Vector3(0, 0.44, 0), brass_mat)

		_:
			# Neat parted hair for Hiram & Old Gus
			_add_sphere(_head_pivot, 0.20, Vector3(0, 0.33, -0.04), hair_mat, Vector3(1.04, 0.78, 1.04))
			if npc_id == "gus":
				_add_capsule(_head_pivot, 0.034, 0.16, Vector3(0, 0.17, 0.195), hair_mat, Vector3(0, 0, PI * 0.5))

	# Batch each animated body segment into 1 clean ArrayMesh (keeps full visual detail while cutting ~32 meshes/NPC to 6!)
	var smoke_excludes: Array = []
	for sn in _smoke_nodes:
		smoke_excludes.append(sn["node"])
	MeshBatcher.merge_into_single(_left_leg, [], "LeftLegMesh")
	MeshBatcher.merge_into_single(_right_leg, [], "RightLegMesh")
	MeshBatcher.merge_into_single(torso, [], "TorsoMesh")
	MeshBatcher.merge_into_single(_left_arm, [], "LeftArmMesh")
	MeshBatcher.merge_into_single(_right_arm, [], "RightArmMesh")
	MeshBatcher.merge_into_single(_head_pivot, smoke_excludes, "HeadMesh")

	# Floating billboard nameplate (Mark Twain stays understated as "Stranger in White" until discovered!)
	_name_label = Label3D.new()
	_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_label.position = Vector3(0, 2.38, 0)
	_name_label.pixel_size = 0.008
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
		_name_label.modulate = Color(0.86, 0.84, 0.78, 0.70)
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
	# If player left only the fast Champion Jumper in the pond, Smiley takes even longer chasing it in the mud!
	_catch_wait = 24.0 if GameState.pond_cleared_for_champion else 16.0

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
	if npc_id == "twain":
		visible = (GameState.dog_homage_quest_state == "complete")
		if not visible:
			return
	_refresh_nameplate()

	var is_walking := (_fetch_state == "going_out" or _fetch_state == "returning")
	if is_walking:
		var swing := sin(_time * 9.5) * 0.45
		_left_leg.rotation.x = swing
		_right_leg.rotation.x = -swing
		_left_arm.rotation.x = -swing * 0.7
		_right_arm.rotation.x = swing * 0.7
		_body_root.position.y = absf(sin(_time * 9.5)) * 0.08
	else:
		_left_leg.rotation.x = lerpf(_left_leg.rotation.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		_right_leg.rotation.x = lerpf(_right_leg.rotation.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		_left_arm.rotation.x = sin(_time * 1.4 + home_pos.x) * 0.05
		_right_arm.rotation.x = -sin(_time * 1.4 + home_pos.x) * 0.05
		_body_root.position.y = sin(_time * 2.0 + home_pos.x) * 0.02
		# Gentle lifelike head movement
		_head_pivot.rotation.y = sin(_time * 0.75 + home_pos.z) * 0.14

	if npc_id == "twain":
		# Seated comfortably in his cabin porch rocking chair, rocking gently while puffing his corncob pipe!
		_body_root.position = Vector3(0.0, -0.26, 0.03)
		_body_root.rotation.x = sin(_time * 1.65) * 0.065
		_left_leg.rotation.x = -1.28
		_right_leg.rotation.x = -1.28
		_left_arm.rotation.x = -0.58 + sin(_time * 1.65) * 0.04
		_right_arm.rotation.x = -0.45 + sin(_time * 1.1) * 0.06
		for sn in _smoke_nodes:
			var t := fmod(_time * 0.42 + float(sn["phase"]), 1.0)
			var n: MeshInstance3D = sn["node"]
			n.position = Vector3(0.12 + sin(_time * 1.5 + float(sn["phase"])) * 0.08, 0.28 + t * 0.92, 0.39 + t * 0.18)
			n.scale = Vector3.ONE * (0.65 + t * 1.65)

	if _held_frog:
		var carrying := (_fetch_state == "returning" or GameState.contest_state == GameState.CONTEST_READY)
		_held_frog.visible = carrying
		if carrying:
			_left_arm.rotation.x = -0.75
			_right_arm.rotation.x = -0.75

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
