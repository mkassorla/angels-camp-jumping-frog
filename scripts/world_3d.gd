extends Node3D
class_name CampWorld3D

const TAVERN_BOUNDS := Rect2(-26.0, -22.0, 18.0, 18.0)
const STORE_BOUNDS := Rect2(4.0, -21.0, 16.0, 17.0)
const POND_CENTER := Vector3(47.0, 0.0, -16.0)
const CABIN_CENTER := Vector3(-16.0, 0.0, -40.0)
const TWAIN_PORCH_POS := Vector3(-15.5, 0.24, -36.8)

var lattice_box_pos: Vector3 = Vector3(-3.2, 0.0, -1.8)
var bar_teaspoon_pos: Vector3 = Vector3(-13.4, 1.05, -18.5)

var _mats: Dictionary = {}
var _tavern_roof: Node3D
var _store_roof: Node3D
var _bar_teaspoon_mesh: Node3D
var _danl_root: Node3D
var _nag_root: Node3D
var _nag_head: Node3D
var _nag_tail: Node3D
var _nag_puff: MeshInstance3D
var _cow_root: Node3D
var _cow_head: Node3D
var _cow_stump: Node3D
var _rooster_root: Node3D
var _tomcat_root: Node3D
var _fence_birds: Array = []
var _straddle_bug: Node3D
var _wagon_bug: Node3D
var _flume_splash: MeshInstance3D
var _rocking_chair: Node3D
var _dog_homage_note: Node3D
var _woods_thicket: Node3D
var _woods_blocker: StaticBody3D
var _pond_frogs: Array = []
var _aspen_crowns: Array = []
var _chimney_smoke: Array = []
var _dust_motes: Array = []
var _stove_light: OmniLight3D
var _fireflies: Array = []
var _water_mat: StandardMaterial3D
var _pond_mat: StandardMaterial3D
var _time: float = 0.0

func _ready() -> void:
	_build_materials()
	_build_environment()
	_build_ground_and_roads()
	_build_distant_hills()
	_build_creek_and_bridge()
	_build_big_flume()
	_build_tavern()
	_build_general_store()
	_build_corral_and_camp()
	_build_frog_pond_grove()
	_build_woods_cabin()
	_build_main_street_props()
	_build_covered_wagon()
	_build_perimeter_trees()
	_build_ambient_dust()
	_build_world_bounds()
	_batch_static_geometry()

func _tex_mat(key: String, tex: Texture2D, uv_scale: Vector3 = Vector3.ONE, rough: float = 0.88, metal: float = 0.0, emit: Color = Color.BLACK, emit_energy: float = 0.0, alpha: float = 1.0, _triplanar: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = Color(1, 1, 1, alpha)
	m.uv1_scale = uv_scale
	m.roughness = rough
	m.metallic = metal
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[key] = m
	return m

func _mat(key: String, col: Color, rough: float = 0.85, metal: float = 0.0, emit: Color = Color.BLACK, emit_energy: float = 0.0, alpha: float = 1.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[key] = m
	return m

func _build_materials() -> void:
	# Rich procedural Gold-Rush textures (standard UV tiling — 100% WebGL2 safe!)
	_tex_mat("earth", TextureFactory.get_terrain("earth_t", Color(0.56, 0.42, 0.27), Color(0.45, 0.33, 0.20), Color(0.72, 0.64, 0.50), 11), Vector3(28.0, 22.0, 1.0), 0.95)
	_tex_mat("road", TextureFactory.get_road_dirt(), Vector3(14.0, 1.0, 1.0), 0.95)
	_tex_mat("grass", TextureFactory.get_terrain("grass_t", Color(0.32, 0.44, 0.23), Color(0.46, 0.48, 0.24), Color(0.66, 0.62, 0.32), 29), Vector3(6.0, 6.0, 1.0), 0.92)
	_tex_mat("grove_grass", TextureFactory.get_terrain("grove_t", Color(0.20, 0.36, 0.19), Color(0.30, 0.45, 0.23), Color(0.54, 0.42, 0.24), 47), Vector3(6.0, 6.0, 1.0), 0.92)

	_tex_mat("wood", TextureFactory.get_wood_planks("wood_p", Color(0.47, 0.32, 0.19), true, 6), Vector3(3.0, 2.0, 1.0), 0.86)
	_tex_mat("wood_dark", TextureFactory.get_wood_planks("wood_dp", Color(0.28, 0.18, 0.10), true, 6), Vector3(3.0, 2.0, 1.0), 0.85)
	_tex_mat("wood_light", TextureFactory.get_wood_planks("wood_lp", Color(0.60, 0.44, 0.27), true, 6), Vector3(2.5, 2.0, 1.0), 0.84)
	_tex_mat("tavern_wall", TextureFactory.get_wood_planks("tav_w", Color(0.43, 0.28, 0.17), true, 7), Vector3(4.0, 2.0, 1.0), 0.88)
	_tex_mat("store_wall", TextureFactory.get_wood_planks("str_w", Color(0.52, 0.38, 0.24), true, 7), Vector3(4.0, 2.0, 1.0), 0.88)
	_tex_mat("roof", TextureFactory.get_shingles("roof_s", Color(0.27, 0.17, 0.11)), Vector3(5.0, 3.0, 1.0), 0.92)
	_tex_mat("stone", TextureFactory.get_stone_cobble("stone_c", Color(0.46, 0.43, 0.39)), Vector3(3.0, 2.0, 1.0), 0.92)
	_tex_mat("brick", TextureFactory.get_stone_cobble("brick_c", Color(0.52, 0.24, 0.16)), Vector3(2.0, 2.0, 1.0), 0.90)
	_tex_mat("canvas", TextureFactory.get_fabric("canvas_f", Color(0.90, 0.85, 0.75), Color(0.80, 0.74, 0.63)), Vector3(3.0, 3.0, 1.0), 0.92)
	_tex_mat("aspen_trunk", TextureFactory.get_birch_bark(), Vector3(2.0, 2.0, 1.0), 0.86)
	_tex_mat("pine_trunk", TextureFactory.get_wood_planks("pine_b", Color(0.32, 0.20, 0.12), false, 8), Vector3(2.0, 2.0, 1.0), 0.94)

	# Glowing paned amber window material!
	var win_tex := TextureFactory.get_window_glow()
	var win_mat := StandardMaterial3D.new()
	win_mat.albedo_texture = win_tex
	win_mat.emission_enabled = true
	win_mat.emission_texture = win_tex
	win_mat.emission_energy_multiplier = 0.85
	win_mat.roughness = 0.25
	_mats["window"] = win_mat

	# Animated water materials!
	_water_mat = _tex_mat("water", TextureFactory.get_water("w_creek", Color(0.11, 0.36, 0.46), Color(0.20, 0.50, 0.58)), Vector3(1.5, 14.0, 1.0), 0.14, 0.18, Color(0.05, 0.16, 0.20), 0.22, 0.88, false)
	_pond_mat = _tex_mat("pond_water", TextureFactory.get_water("w_pond", Color(0.10, 0.35, 0.38), Color(0.18, 0.48, 0.48)), Vector3(3.0, 3.0, 1.0), 0.12, 0.22, Color(0.04, 0.15, 0.16), 0.22, 0.90, false)

	_mat("iron", Color(0.16, 0.16, 0.18), 0.48, 0.55)
	_mat("ember", Color(1.0, 0.44, 0.08), 0.35, 0.0, Color(1.0, 0.44, 0.08), 2.8)
	_mat("lantern", Color(1.0, 0.90, 0.54), 0.18, 0.0, Color(1.0, 0.78, 0.32), 2.6)
	_mat("pine_leaf", Color(0.10, 0.27, 0.15), 0.88)
	_mat("pine_leaf_hi", Color(0.15, 0.34, 0.19), 0.86)
	_mat("aspen_gold", Color(0.84, 0.74, 0.22), 0.82)
	_mat("aspen_amber", Color(0.90, 0.62, 0.18), 0.82)
	_mat("aspen_sage", Color(0.46, 0.58, 0.23), 0.84)
	_mat("frog", Color(0.24, 0.58, 0.22), 0.55)
	_mat("lily", Color(0.19, 0.50, 0.23), 0.72)
	_mat("blossom", Color(0.98, 0.82, 0.88), 0.68)
	_mat("felt", Color(0.16, 0.38, 0.21), 0.90)
	_mat("brass", Color(0.86, 0.70, 0.26), 0.28, 0.82)
	_mat("silver", Color(0.88, 0.90, 0.94), 0.20, 0.88)
	_mat("horse", Color(0.45, 0.26, 0.14), 0.82)
	_mat("hill", Color(0.36, 0.34, 0.23), 0.96)
	_mat("paper", Color(0.94, 0.89, 0.77), 0.88)
	_mat("glass_green", Color(0.18, 0.52, 0.22), 0.15, 0.10, Color.BLACK, 0.0, 0.85)
	_mat("glass_amber", Color(0.68, 0.34, 0.10), 0.15, 0.10, Color.BLACK, 0.0, 0.85)
	_mat("cloth_red", Color(0.68, 0.18, 0.16), 0.88)
	_mat("cloth_blue", Color(0.20, 0.32, 0.52), 0.88)

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.26, 0.47, 0.74)
	sky_mat.sky_horizon_color = Color(0.93, 0.74, 0.48)
	sky_mat.ground_bottom_color = Color(0.34, 0.26, 0.17)
	sky_mat.ground_horizon_color = Color(0.78, 0.62, 0.42)
	sky_mat.sun_angle_max = 32.0
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.68
	env.fog_enabled = true
	env.fog_light_color = Color(0.88, 0.74, 0.54)
	env.fog_density = 0.0055
	we.environment = env
	add_child(we)

	# Warm late-afternoon Sierra Gold-Rush Sun
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.91, 0.74)
	sun.light_energy = 1.32
	sun.rotation_degrees = Vector3(-35.0, 34.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 115.0
	add_child(sun)

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, with_collision: bool = false, rot_y: float = 0.0, rot_x: float = 0.0, rot_z: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(rot_x, rot_y, rot_z)
	parent.add_child(mi)
	if with_collision:
		var sb := StaticBody3D.new()
		sb.position = pos
		sb.rotation = Vector3(rot_x, rot_y, rot_z)
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		sb.add_child(cs)
		parent.add_child(sb)
	return mi

func _add_blocker_box(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	sb.add_child(cs)
	parent.add_child(sb)

func _add_blocker_cyl(parent: Node3D, radius: float, h: float, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = h
	cs.shape = shape
	sb.add_child(cs)
	parent.add_child(sb)

func _add_cyl(parent: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, mat: Material, with_collision: bool = false, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	if with_collision:
		var sb := StaticBody3D.new()
		sb.position = pos
		sb.rotation = rot
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = maxf(r_top, r_bot)
		shape.height = h
		cs.shape = shape
		sb.add_child(cs)
		parent.add_child(sb)
	return mi

func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 12
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

func _add_sign(parent: Node3D, text: String, pos: Vector3, rot_y: float = 0.0, pixel_size: float = 0.012, col: Color = Color(0.98, 0.90, 0.68)) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.position = pos
	lbl.rotation.y = rot_y
	lbl.pixel_size = pixel_size
	lbl.font_size = 38
	lbl.modulate = col
	lbl.outline_modulate = Color(0.09, 0.05, 0.02)
	lbl.outline_size = 8
	parent.add_child(lbl)
	return lbl

func _add_window(parent: Node3D, pos: Vector3, rot_y: float = 0.0, sz: Vector2 = Vector2(2.2, 1.8)) -> void:
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = sz
	mi.mesh = qm
	mi.material_override = _mats["window"]
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	# Wooden sill beneath window
	_add_box(parent, Vector3(sz.x + 0.25, 0.14, 0.24), pos + Vector3(0, -sz.y * 0.5 - 0.07, 0.06).rotated(Vector3.UP, rot_y), _mats["wood_dark"], false, rot_y)

func _add_lantern(parent: Node3D, pos: Vector3, add_light: bool = false, light_range: float = 11.0) -> void:
	_add_cyl(parent, 0.12, 0.10, 0.30, pos, _mats["lantern"])
	_add_cyl(parent, 0.05, 0.18, 0.10, pos + Vector3(0, 0.19, 0), _mats["iron"])
	_add_cyl(parent, 0.15, 0.15, 0.06, pos + Vector3(0, -0.17, 0), _mats["iron"])
	if add_light:
		var ol := OmniLight3D.new()
		ol.position = pos
		ol.light_color = Color(1.0, 0.74, 0.36)
		ol.light_energy = 1.75
		ol.omni_range = light_range
		parent.add_child(ol)

func _build_ground_and_roads() -> void:
	_add_box(self, Vector3(170.0, 0.4, 155.0), Vector3(10.0, -0.2, -10.0), _mats["earth"], true)

	# Textured dusty Main Street with subtle wheel ruts
	_add_box(self, Vector3(88.0, 0.04, 7.6), Vector3(-2.0, 0.02, 2.2), _mats["road"])
	_add_box(self, Vector3(5.0, 0.04, 15.0), Vector3(-2.0, 0.02, 13.0), _mats["road"], false, PI * 0.5)
	_add_box(self, Vector3(17.0, 0.04, 3.6), Vector3(38.5, 0.02, -5.5), _mats["road"], false, 1.15)
	_add_box(self, Vector3(14.0, 0.04, 3.6), Vector3(23.0, 0.02, -9.0), _mats["road"], false, PI * 0.5)

	# Planked wooden boardwalks along Main Street
	_add_box(self, Vector3(50.0, 0.12, 2.6), Vector3(-2.0, 0.06, -2.7), _mats["wood"])
	_add_box(self, Vector3(44.0, 0.12, 2.1), Vector3(-6.0, 0.06, 7.0), _mats["wood"])

	# Textured Sierra meadows & shaded grove
	_add_cyl(self, 16.5, 17.0, 0.06, Vector3(-16.0, 0.02, 19.0), _mats["grass"])
	_add_cyl(self, 15.5, 16.0, 0.06, Vector3(9.0, 0.02, 18.0), _mats["grass"])
	_add_cyl(self, 18.5, 19.0, 0.06, POND_CENTER + Vector3(0, 0.03, 0), _mats["grove_grass"])

func _build_distant_hills() -> void:
	var hill_specs := [
		[Vector3(-68, 8, -55), 24.0, 26.0], [Vector3(-24, 10, -70), 28.0, 32.0],
		[Vector3(24, 11, -70), 32.0, 30.0], [Vector3(74, 8, -45), 26.0, 28.0],
		[Vector3(82, 7, 6), 24.0, 24.0], [Vector3(68, 9, 46), 28.0, 28.0],
		[Vector3(12, 10, 58), 32.0, 28.0], [Vector3(-42, 9, 54), 28.0, 28.0],
		[Vector3(-72, 7, 10), 24.0, 24.0]
	]
	for hs in hill_specs:
		_add_sphere(self, float(hs[1]), hs[0], _mats["hill"], Vector3(1.2, float(hs[2]) / float(hs[1]) * 0.6, 1.0))

func _build_creek_and_bridge() -> void:
	_add_box(self, Vector3(4.8, 0.14, 110.0), Vector3(28.5, 0.04, 0.0), _water_mat)
	_add_blocker_box(self, Vector3(4.4, 2.0, 42.0), Vector3(28.5, 1.0, -22.8))
	_add_blocker_box(self, Vector3(4.4, 2.0, 42.0), Vector3(28.5, 1.0, 27.2))

	# Granite boulders lining Angels Creek banks!
	var rocks := [
		Vector3(25.8, 0.3, -4.5), Vector3(31.2, 0.4, -7.2), Vector3(25.6, 0.35, -13.5),
		Vector3(31.4, 0.45, -19.0), Vector3(25.9, 0.35, 8.8), Vector3(31.1, 0.4, 12.4),
		Vector3(26.0, 0.3, 18.0), Vector3(31.0, 0.35, -2.5)
	]
	for rk in rocks:
		_add_sphere(self, 0.65, rk, _mats["stone"], Vector3(1.3, 0.72, 1.1))

	# Sturdy planked wooden footbridge spanning Angels Creek (flush for smooth walking!)
	_add_box(self, Vector3(7.4, 0.12, 6.8), Vector3(28.5, 0.06, 2.2), _mats["wood_dark"], false)
	for rail_z in [-1.1, 5.5]:
		_add_box(self, Vector3(7.0, 0.16, 0.18), Vector3(28.5, 0.98, rail_z), _mats["wood"], true)
		_add_box(self, Vector3(7.0, 0.12, 0.14), Vector3(28.5, 0.54, rail_z), _mats["wood"])
		for post_x in [25.2, 27.4, 29.6, 31.8]:
			_add_box(self, Vector3(0.22, 1.15, 0.22), Vector3(post_x, 0.58, rail_z), _mats["wood_dark"])
	for px in [25.2, 31.8]:
		_add_box(self, Vector3(0.24, 2.4, 0.24), Vector3(px, 1.2, -1.1), _mats["wood_dark"])
		_add_lantern(self, Vector3(px, 2.45, -1.1), false)

func _build_big_flume() -> void:
	var root := Node3D.new()
	root.name = "BigFlume"
	add_child(root)
	var fy := 4.4
	_add_box(root, Vector3(13.0, 0.24, 1.4), Vector3(26.0, fy, -16.5), _mats["wood"])
	_add_box(root, Vector3(13.0, 0.6, 0.14), Vector3(26.0, fy + 0.32, -17.15), _mats["wood_dark"])
	_add_box(root, Vector3(13.0, 0.6, 0.14), Vector3(26.0, fy + 0.32, -15.85), _mats["wood_dark"])
	_add_box(root, Vector3(12.6, 0.25, 1.05), Vector3(25.9, fy + 0.22, -16.5), _water_mat)
	for lx in [20.5, 24.5, 28.5, 31.8]:
		_add_box(root, Vector3(0.32, fy, 0.32), Vector3(lx, fy * 0.5, -17.0), _mats["wood_dark"], true)
		_add_box(root, Vector3(0.32, fy, 0.32), Vector3(lx, fy * 0.5, -16.0), _mats["wood_dark"], true)
		# Diagonal timber X-bracing!
		_add_box(root, Vector3(0.14, 4.4, 0.14), Vector3(lx, fy * 0.5, -16.5), _mats["wood"], false, 0.0, 0.24)
	_flume_splash = _add_cyl(root, 0.32, 0.70, fy, Vector3(32.8, fy * 0.5, -16.5), _water_mat)
	# Sluice box, shovel & gold pan on creek bank
	_add_box(root, Vector3(3.0, 0.55, 0.9), Vector3(24.6, 0.35, -11.5), _mats["wood"], true)
	_add_box(root, Vector3(2.8, 0.15, 0.65), Vector3(24.6, 0.58, -11.5), _water_mat)
	_add_cyl(root, 0.32, 0.20, 0.10, Vector3(23.5, 0.10, -10.3), _mats["iron"]) # Tin gold pan!
	_add_sign(root, "THE BIG FLUME (UNFINISHED)", Vector3(26.0, fy + 1.35, -15.6), 0.0, 0.011)

func _build_tavern() -> void:
	var t := Node3D.new()
	t.name = "AngelsTavern"
	add_child(t)
	var h := 4.8

	# Stone foundation & warm varnished oak floorboards
	_add_box(t, Vector3(18.6, 0.25, 18.6), Vector3(-17.0, 0.0, -13.0), _mats["stone"])
	_add_box(t, Vector3(18.0, 0.14, 18.0), Vector3(-17.0, 0.11, -13.0), _mats["wood_dark"])

	# Clapboard timber walls (doorway open x = -19.2..-14.8)
	_add_box(t, Vector3(18.0, h, 0.4), Vector3(-17.0, h * 0.5, -22.0), _mats["tavern_wall"], true)
	_add_box(t, Vector3(0.4, h, 18.0), Vector3(-26.0, h * 0.5, -13.0), _mats["tavern_wall"], true)
	_add_box(t, Vector3(0.4, h, 18.0), Vector3(-8.0, h * 0.5, -13.0), _mats["tavern_wall"], true)
	_add_box(t, Vector3(6.8, h, 0.4), Vector3(-22.6, h * 0.5, -4.0), _mats["tavern_wall"], true)
	_add_box(t, Vector3(6.8, h, 0.4), Vector3(-11.4, h * 0.5, -4.0), _mats["tavern_wall"], true)
	_add_box(t, Vector3(4.8, 1.4, 0.4), Vector3(-17.0, h - 0.7, -4.0), _mats["tavern_wall"])

	# Warm Glowing Paned Windows on front & side walls!
	_add_window(t, Vector3(-22.5, 2.35, -3.76), 0.0, Vector2(2.4, 1.85))
	_add_window(t, Vector3(-11.5, 2.35, -3.76), 0.0, Vector2(2.4, 1.85))
	_add_window(t, Vector3(-7.76, 2.35, -10.5), PI * 0.5, Vector2(2.2, 1.75))
	_add_window(t, Vector3(-7.76, 2.35, -16.5), PI * 0.5, Vector2(2.2, 1.75))

	# Classic Gold-Rush Western false-front facade, cornice trim & covered porch!
	_add_box(t, Vector3(18.6, 2.4, 0.48), Vector3(-17.0, h + 1.2, -3.9), _mats["wood_dark"])
	_add_box(t, Vector3(19.2, 0.28, 0.72), Vector3(-17.0, h + 2.45, -3.85), _mats["wood_light"])
	_add_sign(t, "ANGEL'S TAVERN  •  EST. 1849", Vector3(-17.0, h + 1.2, -3.55), 0.0, 0.015)

	# Covered front porch roof & timber support posts!
	_add_box(t, Vector3(18.4, 0.18, 2.8), Vector3(-17.0, 3.65, -2.5), _mats["roof"], false, 0.0, 0.14)
	for px in [-25.5, -19.8, -14.2, -8.5]:
		_add_box(t, Vector3(0.24, 3.55, 0.24), Vector3(px, 1.8, -1.5), _mats["wood_dark"], true)

	# Detailed batwing swinging saloon doors (non-colliding so you glide smoothly inside!)
	_add_box(t, Vector3(1.5, 1.45, 0.10), Vector3(-18.2, 1.4, -4.0), _mats["wood_light"], false, 0.26)
	_add_box(t, Vector3(1.5, 1.45, 0.10), Vector3(-15.8, 1.4, -4.0), _mats["wood_light"], false, -0.26)

	_add_lantern(t, Vector3(-19.6, 3.1, -3.2), false)
	_add_lantern(t, Vector3(-14.4, 3.1, -3.2), false)

	# Gabled shingled roof + brick chimney with gently rising smoke!
	_tavern_roof = Node3D.new()
	_add_box(_tavern_roof, Vector3(19.0, 0.30, 10.6), Vector3(-17.0, h + 1.2, -17.6), _mats["roof"], false, 0.0, -0.24)
	_add_box(_tavern_roof, Vector3(19.0, 0.30, 10.6), Vector3(-17.0, h + 1.2, -8.4), _mats["roof"], false, 0.0, 0.24)
	_add_box(_tavern_roof, Vector3(19.2, 0.35, 0.5), Vector3(-17.0, h + 2.45, -13.0), _mats["wood_dark"])
	# Brick chimney stack over bar-room stove!
	_add_box(_tavern_roof, Vector3(1.2, 3.2, 1.2), Vector3(-22.2, h + 2.4, -11.0), _mats["brick"])
	var smoke_m := _mat("chim_smoke", Color(0.84, 0.82, 0.80), 0.95, 0.0, Color.BLACK, 0.0, 0.32)
	for i in range(5):
		var sm := _add_sphere(_tavern_roof, 0.55, Vector3(-22.2, h + 4.2 + float(i) * 0.9, -11.0), smoke_m)
		_chimney_smoke.append({"node": sm, "base": Vector3(-22.2, h + 4.1, -11.0), "phase": float(i) * 0.20})
	t.add_child(_tavern_roof)

	# ---- RICH TAVERN INTERIOR ----
	# Mahogany Bar Counter, brass footrail, oak kegs & glass bottles!
	_add_box(t, Vector3(11.0, 1.05, 1.1), Vector3(-18.5, 0.58, -18.5), _mats["wood_dark"], true)
	_add_box(t, Vector3(11.2, 0.12, 1.35), Vector3(-18.5, 1.12, -18.5), _mats["wood_light"])
	_add_cyl(t, 0.04, 0.04, 10.6, Vector3(-18.5, 0.24, -17.85), _mats["brass"], false, Vector3(0, 0, PI * 0.5))
	_add_box(t, Vector3(9.8, 2.3, 0.45), Vector3(-18.5, 1.2, -21.5), _mats["wood_dark"])
	for bx in [-22.4, -21.4, -20.4, -19.4, -18.4, -17.4, -16.4, -15.4, -14.4]:
		_add_cyl(t, 0.07, 0.10, 0.42, Vector3(bx, 1.80, -21.3), _mats["glass_amber"] if int(absf(float(bx) * 10.0)) % 2 == 0 else _mats["glass_green"])
	# Whiskey kegs behind bar
	_add_cyl(t, 0.38, 0.38, 0.72, Vector3(-24.2, 0.48, -20.5), _mats["wood"], true, Vector3(PI * 0.5, 0, 0))
	_add_cyl(t, 0.38, 0.38, 0.72, Vector3(-24.2, 1.20, -20.5), _mats["wood"], false, Vector3(PI * 0.5, 0, 0))
	# Framed landscape painting over the bar
	_add_box(t, Vector3(2.8, 1.6, 0.10), Vector3(-18.5, 3.2, -21.75), _mats["brass"])
	_add_box(t, Vector3(2.5, 1.3, 0.12), Vector3(-18.5, 3.2, -21.73), _mats["grass"])
	# Bar stools
	for sx in [-22.2, -20.2, -18.2, -16.2, -14.2]:
		_add_cyl(t, 0.28, 0.26, 0.08, Vector3(sx, 0.72, -17.1), _mats["wood_light"])
		_add_cyl(t, 0.07, 0.12, 0.64, Vector3(sx, 0.38, -17.1), _mats["wood_dark"])

	# Subtle Tin Teaspoon resting on the far right end of the bar!
	_bar_teaspoon_mesh = Node3D.new()
	_bar_teaspoon_mesh.position = bar_teaspoon_pos
	_add_box(_bar_teaspoon_mesh, Vector3(0.28, 0.03, 0.05), Vector3(-0.06, 0.14, 0.0), _mats["silver"])
	_add_cyl(_bar_teaspoon_mesh, 0.06, 0.05, 0.03, Vector3(0.11, 0.14, 0.0), _mats["silver"])
	t.add_child(_bar_teaspoon_mesh)

	# Brick Hearth + Glowing Cast-Iron Bar-Room Stove + Simon Wheeler's Wooden Chair!
	var stove_p := Vector3(-22.2, 0.0, -11.0)
	_add_box(t, Vector3(2.4, 0.16, 2.4), stove_p + Vector3(0, 0.16, 0), _mats["brick"])
	_add_cyl(t, 0.62, 0.70, 1.55, stove_p + Vector3(0, 0.96, 0), _mats["iron"], true)
	_add_cyl(t, 0.72, 0.72, 0.08, stove_p + Vector3(0, 1.74, 0), _mats["iron"])
	_add_cyl(t, 0.18, 0.18, 3.2, stove_p + Vector3(0, 3.3, 0), _mats["iron"])
	_add_box(t, Vector3(0.45, 0.35, 0.16), stove_p + Vector3(0.60, 0.88, 0.0), _mats["ember"])
	_stove_light = OmniLight3D.new()
	_stove_light.position = stove_p + Vector3(1.1, 1.5, 0.0)
	_stove_light.light_color = Color(1.0, 0.50, 0.16)
	_stove_light.light_energy = 2.6
	_stove_light.omni_range = 15.0
	t.add_child(_stove_light)

	# Brass hanging chandelier in center of tavern
	_add_cyl(t, 0.04, 0.04, 1.0, Vector3(-16.5, 4.3, -12.5), _mats["iron"])
	_add_cyl(t, 0.95, 0.95, 0.08, Vector3(-16.5, 3.85, -12.5), _mats["brass"])
	_add_lantern(t, Vector3(-16.5, 3.7, -12.5), true, 16.0)

	# Poker Table & wooden chairs & scattered cards
	_add_box(t, Vector3(2.6, 0.10, 1.8), Vector3(-14.0, 0.88, -10.5), _mats["wood_dark"], true)
	_add_box(t, Vector3(2.35, 0.05, 1.55), Vector3(-14.0, 0.94, -10.5), _mats["felt"])
	for lx in [-15.1, -12.9]:
		for lz in [-11.2, -9.8]:
			_add_box(t, Vector3(0.14, 0.84, 0.14), Vector3(lx, 0.45, lz), _mats["wood_dark"])
	_add_box(t, Vector3(0.24, 0.02, 0.34), Vector3(-14.3, 0.98, -10.4), _mats["paper"], false, 0.3)
	_add_box(t, Vector3(0.24, 0.02, 0.34), Vector3(-13.7, 0.98, -10.6), _mats["paper"], false, -0.4)

	# Quiet Corner Booth in Angel's Tavern (where the white-suited traveler used to sit before retreating to his pine-woods cabin)
	_add_box(t, Vector3(3.4, 1.55, 0.25), Vector3(-10.0, 0.82, -15.8), _mats["wood_dark"], true)
	_add_box(t, Vector3(1.85, 0.10, 1.25), Vector3(-10.2, 0.86, -17.2), _mats["wood_light"], true)
	_add_cyl(t, 0.12, 0.28, 0.78, Vector3(-10.2, 0.44, -17.2), _mats["wood_dark"])
	_add_cyl(t, 0.10, 0.09, 0.22, Vector3(-9.75, 1.02, -17.1), _mats["brass"]) # Forgotten mug
	_add_lantern(t, Vector3(-9.0, 2.8, -18.5), false)

func _build_general_store() -> void:
	var s := Node3D.new()
	s.name = "GeneralStore"
	add_child(s)
	var h := 4.6

	_add_box(s, Vector3(16.6, 0.25, 17.6), Vector3(12.0, 0.0, -12.5), _mats["stone"])
	_add_box(s, Vector3(16.0, 0.14, 17.0), Vector3(12.0, 0.11, -12.5), _mats["wood"])
	_add_box(s, Vector3(16.0, h, 0.4), Vector3(12.0, h * 0.5, -21.0), _mats["store_wall"], true)
	_add_box(s, Vector3(0.4, h, 17.0), Vector3(4.0, h * 0.5, -12.5), _mats["store_wall"], true)
	_add_box(s, Vector3(0.4, h, 17.0), Vector3(20.0, h * 0.5, -12.5), _mats["store_wall"], true)
	_add_box(s, Vector3(6.0, h, 0.4), Vector3(7.0, h * 0.5, -4.0), _mats["store_wall"], true)
	_add_box(s, Vector3(6.0, h, 0.4), Vector3(17.0, h * 0.5, -4.0), _mats["store_wall"], true)
	_add_box(s, Vector3(4.2, 1.3, 0.4), Vector3(12.0, h - 0.65, -4.0), _mats["store_wall"])

	# Glowing paned store display windows!
	_add_window(s, Vector3(7.0, 2.3, -3.76), 0.0, Vector2(2.6, 1.9))
	_add_window(s, Vector3(17.0, 2.3, -3.76), 0.0, Vector2(2.6, 1.9))

	# Western false-front & covered front porch
	_add_box(s, Vector3(16.6, 2.2, 0.48), Vector3(12.0, h + 1.1, -3.9), _mats["wood_dark"])
	_add_box(s, Vector3(17.2, 0.26, 0.70), Vector3(12.0, h + 2.25, -3.85), _mats["wood_light"])
	_add_sign(s, "CALAVERAS GENERAL STORE & ASSAYER", Vector3(12.0, h + 1.1, -3.55), 0.0, 0.013)
	_add_box(s, Vector3(16.4, 0.18, 2.8), Vector3(12.0, 3.55, -2.5), _mats["roof"], false, 0.0, 0.14)
	for px in [4.5, 9.6, 14.4, 19.5]:
		_add_box(s, Vector3(0.24, 3.45, 0.24), Vector3(px, 1.75, -1.5), _mats["wood_dark"], true)
	_add_lantern(s, Vector3(9.6, 3.0, -3.2), false)
	_add_lantern(s, Vector3(14.4, 3.0, -3.2), false)

	_store_roof = Node3D.new()
	_add_box(_store_roof, Vector3(17.0, 0.30, 10.0), Vector3(12.0, h + 1.1, -16.8), _mats["roof"], false, 0.0, -0.24)
	_add_box(_store_roof, Vector3(17.0, 0.30, 10.0), Vector3(12.0, h + 1.1, -8.2), _mats["roof"], false, 0.0, 0.24)
	s.add_child(_store_roof)

	# Rich General Store Interior: counter, brass assay scale, colorful cloth bolts, jars, sacks, crates
	_add_box(s, Vector3(11.0, 1.0, 1.15), Vector3(12.0, 0.56, -16.0), _mats["wood_dark"], true)
	_add_box(s, Vector3(11.2, 0.10, 1.35), Vector3(12.0, 1.08, -16.0), _mats["wood_light"])
	# Brass assay balance scale & Unclaimed Eastern Letter addressed to "Rev. L. W. Smiley"!
	_add_cyl(s, 0.06, 0.18, 0.48, Vector3(8.5, 1.35, -16.0), _mats["brass"])
	_add_box(s, Vector3(0.65, 0.04, 0.04), Vector3(8.5, 1.56, -16.0), _mats["brass"])
	_add_box(s, Vector3(0.42, 0.03, 0.28), Vector3(14.8, 1.15, -15.8), _mats["paper"], false, 0.22)
	_add_cyl(s, 0.045, 0.045, 0.015, Vector3(14.8, 1.17, -15.8), _mats["cloth_red"]) # Red wax seal!
	# Tiered supply shelves along back wall
	_add_box(s, Vector3(13.2, 2.7, 0.65), Vector3(12.0, 1.4, -20.4), _mats["wood_dark"], true)
	var shelf_mats := [_mats["cloth_red"], _mats["canvas"], _mats["cloth_blue"], _mats["brass"], _mats["glass_amber"], _mats["wood_light"]]
	for i in range(6):
		var gx := 7.0 + float(i) * 2.0
		_add_box(s, Vector3(0.85, 0.45, 0.42), Vector3(gx, 1.55, -20.15), shelf_mats[i % shelf_mats.size()])
		_add_cyl(s, 0.18, 0.18, 0.38, Vector3(gx + 0.5, 2.25, -20.15), shelf_mats[(i + 2) % shelf_mats.size()])
	# Cracker barrel, wooden shipping crates & flour/cornmeal sacks
	_add_cyl(s, 0.52, 0.56, 1.0, Vector3(6.2, 0.56, -8.5), _mats["wood_dark"], true)
	_add_box(s, Vector3(1.1, 0.9, 1.1), Vector3(6.4, 0.52, -10.2), _mats["wood_light"], true)
	_add_sphere(s, 0.55, Vector3(17.5, 0.55, -9.0), _mats["canvas"], Vector3(1.0, 1.25, 0.9))
	_add_sphere(s, 0.48, Vector3(16.6, 0.48, -9.8), _mats["canvas"], Vector3(1.0, 1.15, 0.9))
	_add_lantern(s, Vector3(12.0, 3.7, -12.5), true, 16.0)

func _build_corral_and_camp() -> void:
	var c := Node3D.new()
	c.name = "Corral"
	add_child(c)
	for rail_y in [0.55, 1.10]:
		_add_box(c, Vector3(18.0, 0.14, 0.14), Vector3(-17.0, rail_y, 12.0), _mats["wood"], rail_y == 1.10)
		_add_box(c, Vector3(18.0, 0.14, 0.14), Vector3(-17.0, rail_y, 26.0), _mats["wood"], rail_y == 1.10)
		_add_box(c, Vector3(0.14, 0.14, 14.0), Vector3(-26.0, rail_y, 19.0), _mats["wood"], rail_y == 1.10)
		_add_box(c, Vector3(0.14, 0.14, 14.0), Vector3(-8.0, rail_y, 19.0), _mats["wood"], rail_y == 1.10)
	for px in [-26.0, -21.5, -17.0, -12.5, -8.0]:
		_add_cyl(c, 0.13, 0.15, 1.45, Vector3(px, 0.72, 12.0), _mats["wood_dark"])
		_add_cyl(c, 0.13, 0.15, 1.45, Vector3(px, 0.72, 26.0), _mats["wood_dark"])
	# Water trough in corral
	_add_box(c, Vector3(2.2, 0.55, 0.85), Vector3(-22.5, 0.28, 15.0), _mats["wood_dark"], true)
	_add_box(c, Vector3(1.9, 0.12, 0.62), Vector3(-22.5, 0.52, 15.0), _water_mat)

	# Sculpted Fifteen-Minute Nag (detailed asthmatic bay mare with saddle, mane, ears, hooves & swishing tail!)
	var nag_parts := AnimalFactory.create_fifteen_minute_nag()
	_nag_root = nag_parts["root"]
	_nag_head = nag_parts["head"]
	_nag_tail = nag_parts["tail"]
	_nag_puff = nag_parts["puff"]
	_nag_root.position = Vector3(-18.5, 0.0, 18.2)
	c.add_child(_nag_root)
	_add_sign(_nag_root, "The Fifteen-Minute Nag", Vector3(0, 2.75, 0), 0.0, 0.008)

	# Simon Wheeler's legendary Yeller One-Eyed Cow with the short stump tail like a bannanner!
	var cow_parts := AnimalFactory.create_yellow_one_eyed_cow()
	_cow_root = cow_parts["root"]
	_cow_head = cow_parts["head"]
	_cow_stump = cow_parts["stump"]
	_cow_root.position = Vector3(-12.2, 0.0, 21.8)
	_cow_root.rotation.y = -0.45
	c.add_child(_cow_root)
	_add_sign(_cow_root, "Smiley's Yeller One-Eyed Cow", Vector3(0, 2.45, 0), 0.0, 0.0075)

	# Smiley's fighting rooster ("chicken cock") strutting by the corral!
	_rooster_root = AnimalFactory.create_rooster()
	_rooster_root.position = Vector3(-9.8, 0.0, 14.4)
	c.add_child(_rooster_root)

	# Two little birds setting on the corral fence ("which one would fly first"!)
	var b1 := AnimalFactory.create_fence_bird(Color(0.32, 0.44, 0.56))
	b1.position = Vector3(-13.8, 1.18, 12.0)
	b1.rotation.y = 0.4
	c.add_child(b1)
	var b2 := AnimalFactory.create_fence_bird(Color(0.58, 0.42, 0.28))
	b2.position = Vector3(-12.2, 1.18, 12.0)
	b2.rotation.y = -0.5
	c.add_child(b2)
	_fence_birds = [b1, b2]

	# Smiley's straddle-bug (hidden while lost in the covered wagon; scuttles proudly again once returned!)
	_straddle_bug = Node3D.new()
	_straddle_bug.position = Vector3(-1.4, 0.08, 9.5)
	_add_sphere(_straddle_bug, 0.10, Vector3.ZERO, _mats["iron"], Vector3(0.85, 0.55, 1.35))
	for sx in [-1.0, 1.0]:
		for sz in [-0.07, 0.0, 0.07]:
			_add_box(_straddle_bug, Vector3(0.14, 0.02, 0.02), Vector3(sx * 0.11, -0.02, sz), _mats["iron"])
	_straddle_bug.visible = false
	c.add_child(_straddle_bug)

	# Andrew Jackson's doghouse, wooden memorial cross & hidden parchment homage note (appears once posted!)
	var aj := Vector3(-5.5, 0.0, 23.0)
	_add_box(c, Vector3(1.4, 0.95, 1.5), aj + Vector3(0, 0.48, 0), _mats["wood"], true)
	_add_box(c, Vector3(1.65, 0.16, 1.0), aj + Vector3(0, 1.12, -0.35), _mats["roof"], false, 0.0, -0.48)
	_add_box(c, Vector3(1.65, 0.16, 1.0), aj + Vector3(0, 1.12, 0.35), _mats["roof"], false, 0.0, 0.48)
	_add_box(c, Vector3(0.18, 1.35, 0.14), aj + Vector3(1.5, 0.68, 0), _mats["wood_light"])
	_add_box(c, Vector3(0.85, 0.16, 0.14), aj + Vector3(1.5, 0.98, 0), _mats["wood_light"])
	_add_sign(c, "Andrew Jackson", aj + Vector3(1.5, 1.58, 0), 0.0, 0.007)
	_dog_homage_note = Node3D.new()
	_dog_homage_note.position = aj + Vector3(0.0, 0.56, 0.78)
	_add_box(_dog_homage_note, Vector3(0.56, 0.44, 0.04), Vector3.ZERO, _mats["paper"])
	_add_cyl(_dog_homage_note, 0.04, 0.04, 0.05, Vector3(0.0, 0.18, 0.02), _mats["cloth_red"], false, Vector3(PI * 0.5, 0, 0))
	MeshBatcher.merge_into_single(_dog_homage_note, [], "DogHomageNoteMesh")
	_dog_homage_note.visible = false
	c.add_child(_dog_homage_note)

	# Parson Walker's Peaked Canvas Camp-Meeting Tent!
	var camp := Node3D.new()
	camp.name = "CampMeeting"
	add_child(camp)
	_add_box(camp, Vector3(13.2, 0.18, 5.4), Vector3(9.0, 4.25, 15.6), _mats["canvas"], false, 0.0, 0.26)
	_add_box(camp, Vector3(13.2, 0.18, 5.4), Vector3(9.0, 4.25, 20.4), _mats["canvas"], false, 0.0, -0.26)
	for cx in [2.8, 9.0, 15.2]:
		for cz in [13.5, 22.5]:
			_add_cyl(camp, 0.11, 0.13, 3.8, Vector3(cx, 1.9, cz), _mats["wood_dark"], true)
	_add_lantern(camp, Vector3(9.0, 3.6, 15.0), true, 12.0)
	# Wooden preacher podium + benches
	_add_box(camp, Vector3(1.1, 1.25, 0.75), Vector3(9.0, 0.62, 13.8), _mats["wood_dark"], true)
	for bz in [16.0, 18.0, 20.0]:
		_add_box(camp, Vector3(3.6, 0.14, 0.55), Vector3(6.2, 0.46, bz), _mats["wood"], true)
		_add_box(camp, Vector3(3.6, 0.14, 0.55), Vector3(11.8, 0.46, bz), _mats["wood"], true)
	_add_sign(camp, "PARSON WALKER'S CAMP-MEETING", Vector3(9.0, 5.15, 13.3), 0.0, 0.011)

func _build_frog_pond_grove() -> void:
	var grove := Node3D.new()
	grove.name = "FrogPondGrove"
	add_child(grove)

	_add_cyl(grove, 8.2, 8.6, 0.14, POND_CENTER + Vector3(0, 0.07, 0), _pond_mat)
	_add_blocker_cyl(grove, 6.4, 2.0, POND_CENTER + Vector3(0, 1.0, 0))

	# Mossy pond bank boulders
	for bi in range(8):
		var a := float(bi) * (TAU / 8.0) + 0.5
		_add_sphere(grove, 0.75, POND_CENTER + Vector3(cos(a) * 8.5, 0.25, sin(a) * 8.5), _mats["stone"], Vector3(1.4, 0.62, 1.1))

	# Lily Pads, Blossoms & Sculpted Pond Frogs (with eyes!)
	var pad_offsets := [
		Vector3(-3.2, 0.16, -2.0), Vector3(2.8, 0.16, -2.5), Vector3(1.5, 0.16, 3.1),
		Vector3(-3.8, 0.16, 2.4), Vector3(4.2, 0.16, 0.5), Vector3(-0.6, 0.16, -4.0)
	]
	for i in range(pad_offsets.size()):
		var p: Vector3 = POND_CENTER + pad_offsets[i]
		_add_cyl(grove, 0.88, 0.88, 0.05, p, _mats["lily"])
		if i % 2 == 0:
			_add_cyl(grove, 0.24, 0.16, 0.14, p + Vector3(0.25, 0.08, -0.15), _mats["blossom"])
		if i < 4:
			var frog := FrogFactory.create_frog_3d(1.25)
			frog.position = p + Vector3(0, 0.04, 0)
			frog.rotation.y = float(i) * 1.4
			grove.add_child(frog)
			_pond_frogs.append({"node": frog, "base_y": p.y + 0.04, "phase": float(i) * 1.7})

	for ang_i in range(16):
		var a := float(ang_i) * (TAU / 16.0) + 0.2
		var rp := POND_CENTER + Vector3(cos(a) * 8.4, 0.0, sin(a) * 8.4)
		_add_cyl(grove, 0.035, 0.05, 1.45, rp + Vector3(0, 0.72, 0), _mats["lily"])
		_add_cyl(grove, 0.085, 0.085, 0.34, rp + Vector3(0, 1.25, 0), _mats["wood_dark"])

	var pine_spots := [
		Vector3(36.0, 0, -25.0), Vector3(43.5, 0, -27.0), Vector3(51.5, 0, -26.0),
		Vector3(57.5, 0, -21.0), Vector3(58.0, 0, -11.5), Vector3(52.5, 0, -6.0),
		Vector3(44.5, 0, -5.5)
	]
	for pp in pine_spots:
		_spawn_pine(grove, pp, 1.18)

	var aspen_spots := [
		Vector3(39.0, 0, -22.2), Vector3(47.0, 0, -25.5), Vector3(54.5, 0, -18.5),
		Vector3(55.5, 0, -10.5), Vector3(48.5, 0, -6.5), Vector3(42.5, 0, -7.2)
	]
	for ap in aspen_spots:
		_spawn_aspen(grove, ap)

	# Wooden Frog-Catching Dock jutting into the shaded pond, wide clear entry/exit path & clean front signpost!
	var dock := Node3D.new()
	dock.position = Vector3(39.2, 0.0, -15.6)
	dock.rotation.y = 0.08
	grove.add_child(dock)
	_add_box(dock, Vector3(4.2, 0.16, 2.2), Vector3(1.2, 0.24, 0.0), _mats["wood"], false)
	for dx in [-0.7, 1.2, 3.1]:
		for dz in [-0.95, 0.95]:
			_add_cyl(dock, 0.11, 0.13, 0.95, Vector3(dx, 0.45, dz), _mats["wood_dark"])
	# Dock lantern post & warm golden lamp reflecting over the lily pads
	_add_cyl(dock, 0.09, 0.11, 2.5, Vector3(2.9, 1.25, -0.95), _mats["wood_dark"])
	_add_lantern(dock, Vector3(2.9, 2.55, -0.95), true, 12.0)
	# Wooden frog bucket & leaning long-handled dip-net!
	_add_cyl(dock, 0.28, 0.22, 0.44, Vector3(2.4, 0.54, 0.65), _mats["wood_dark"])
	_add_cyl(dock, 0.035, 0.035, 2.0, Vector3(2.5, 1.15, -0.70), _mats["wood_light"], false, Vector3(0.28, 0, -0.22))
	_add_cyl(dock, 0.26, 0.18, 0.34, Vector3(2.74, 2.02, -0.46), _mats["canvas"], false, Vector3(0.28, 0, -0.22))
	# Clean, completely unobstructed front signpost at the dock entrance!
	_add_cyl(dock, 0.07, 0.09, 2.05, Vector3(-1.15, 1.02, 1.35), _mats["wood_dark"])
	var dock_sign := _add_sign(dock, "FROG POND DOCK", Vector3(-1.15, 2.22, 1.35), 0.0, 0.0085)
	dock_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED

	# Carved wooden bench tucked neatly north of the dock (leaving the dock entrance & exit wide open!)
	_add_box(grove, Vector3(2.3, 0.14, 0.65), Vector3(36.6, 0.48, -19.2), _mats["wood"], true, -0.45)
	_add_box(grove, Vector3(2.3, 0.45, 0.12), Vector3(36.3, 0.78, -19.45), _mats["wood_dark"], false, -0.45)

	for fi in range(12):
		var ff := _add_sphere(grove, 0.085, POND_CENTER + Vector3(cos(fi * 0.7) * 7.2, 1.4 + float(fi % 3) * 0.55, sin(fi * 0.7) * 7.2), _mats["lantern"])
		_fireflies.append({"node": ff, "base": ff.position, "phase": float(fi) * 1.1})

func _spawn_pine(parent: Node3D, pos: Vector3, scale_f: float = 1.0) -> void:
	var tr := Node3D.new()
	tr.position = pos
	tr.scale = Vector3.ONE * scale_f
	parent.add_child(tr)
	_add_cyl(tr, 0.28, 0.48, 4.0, Vector3(0, 2.0, 0), _mats["pine_trunk"], true)
	_add_cyl(tr, 0.14, 2.6, 3.4, Vector3(0, 4.2, 0), _mats["pine_leaf"])
	_add_cyl(tr, 0.12, 2.2, 3.0, Vector3(0, 6.0, 0), _mats["pine_leaf_hi"])
	_add_cyl(tr, 0.10, 1.65, 2.6, Vector3(0, 7.6, 0), _mats["pine_leaf"])
	_add_cyl(tr, 0.04, 1.05, 2.0, Vector3(0, 9.0, 0), _mats["pine_leaf_hi"])

func _spawn_aspen(parent: Node3D, pos: Vector3) -> void:
	var tr := Node3D.new()
	tr.position = pos
	parent.add_child(tr)
	# Textured pale birch-bark Quaking Aspen trunk!
	_add_cyl(tr, 0.18, 0.27, 4.4, Vector3(0, 2.2, 0), _mats["aspen_trunk"], true)
	var crown := Node3D.new()
	crown.position = Vector3(0, 4.9, 0)
	tr.add_child(crown)
	var offsets := [
		[Vector3(0, 0.8, 0), 1.85, "aspen_gold"],
		[Vector3(-1.2, -0.1, 0.65), 1.45, "aspen_sage"],
		[Vector3(1.15, 0.1, -0.55), 1.55, "aspen_amber"],
		[Vector3(0.25, 1.9, 0.2), 1.30, "aspen_gold"],
		[Vector3(-0.6, 1.2, -0.8), 1.25, "aspen_gold"]
	]
	for o in offsets:
		_add_sphere(crown, float(o[1]), o[0], _mats[String(o[2])], Vector3(1.0, 0.88, 1.0))
	_aspen_crowns.append({"node": crown, "phase": pos.x * 0.2 + pos.z * 0.1})

func _build_woods_cabin() -> void:
	# Secluded Jackass-Hill-style Sierra log cabin tucked deep in the pine woods behind Angel's Camp!
	var cab := Node3D.new()
	cab.name = "WoodsCabin"
	add_child(cab)

	# Shaded pine-forest floor clearing & faint narrow woodland footpath winding from behind the alley
	_add_cyl(cab, 14.5, 15.0, 0.05, CABIN_CENTER + Vector3(0.0, 0.02, 1.5), _mats["grove_grass"])
	_add_box(cab, Vector3(2.2, 0.03, 12.0), Vector3(-2.4, 0.025, -26.5), _mats["road"], false, 0.25)
	_add_box(cab, Vector3(2.0, 0.03, 11.5), Vector3(-8.8, 0.025, -33.2), _mats["road"], false, 1.12)

	# Stone foundation & cozy rustic log cabin walls (facing south +Z)
	var cx := CABIN_CENTER.x
	var cz := CABIN_CENTER.z - 1.4
	_add_box(cab, Vector3(8.0, 0.26, 6.0), Vector3(cx, 0.13, cz), _mats["stone"])
	_add_box(cab, Vector3(7.6, 3.6, 5.6), Vector3(cx, 2.0, cz), _mats["tavern_wall"], true)
	# Horizontal log trim beams along front cabin wall for authentic log-cabin texture
	for ly in [0.65, 1.35, 2.05, 2.75, 3.45]:
		_add_cyl(cab, 0.14, 0.14, 7.9, Vector3(cx, ly, cz + 2.82), _mats["wood_dark"], false, Vector3(0, 0, PI * 0.5))
	# Rustic plank front door & warm glowing cabin window
	_add_box(cab, Vector3(1.25, 2.45, 0.16), Vector3(cx - 2.0, 1.48, cz + 2.86), _mats["wood_dark"])
	_add_sphere(cab, 0.06, Vector3(cx - 1.55, 1.42, cz + 2.98), _mats["brass"])
	_add_window(cab, Vector3(cx + 1.5, 2.05, cz + 2.92), 0.0, Vector2(1.9, 1.45))

	# Pitched shingled cabin roof & chinked stone chimney on west wall
	_add_box(cab, Vector3(8.6, 0.26, 4.4), Vector3(cx, 4.35, cz - 1.65), _mats["roof"], false, 0.0, -0.36)
	_add_box(cab, Vector3(8.6, 0.26, 4.4), Vector3(cx, 4.35, cz + 1.65), _mats["roof"], false, 0.0, 0.36)
	_add_box(cab, Vector3(1.2, 5.8, 1.3), Vector3(cx - 4.15, 2.9, cz - 0.3), _mats["stone"], true)

	# Covered Front Porch (floor, front step, timber posts, sloped overhang, warm porch lantern!)
	var pz := cz + 4.25
	_add_box(cab, Vector3(7.8, 0.24, 3.1), Vector3(cx, 0.12, pz), _mats["wood"], false)
	_add_box(cab, Vector3(2.8, 0.12, 0.55), Vector3(cx, 0.06, pz + 1.78), _mats["wood_dark"], false)
	_add_box(cab, Vector3(8.2, 0.18, 3.4), Vector3(cx, 3.22, pz + 0.15), _mats["roof"], false, 0.0, 0.16)
	for px in [cx - 3.6, cx - 1.2, cx + 1.2, cx + 3.6]:
		_add_box(cab, Vector3(0.20, 3.05, 0.20), Vector3(px, 1.68, pz + 1.38), _mats["wood_dark"], true)
	# Porch side railings (leaving center entry open!)
	_add_box(cab, Vector3(2.4, 0.10, 0.12), Vector3(cx - 2.4, 0.95, pz + 1.38), _mats["wood"])
	_add_box(cab, Vector3(2.4, 0.10, 0.12), Vector3(cx + 2.4, 0.95, pz + 1.38), _mats["wood"])
	_add_lantern(cab, Vector3(cx + 1.2, 2.75, pz + 1.15), false)

	# Little wooden porch side table holding Mark Twain's notebook & brass coffee mug!
	var tbl := Vector3(TWAIN_PORCH_POS.x + 1.15, 0.24, TWAIN_PORCH_POS.z + 0.15)
	_add_cyl(cab, 0.36, 0.36, 0.06, tbl + Vector3(0, 0.66, 0), _mats["wood_light"])
	_add_cyl(cab, 0.07, 0.16, 0.64, tbl + Vector3(0, 0.32, 0), _mats["wood_dark"])
	_add_box(cab, Vector3(0.38, 0.04, 0.48), tbl + Vector3(-0.08, 0.72, 0.0), _mats["paper"], false, 0.22)
	_add_cyl(cab, 0.09, 0.08, 0.18, tbl + Vector3(0.18, 0.78, 0.12), _mats["brass"])

	# Sculpted Wooden ROCKING CHAIR on the cabin porch (animates in sync with Mark Twain!)
	_rocking_chair = Node3D.new()
	_rocking_chair.name = "RockingChair"
	_rocking_chair.position = TWAIN_PORCH_POS
	cab.add_child(_rocking_chair)
	# Curved wooden rocker runners (left & right)
	for rx in [-0.34, 0.34]:
		_add_box(_rocking_chair, Vector3(0.06, 0.055, 1.05), Vector3(rx, 0.04, 0.02), _mats["wood_dark"])
		_add_box(_rocking_chair, Vector3(0.06, 0.05, 0.28), Vector3(rx, 0.09, 0.56), _mats["wood_dark"], false, 0.0, -0.38)
		_add_box(_rocking_chair, Vector3(0.06, 0.05, 0.28), Vector3(rx, 0.09, -0.52), _mats["wood_dark"], false, 0.0, 0.38)
		# Front & back legs + armrests
		_add_cyl(_rocking_chair, 0.032, 0.035, 0.44, Vector3(rx, 0.26, 0.26), _mats["wood_dark"])
		_add_cyl(_rocking_chair, 0.032, 0.035, 0.44, Vector3(rx, 0.26, -0.24), _mats["wood_dark"])
		_add_cyl(_rocking_chair, 0.028, 0.028, 0.32, Vector3(rx, 0.64, 0.24), _mats["wood_dark"])
		_add_box(_rocking_chair, Vector3(0.08, 0.05, 0.64), Vector3(rx, 0.78, 0.0), _mats["wood_light"])
	# Plank chair seat + tall slatted spindle backrest
	_add_box(_rocking_chair, Vector3(0.76, 0.07, 0.62), Vector3(0, 0.48, 0.02), _mats["wood_light"])
	for bx in [-0.32, -0.16, 0.0, 0.16, 0.32]:
		_add_cyl(_rocking_chair, 0.025, 0.028, 0.88, Vector3(bx, 0.92, -0.26), _mats["wood_dark"], false, Vector3(-0.14, 0, 0))
	_add_box(_rocking_chair, Vector3(0.76, 0.12, 0.07), Vector3(0, 1.32, -0.32), _mats["wood_light"], false, 0.0, -0.14)
	MeshBatcher.merge_into_single(_rocking_chair, [], "RockingChairMesh")

	# Dense Sierra Ponderosa pine woods & boulders screening the cabin so it's a genuine hidden Easter egg!
	var woods_pines := [
		Vector3(-25.0, 0, -26.5), Vector3(-16.5, 0, -26.5), Vector3(-9.5, 0, -27.5),
		Vector3(-27.5, 0, -33.5), Vector3(-26.5, 0, -42.5), Vector3(-21.5, 0, -47.5),
		Vector3(-12.5, 0, -47.8), Vector3(-5.5, 0, -43.0), Vector3(-4.5, 0, -34.5),
		Vector3(3.0, 0, -29.0), Vector3(11.0, 0, -32.0)
	]
	for wp in woods_pines:
		_spawn_pine(cab, wp, 1.15)
	for wb in [Vector3(-22.8, 0.35, -35.0), Vector3(-8.5, 0.4, -39.0), Vector3(-11.0, 0.35, -30.0)]:
		_add_sphere(cab, 0.85, wb, _mats["stone"], Vector3(1.3, 0.68, 1.1))

	# Dense fallen-pine thicket & invisible barrier blocking the hidden woods trail until Sluice-Box Pete's homage quest is complete!
	_woods_thicket = Node3D.new()
	_woods_thicket.name = "WoodsThicketBarrier"
	_add_cyl(_woods_thicket, 0.42, 0.48, 11.5, Vector3(-2.0, 0.48, -23.4), _mats["pine_trunk"], false, Vector3(0, 0.08, PI * 0.5))
	_add_cyl(_woods_thicket, 0.34, 0.38, 9.0, Vector3(-2.4, 0.92, -24.1), _mats["wood_dark"], false, Vector3(0, -0.14, PI * 0.5))
	for bx in [-6.0, -3.2, -0.4, 2.4]:
		_add_sphere(_woods_thicket, 1.35, Vector3(bx, 1.1, -23.8), _mats["pine_leaf"], Vector3(1.2, 0.95, 1.1))
	MeshBatcher.merge_into_single(_woods_thicket, [], "WoodsThicketMesh")
	add_child(_woods_thicket)

	_woods_blocker = StaticBody3D.new()
	_woods_blocker.position = Vector3(-8.0, 2.0, -23.6)
	var wcs := CollisionShape3D.new()
	var wshape := BoxShape3D.new()
	wshape.size = Vector3(72.0, 4.0, 1.4)
	wcs.shape = wshape
	_woods_blocker.add_child(wcs)
	add_child(_woods_blocker)

func _build_main_street_props() -> void:
	# Town Notice Board with small shingled overhang
	var nb := Vector3(-1.5, 0.0, -3.7)
	_add_box(self, Vector3(0.22, 2.5, 0.22), nb + Vector3(-1.05, 1.25, 0), _mats["wood_dark"], true)
	_add_box(self, Vector3(0.22, 2.5, 0.22), nb + Vector3(1.05, 1.25, 0), _mats["wood_dark"], true)
	_add_box(self, Vector3(2.4, 1.38, 0.16), nb + Vector3(0, 1.65, 0), _mats["wood"])
	_add_box(self, Vector3(2.65, 0.18, 0.65), nb + Vector3(0, 2.52, 0.05), _mats["roof"], false, 0.0, 0.22)
	_add_box(self, Vector3(0.62, 0.78, 0.05), nb + Vector3(-0.62, 1.70, 0.10), _mats["paper"])
	_add_box(self, Vector3(0.56, 0.65, 0.05), nb + Vector3(0.04, 1.65, 0.10), _mats["paper"])
	# Bright parchment "LOST: $5" poster pinned prominently on the right side of the Town Notice Board!
	_add_box(self, Vector3(0.62, 0.74, 0.06), nb + Vector3(0.68, 1.68, 0.11), _mat("lost_poster", Color(0.98, 0.88, 0.52), 0.86))
	_add_cyl(self, 0.035, 0.035, 0.04, nb + Vector3(0.68, 1.98, 0.14), _mats["cloth_red"], false, Vector3(PI * 0.5, 0, 0))
	_add_sign(self, "LOST!\n$5", nb + Vector3(0.68, 1.68, 0.16), 0.0, 0.0042, Color(0.58, 0.10, 0.08))
	_add_sign(self, "TOWN NOTICES", nb + Vector3(0, 2.82, 0.14), 0.0, 0.008)

	# Wooden Crate + Jim Smiley's Little Lattice Box (with sculpted Dan'l Webster inside!)
	_add_box(self, Vector3(1.15, 0.85, 1.15), lattice_box_pos + Vector3(0, 0.45, 0), _mats["wood"], true)
	var box_base := lattice_box_pos + Vector3(0, 1.12, 0)
	_add_box(self, Vector3(0.76, 0.08, 0.62), box_base + Vector3(0, -0.22, 0), _mats["wood_light"])
	_add_box(self, Vector3(0.76, 0.08, 0.62), box_base + Vector3(0, 0.24, 0), _mats["wood_light"])
	for sx in [-0.34, -0.17, 0.0, 0.17, 0.34]:
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(sx, 0, 0.28), _mats["wood_dark"])
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(sx, 0, -0.28), _mats["wood_dark"])
	for sz in [-0.24, 0.0, 0.24]:
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(-0.34, 0, sz), _mats["wood_dark"])
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(0.34, 0, sz), _mats["wood_dark"])

	_danl_root = FrogFactory.create_frog_3d(0.88)
	_danl_root.position = box_base + Vector3(0, -0.18, 0)
	add_child(_danl_root)

	# Hitching posts & banded oak barrels
	for hx in [-23.0, -11.0, 6.5, 17.5]:
		_add_box(self, Vector3(2.8, 0.14, 0.14), Vector3(hx, 1.0, -1.3), _mats["wood_dark"], true)
		_add_cyl(self, 0.08, 0.09, 1.05, Vector3(hx - 1.3, 0.52, -1.3), _mats["wood_dark"])
		_add_cyl(self, 0.08, 0.09, 1.05, Vector3(hx + 1.3, 0.52, -1.3), _mats["wood_dark"])
	for bp in [Vector3(-25.2, 0.5, -2.5), Vector3(-7.4, 0.5, -2.5), Vector3(4.5, 0.5, -2.5), Vector3(19.6, 0.5, -2.5)]:
		_add_cyl(self, 0.44, 0.48, 1.0, bp, _mats["wood"], true)
		_add_cyl(self, 0.47, 0.47, 0.06, bp + Vector3(0, 0.25, 0), _mats["iron"])
		_add_cyl(self, 0.47, 0.47, 0.06, bp + Vector3(0, -0.25, 0), _mats["iron"])

	# Smiley's sly striped tom-cat perched right on the oak barrel outside Angel's Tavern!
	_tomcat_root = AnimalFactory.create_tomcat()
	_tomcat_root.position = Vector3(-7.4, 1.0, -2.5)
	_tomcat_root.rotation.y = 0.25
	add_child(_tomcat_root)

func _build_covered_wagon() -> void:
	# Authentic Gold-Rush prairie schooner wagon parked along the south edge of Main Street!
	var wg := Node3D.new()
	wg.position = Vector3(-28.5, 0.0, 7.6)
	wg.rotation.y = 0.18
	add_child(wg)
	_add_box(wg, Vector3(4.2, 0.95, 1.9), Vector3(0, 1.25, 0), _mats["wood"], true)
	# Arched canvas wagon cover
	_add_cyl(wg, 1.05, 1.05, 4.1, Vector3(0, 2.25, 0), _mats["canvas"], false, Vector3(0, 0, PI * 0.5))
	# Cozy folded wool blanket & sleeping lost straddle-bug curled up inside the back of the wagon!
	_add_box(wg, Vector3(0.95, 0.08, 0.85), Vector3(1.55, 1.76, 0.0), _mats["cloth_red"])
	_wagon_bug = Node3D.new()
	_wagon_bug.position = Vector3(1.55, 1.86, 0.0)
	_add_sphere(_wagon_bug, 0.12, Vector3.ZERO, _mats["iron"], Vector3(0.90, 0.58, 1.35))
	for sx in [-1.0, 1.0]:
		for sz in [-0.08, 0.0, 0.08]:
			_add_box(_wagon_bug, Vector3(0.14, 0.02, 0.02), Vector3(sx * 0.12, -0.02, sz), _mats["iron"])
	MeshBatcher.merge_into_single(_wagon_bug, [], "WagonBugMesh")
	wg.add_child(_wagon_bug)
	# Spoked wooden wagon wheels
	for wx in [-1.45, 1.45]:
		for wz in [-1.05, 1.05]:
			_add_cyl(wg, 0.72, 0.72, 0.12, Vector3(wx, 0.72, wz), _mats["wood_dark"], false, Vector3(PI * 0.5, 0, 0))
			_add_cyl(wg, 0.18, 0.18, 0.18, Vector3(wx, 0.72, wz), _mats["iron"], false, Vector3(PI * 0.5, 0, 0))

func _build_perimeter_trees() -> void:
	var perimeter := [
		Vector3(-34, 0, -20), Vector3(-36, 0, -6), Vector3(-34, 0, 14), Vector3(-32, 0, 28),
		Vector3(16, 0, -27), Vector3(20, 0, 18), Vector3(22, 0, 28),
		Vector3(38, 0, 12), Vector3(48, 0, 10), Vector3(54, 0, 20)
	]
	for pt in perimeter:
		_spawn_pine(self, pt, 1.08)

func _build_ambient_dust() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1850
	var dm_mat := _mat("gold_dust", Color(1.0, 0.90, 0.62), 0.5, 0.0, Color(1.0, 0.85, 0.45), 1.1, 0.55)
	for i in range(16):
		var p := Vector3(rng.randf_range(-28, 52), rng.randf_range(0.8, 5.2), rng.randf_range(-24, 24))
		var m := _add_sphere(self, 0.05, p, dm_mat)
		_dust_motes.append({"node": m, "base": p, "phase": rng.randf_range(0, TAU)})

func _build_world_bounds() -> void:
	_add_blocker_box(self, Vector3(120.0, 6.0, 1.0), Vector3(10.0, 3.0, -51.5))
	_add_blocker_box(self, Vector3(120.0, 6.0, 1.0), Vector3(10.0, 3.0, 34.0))
	_add_blocker_box(self, Vector3(1.0, 6.0, 92.0), Vector3(-42.0, 3.0, -8.0))
	_add_blocker_box(self, Vector3(1.0, 6.0, 92.0), Vector3(64.0, 3.0, -8.0))

func _batch_static_geometry() -> void:
	# Merge animated/toggled sub-props cleanly first
	var chim_excludes: Array = []
	for cs in _chimney_smoke:
		chim_excludes.append(cs["node"])
	if _tavern_roof:
		MeshBatcher.merge_into_single(_tavern_roof, chim_excludes, "TavernRoofMesh")
	if _store_roof:
		MeshBatcher.merge_into_single(_store_roof, [], "StoreRoofMesh")
	if _bar_teaspoon_mesh:
		MeshBatcher.merge_into_single(_bar_teaspoon_mesh, [], "TeaspoonMesh")
	if _straddle_bug:
		MeshBatcher.merge_into_single(_straddle_bug, [], "StraddleBugMesh")
	for ac in _aspen_crowns:
		MeshBatcher.merge_into_single(ac["node"], [], "AspenCrownMesh")

	# Exclude every dynamic/animated subtree from the static world material batch
	var dynamic_excludes: Array = []
	for n in [
		_tavern_roof, _store_roof, _bar_teaspoon_mesh, _danl_root,
		_nag_root, _cow_root, _rooster_root, _tomcat_root,
		_straddle_bug, _wagon_bug, _flume_splash, _rocking_chair, _dog_homage_note, _woods_thicket
	]:
		if n != null:
			dynamic_excludes.append(n)
	for b in _fence_birds:
		dynamic_excludes.append(b)
	for pf in _pond_frogs:
		dynamic_excludes.append(pf["node"])
	for ac in _aspen_crowns:
		dynamic_excludes.append(ac["node"])
	for ff in _fireflies:
		dynamic_excludes.append(ff["node"])
	for dm in _dust_motes:
		dynamic_excludes.append(dm["node"])

	MeshBatcher.merge_by_material(self, dynamic_excludes)

func update_for_player(player_pos: Vector3, camera_mode: int) -> void:
	var p2 := Vector2(player_pos.x, player_pos.z)
	var in_tavern := TAVERN_BOUNDS.has_point(p2)
	var in_store := STORE_BOUNDS.has_point(p2)
	if _tavern_roof:
		_tavern_roof.visible = not (camera_mode == 2 and in_tavern)
	if _store_roof:
		_store_roof.visible = not (camera_mode == 2 and in_store)

func get_zone_at(pos: Vector3) -> Dictionary:
	var p2 := Vector2(pos.x, pos.z)
	if TAVERN_BOUNDS.has_point(p2):
		return {"id": "tavern", "name": "Angel's Tavern — Bar-Room"}
	if STORE_BOUNDS.has_point(p2):
		return {"id": "general_store", "name": "Calaveras General Store & Assayer"}
	if Vector2(pos.x, pos.z).distance_to(Vector2(CABIN_CENTER.x, CABIN_CENTER.z + 2.0)) < 12.5:
		return {"id": "woods_cabin", "name": "Secluded Cabin in the Pines"}
	if Vector2(pos.x, pos.z).distance_to(Vector2(POND_CENTER.x, POND_CENTER.z)) < 14.5:
		return {"id": "frog_pond", "name": "The Frog Pond — Beneath the Pines & Aspens"}
	if pos.x >= 19.0 and pos.x <= 34.0 and pos.z >= -24.0 and pos.z <= -4.0:
		return {"id": "big_flume", "name": "The Big Flume & Angels Creek Claim"}
	if pos.z >= 10.0 and pos.x >= -28.0 and pos.x <= 18.0:
		return {"id": "corral_camp", "name": "Smiley's Corral & Parson Walker's Camp-Meeting"}
	return {"id": "main_street", "name": "Main Street — Angel's Camp, Calaveras County"}

func _process(delta: float) -> void:
	_time += delta

	# Animated flowing creek & shimmering pond water UVs!
	if _water_mat:
		_water_mat.uv1_offset.y = fmod(_time * 0.45, 1.0)
	if _pond_mat:
		_pond_mat.uv1_offset.x = sin(_time * 0.25) * 0.08
		_pond_mat.uv1_offset.y = cos(_time * 0.20) * 0.08

	if _bar_teaspoon_mesh:
		_bar_teaspoon_mesh.visible = not GameState.picked_bar_teaspoon
	if _dog_homage_note:
		_dog_homage_note.visible = (GameState.dog_homage_quest_state == "posted" or GameState.dog_homage_quest_state == "complete")
	var cabin_unlocked := (GameState.dog_homage_quest_state == "complete")
	if _woods_thicket:
		_woods_thicket.visible = not cabin_unlocked
	if _woods_blocker:
		var bcs := _woods_blocker.get_child(0) as CollisionShape3D
		if bcs:
			bcs.disabled = cabin_unlocked

	if _danl_root:
		var target_s := 1.22 if GameState.danl_fed_quail_shot else 0.88
		_danl_root.scale = _danl_root.scale.lerp(Vector3(target_s * 1.15, target_s * 0.92, target_s), clampf(delta * 5.0, 0.0, 1.0))

	if _stove_light:
		_stove_light.light_energy = 2.4 + sin(_time * 7.5) * 0.42

	# Chimney smoke rising lazily from Angel's Tavern stove!
	for cs in _chimney_smoke:
		var t := fmod(_time * 0.16 + float(cs["phase"]), 1.0)
		var n: MeshInstance3D = cs["node"]
		n.position = cs["base"] + Vector3(t * 2.2 + sin(_time + t * 5.0) * 0.35, t * 5.2, -t * 0.8)
		n.scale = Vector3.ONE * (0.75 + t * 1.9)

	for ac in _aspen_crowns:
		ac["node"].rotation.z = sin(_time * 1.9 + float(ac["phase"])) * 0.045

	for pf in _pond_frogs:
		var hop := maxf(0.0, sin(_time * 2.5 + float(pf["phase"]))) * 0.36
		pf["node"].position.y = float(pf["base_y"]) + hop

	for ff in _fireflies:
		var ph := float(ff["phase"])
		ff["node"].position = ff["base"] + Vector3(sin(_time * 0.9 + ph) * 1.3, sin(_time * 1.6 + ph) * 0.45, cos(_time * 0.8 + ph) * 1.3)

	for dm in _dust_motes:
		var ph := float(dm["phase"])
		dm["node"].position = dm["base"] + Vector3(sin(_time * 0.4 + ph) * 1.4, sin(_time * 0.7 + ph) * 0.35, cos(_time * 0.35 + ph) * 1.4)

	if _flume_splash:
		var s := 1.0 + sin(_time * 11.0) * 0.14
		_flume_splash.scale = Vector3(s, 1.0, s)

	if _rocking_chair:
		_rocking_chair.rotation.x = sin(_time * 1.65) * 0.065

	if _nag_root and _nag_puff:
		_nag_root.position.x = -18.5 + sin(_time * 0.45) * 1.4
		if _nag_tail:
			_nag_tail.rotation.y = sin(_time * 2.6) * 0.35
		if _nag_head:
			_nag_head.rotation.z = sin(_time * 1.5) * 0.08
		var cycle := fmod(_time, 4.0)
		if cycle < 0.7:
			var t := cycle / 0.7
			_nag_puff.visible = true
			_nag_puff.position = Vector3(1.05 + t * 0.65, 0.48 + t * 0.30, 0)
			_nag_puff.scale = Vector3.ONE * (0.45 + t * 1.0)
		else:
			_nag_puff.visible = false

	# Animate Smiley's yeller one-eyed cow, rooster, tom-cat, fence birds & straddle-bug!
	if _cow_head:
		_cow_head.rotation.z = sin(_time * 1.1) * 0.10
	if _cow_stump:
		_cow_stump.rotation.y = sin(_time * 5.2) * 0.42 # Banana stump swatting flies!
	if _rooster_root:
		_rooster_root.position.x = -9.8 + sin(_time * 0.9) * 1.1
		_rooster_root.rotation.y = 0.0 if cos(_time * 0.9) >= 0.0 else PI
		_rooster_root.position.y = absf(sin(_time * 7.0)) * 0.05
	if _tomcat_root:
		_tomcat_root.rotation.y = 0.25 + sin(_time * 0.8) * 0.22
	for bi in range(_fence_birds.size()):
		var b: Node3D = _fence_birds[bi]
		b.position.y = 1.18 + maxf(0.0, sin(_time * 3.2 + float(bi) * 2.1)) * 0.14
	if _straddle_bug:
		_straddle_bug.visible = (GameState.bug_quest_state == "returned")
		if _straddle_bug.visible:
			_straddle_bug.position.z = 8.5 + fmod(_time * 0.45, 11.0)
			_straddle_bug.position.x = -1.4 + sin(_time * 3.5) * 0.18
	if _wagon_bug:
		_wagon_bug.visible = (GameState.bug_quest_state == "lost")
		if _wagon_bug.visible:
			var breath := 1.0 + sin(_time * 2.2) * 0.07
			_wagon_bug.scale = Vector3(breath, 1.0 / breath, breath)
