extends Node3D
class_name CampWorld3D

const TAVERN_BOUNDS := Rect2(-26.0, -22.0, 18.0, 18.0) # x, z, w, d
const STORE_BOUNDS := Rect2(4.0, -21.0, 16.0, 17.0)
const POND_CENTER := Vector3(47.0, 0.0, -16.0)

var lattice_box_pos: Vector3 = Vector3(-3.2, 0.0, -1.8)
var bar_teaspoon_pos: Vector3 = Vector3(-13.4, 1.05, -18.5)

var _mats: Dictionary = {}
var _tavern_roof: Node3D
var _store_roof: Node3D
var _bar_teaspoon_mesh: Node3D
var _danl_mesh: MeshInstance3D
var _nag_root: Node3D
var _nag_puff: MeshInstance3D
var _flume_splash: MeshInstance3D
var _pond_frogs: Array = []
var _aspen_crowns: Array = []
var _stove_light: OmniLight3D
var _fireflies: Array = []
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
	_build_main_street_props()
	_build_perimeter_trees()
	_build_world_bounds()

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
	_mat("earth", Color(0.54, 0.41, 0.27), 0.95)
	_mat("road", Color(0.65, 0.51, 0.34), 0.95)
	_mat("grass", Color(0.32, 0.44, 0.25), 0.92)
	_mat("grove_grass", Color(0.24, 0.38, 0.22), 0.92)
	_mat("wood", Color(0.45, 0.31, 0.19), 0.88)
	_mat("wood_dark", Color(0.28, 0.18, 0.10), 0.88)
	_mat("wood_light", Color(0.58, 0.43, 0.27), 0.86)
	_mat("roof", Color(0.26, 0.17, 0.11), 0.92)
	_mat("tavern_wall", Color(0.42, 0.28, 0.17), 0.90)
	_mat("store_wall", Color(0.48, 0.36, 0.24), 0.90)
	_mat("water", Color(0.14, 0.42, 0.50), 0.18, 0.15, Color(0.05, 0.16, 0.20), 0.25, 0.90)
	_mat("pond_water", Color(0.12, 0.40, 0.43), 0.15, 0.18, Color(0.04, 0.15, 0.16), 0.25, 0.90)
	_mat("iron", Color(0.16, 0.16, 0.18), 0.55, 0.45)
	_mat("ember", Color(1.0, 0.42, 0.08), 0.4, 0.0, Color(1.0, 0.42, 0.08), 2.5)
	_mat("lantern", Color(1.0, 0.88, 0.52), 0.2, 0.0, Color(1.0, 0.78, 0.32), 2.4)
	_mat("canvas", Color(0.89, 0.84, 0.74), 0.90)
	_mat("pine_trunk", Color(0.32, 0.20, 0.12), 0.94)
	_mat("pine_leaf", Color(0.11, 0.29, 0.16), 0.90)
	_mat("aspen_trunk", Color(0.86, 0.84, 0.78), 0.85)
	_mat("aspen_gold", Color(0.80, 0.74, 0.24), 0.85)
	_mat("aspen_sage", Color(0.48, 0.60, 0.24), 0.85)
	_mat("frog", Color(0.24, 0.58, 0.22), 0.65)
	_mat("lily", Color(0.20, 0.52, 0.24), 0.75)
	_mat("blossom", Color(0.98, 0.84, 0.88), 0.70)
	_mat("felt", Color(0.18, 0.40, 0.22), 0.90)
	_mat("brass", Color(0.84, 0.68, 0.26), 0.35, 0.75)
	_mat("silver", Color(0.86, 0.88, 0.92), 0.25, 0.85)
	_mat("horse", Color(0.46, 0.27, 0.15), 0.85)
	_mat("hill", Color(0.40, 0.36, 0.24), 0.96)
	_mat("paper", Color(0.93, 0.88, 0.76), 0.88)

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.32, 0.52, 0.76)
	sky_mat.sky_horizon_color = Color(0.90, 0.74, 0.52)
	sky_mat.ground_bottom_color = Color(0.34, 0.26, 0.17)
	sky_mat.ground_horizon_color = Color(0.76, 0.61, 0.42)
	sky_mat.sun_angle_max = 35.0
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.62
	env.fog_enabled = true
	env.fog_light_color = Color(0.86, 0.73, 0.55)
	env.fog_density = 0.0065
	we.environment = env
	add_child(we)

	# Warm late-afternoon Sierra Gold-Rush Sun
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.92, 0.76)
	sun.light_energy = 1.28
	sun.rotation_degrees = Vector3(-38.0, 32.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, with_collision: bool = false, rot_y: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	if with_collision:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

func _add_cyl(parent: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, mat: Material, with_collision: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if with_collision:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = maxf(r_top, r_bot)
		shape.height = h
		cs.shape = shape
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

func _add_sign(parent: Node3D, text: String, pos: Vector3, rot_y: float = 0.0, pixel_size: float = 0.012, col: Color = Color(0.98, 0.90, 0.68)) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.position = pos
	lbl.rotation.y = rot_y
	lbl.pixel_size = pixel_size
	lbl.font_size = 38
	lbl.modulate = col
	lbl.outline_modulate = Color(0.10, 0.06, 0.03)
	lbl.outline_size = 8
	parent.add_child(lbl)
	return lbl

func _add_lantern(parent: Node3D, pos: Vector3, add_light: bool = false, light_range: float = 11.0) -> void:
	_add_box(parent, Vector3(0.24, 0.34, 0.24), pos, _mats["lantern"], false)
	_add_box(parent, Vector3(0.32, 0.06, 0.32), pos + Vector3(0, 0.19, 0), _mats["iron"], false)
	_add_box(parent, Vector3(0.30, 0.06, 0.30), pos + Vector3(0, -0.19, 0), _mats["iron"], false)
	if add_light:
		var ol := OmniLight3D.new()
		ol.position = pos
		ol.light_color = Color(1.0, 0.74, 0.36)
		ol.light_energy = 1.65
		ol.omni_range = light_range
		parent.add_child(ol)

func _build_ground_and_roads() -> void:
	# Base terrain ground plane with collision
	_add_box(self, Vector3(170.0, 0.4, 130.0), Vector3(10.0, -0.2, 0.0), _mats["earth"], true)

	# Dusty Main Street road surface
	_add_box(self, Vector3(88.0, 0.04, 7.6), Vector3(-2.0, 0.02, 2.2), _mats["road"])
	# Trail south to Corral & Camp-Meeting
	_add_box(self, Vector3(5.0, 0.04, 15.0), Vector3(-2.0, 0.02, 13.0), _mats["road"])
	# Trail north-east from bridge to the Frog Pond under pines & aspens
	_add_box(self, Vector3(3.6, 0.04, 17.0), Vector3(38.5, 0.02, -5.5), _mats["road"], false, -0.42)
	# Trail north to Big Flume
	_add_box(self, Vector3(3.6, 0.04, 14.0), Vector3(23.0, 0.02, -9.0), _mats["road"])

	# Wooden boardwalks along Main Street
	_add_box(self, Vector3(50.0, 0.12, 2.4), Vector3(-2.0, 0.06, -2.8), _mats["wood"])
	_add_box(self, Vector3(44.0, 0.12, 2.0), Vector3(-6.0, 0.06, 7.0), _mats["wood"])

	# Grass meadows (Corral/Camp & shaded Frog Pond grove)
	_add_cyl(self, 16.0, 16.5, 0.06, Vector3(-16.0, 0.02, 19.0), _mats["grass"])
	_add_cyl(self, 15.0, 15.5, 0.06, Vector3(9.0, 0.02, 18.0), _mats["grass"])
	_add_cyl(self, 18.0, 18.5, 0.06, POND_CENTER + Vector3(0, 0.03, 0), _mats["grove_grass"])

func _build_distant_hills() -> void:
	# Soft Sierra foothills encircling Angel's Camp
	var hill_specs := [
		[Vector3(-68, 7, -45), 24.0, 26.0],
		[Vector3(-24, 9, -56), 28.0, 30.0],
		[Vector3(24, 10, -58), 32.0, 28.0],
		[Vector3(74, 8, -40), 26.0, 26.0],
		[Vector3(82, 7, 6), 24.0, 22.0],
		[Vector3(68, 8, 46), 28.0, 26.0],
		[Vector3(12, 9, 58), 32.0, 26.0],
		[Vector3(-42, 8, 54), 28.0, 26.0],
		[Vector3(-72, 7, 10), 24.0, 24.0]
	]
	for hs in hill_specs:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = float(hs[1])
		sm.height = float(hs[2])
		sm.radial_segments = 14
		sm.rings = 8
		mi.mesh = sm
		mi.material_override = _mats["hill"]
		mi.position = hs[0]
		add_child(mi)

func _build_creek_and_bridge() -> void:
	# Angels Creek water channel running north-south at x = 28.5
	_add_box(self, Vector3(4.8, 0.14, 110.0), Vector3(28.5, 0.04, 0.0), _mats["water"])
	# Colliders preventing walking into deep creek (leaving bridge open at z = -1.5..6.0!)
	_add_box(self, Vector3(4.4, 2.0, 42.0), Vector3(28.5, 1.0, -22.8), _mats["water"], true).visible = false
	_add_box(self, Vector3(4.4, 2.0, 42.0), Vector3(28.5, 1.0, 27.2), _mats["water"], true).visible = false

	# Sturdy wooden footbridge spanning Angels Creek (flush over terrain so walking is effortless)
	_add_box(self, Vector3(7.2, 0.12, 6.8), Vector3(28.5, 0.06, 2.2), _mats["wood_dark"], false)
	# Bridge railings & lantern posts
	_add_box(self, Vector3(6.8, 0.9, 0.18), Vector3(28.5, 0.65, -1.1), _mats["wood"], true)
	_add_box(self, Vector3(6.8, 0.9, 0.18), Vector3(28.5, 0.65, 5.5), _mats["wood"], true)
	for px in [25.3, 31.7]:
		_add_box(self, Vector3(0.24, 2.2, 0.24), Vector3(px, 1.1, -1.1), _mats["wood_dark"])
		_add_lantern(self, Vector3(px, 2.2, -1.1), px == 25.3, 12.0)

func _build_big_flume() -> void:
	var root := Node3D.new()
	root.name = "BigFlume"
	add_child(root)
	# Elevated unfinished wooden water flume spanning Angels Creek (cited in the story!)
	var fy := 4.4
	_add_box(root, Vector3(13.0, 0.24, 1.4), Vector3(26.0, fy, -16.5), _mats["wood"])
	_add_box(root, Vector3(13.0, 0.6, 0.14), Vector3(26.0, fy + 0.32, -17.15), _mats["wood_dark"])
	_add_box(root, Vector3(13.0, 0.6, 0.14), Vector3(26.0, fy + 0.32, -15.85), _mats["wood_dark"])
	_add_box(root, Vector3(12.6, 0.25, 1.05), Vector3(25.9, fy + 0.22, -16.5), _mats["water"])
	# Trestle legs
	for lx in [20.5, 24.5, 28.5, 31.8]:
		_add_box(root, Vector3(0.32, fy, 0.32), Vector3(lx, fy * 0.5, -17.0), _mats["wood_dark"], true)
		_add_box(root, Vector3(0.32, fy, 0.32), Vector3(lx, fy * 0.5, -16.0), _mats["wood_dark"], true)
	# Waterfall splash pouring off the unfinished end!
	_flume_splash = _add_cyl(root, 0.35, 0.65, fy, Vector3(32.8, fy * 0.5, -16.5), _mats["water"])
	# Sluice box on creek bank
	_add_box(root, Vector3(3.0, 0.55, 0.9), Vector3(24.6, 0.35, -11.5), _mats["wood"], true)
	_add_box(root, Vector3(2.8, 0.15, 0.65), Vector3(24.6, 0.58, -11.5), _mats["water"])
	_add_sign(root, "THE BIG FLUME (UNFINISHED)", Vector3(26.0, fy + 1.35, -15.6), 0.0, 0.011)

func _build_tavern() -> void:
	var t := Node3D.new()
	t.name = "AngelsTavern"
	add_child(t)
	var h := 4.8

	# Floor
	_add_box(t, Vector3(18.0, 0.14, 18.0), Vector3(-17.0, 0.07, -13.0), _mats["wood_dark"])

	# Walls (south doorway open from x = -19.2 to -14.8!)
	_add_box(t, Vector3(18.0, h, 0.4), Vector3(-17.0, h * 0.5, -22.0), _mats["tavern_wall"], true) # North
	_add_box(t, Vector3(0.4, h, 18.0), Vector3(-26.0, h * 0.5, -13.0), _mats["tavern_wall"], true) # West
	_add_box(t, Vector3(0.4, h, 18.0), Vector3(-8.0, h * 0.5, -13.0), _mats["tavern_wall"], true)  # East
	_add_box(t, Vector3(6.8, h, 0.4), Vector3(-22.6, h * 0.5, -4.0), _mats["tavern_wall"], true)   # South-West
	_add_box(t, Vector3(6.8, h, 0.4), Vector3(-11.4, h * 0.5, -4.0), _mats["tavern_wall"], true)   # South-East
	_add_box(t, Vector3(4.8, 1.4, 0.4), Vector3(-17.0, h - 0.7, -4.0), _mats["tavern_wall"], false) # Door header

	# Classic Gold-Rush Western false-front facade & sign!
	_add_box(t, Vector3(18.4, 2.2, 0.45), Vector3(-17.0, h + 1.1, -3.9), _mats["wood_dark"])
	_add_sign(t, "ANGEL'S TAVERN  •  EST. 1849", Vector3(-17.0, h + 1.1, -3.55), 0.0, 0.015)

	# Half-height decorative swinging batwing doors (non-colliding so you walk smoothly right through!)
	_add_box(t, Vector3(1.5, 1.35, 0.10), Vector3(-18.2, 1.35, -4.0), _mats["wood_light"], false, 0.28)
	_add_box(t, Vector3(1.5, 1.35, 0.10), Vector3(-15.8, 1.35, -4.0), _mats["wood_light"], false, -0.28)

	# Porch lanterns flanking the door
	_add_lantern(t, Vector3(-19.5, 3.1, -3.4), true, 12.0)
	_add_lantern(t, Vector3(-14.5, 3.1, -3.4), false)

	# Roof & timber beams (hidden automatically ONLY when in Overview mode inside Tavern!)
	_tavern_roof = Node3D.new()
	_add_box(_tavern_roof, Vector3(18.8, 0.35, 18.8), Vector3(-17.0, h + 0.18, -13.0), _mats["roof"])
	t.add_child(_tavern_roof)

	# ---- TAVERN INTERIOR ----
	# Mahogany Bar Counter & back-bar bottles
	_add_box(t, Vector3(11.0, 1.05, 1.1), Vector3(-18.5, 0.55, -18.5), _mats["wood_dark"], true)
	_add_box(t, Vector3(11.2, 0.10, 1.3), Vector3(-18.5, 1.10, -18.5), _mats["wood_light"])
	_add_box(t, Vector3(9.5, 2.2, 0.45), Vector3(-18.5, 1.15, -21.5), _mats["wood_dark"])
	for bx in [-22.0, -20.8, -19.6, -18.4, -17.2, -16.0, -14.8]:
		_add_cyl(t, 0.09, 0.10, 0.42, Vector3(bx, 1.75, -21.3), _mats["brass"] if int(abs(bx)) % 2 == 0 else _mats["frog"])
	# Bar stools
	for sx in [-22.2, -20.2, -18.2, -16.2, -14.2]:
		_add_cyl(t, 0.28, 0.28, 0.68, Vector3(sx, 0.35, -17.2), _mats["wood"])

	# Subtle Tin Teaspoon resting on the right end of the bar counter!
	_bar_teaspoon_mesh = Node3D.new()
	_bar_teaspoon_mesh.position = bar_teaspoon_pos
	_add_box(_bar_teaspoon_mesh, Vector3(0.28, 0.03, 0.05), Vector3(-0.06, 0.12, 0.0), _mats["silver"])
	_add_cyl(_bar_teaspoon_mesh, 0.06, 0.05, 0.03, Vector3(0.11, 0.12, 0.0), _mats["silver"])
	t.add_child(_bar_teaspoon_mesh)

	# Cast-Iron Bar-Room Stove (glowing warmly beside Simon Wheeler!)
	var stove_p := Vector3(-22.2, 0.0, -11.0)
	_add_cyl(t, 0.65, 0.72, 1.55, stove_p + Vector3(0, 0.8, 0), _mats["iron"], true)
	_add_cyl(t, 0.18, 0.18, 3.2, stove_p + Vector3(0, 3.1, 0), _mats["iron"]) # Stovepipe up to rafters
	_add_box(t, Vector3(0.45, 0.35, 0.14), stove_p + Vector3(0.62, 0.72, 0.0), _mats["ember"])
	_stove_light = OmniLight3D.new()
	_stove_light.position = stove_p + Vector3(1.0, 1.4, 0.0)
	_stove_light.light_color = Color(1.0, 0.52, 0.18)
	_stove_light.light_energy = 2.4
	_stove_light.omni_range = 14.0
	t.add_child(_stove_light)

	# Warm overhead interior tavern lamp
	_add_lantern(t, Vector3(-16.5, 3.9, -12.5), true, 16.0)

	# Poker Table & chairs
	_add_box(t, Vector3(2.6, 0.85, 1.8), Vector3(-14.0, 0.45, -10.5), _mats["wood_dark"], true)
	_add_box(t, Vector3(2.4, 0.06, 1.6), Vector3(-14.0, 0.90, -10.5), _mats["felt"])

	# Dim Corner Booth for the Stranger in White (Mark Twain Easter Egg!)
	_add_box(t, Vector3(3.4, 1.35, 0.25), Vector3(-10.0, 0.70, -15.8), _mats["wood_dark"], true) # Booth divider
	_add_box(t, Vector3(1.8, 0.82, 1.2), Vector3(-10.2, 0.44, -17.2), _mats["wood"], true) # Corner table
	_add_box(t, Vector3(0.42, 0.04, 0.56), Vector3(-10.5, 0.88, -17.2), _mats["paper"]) # Twain's notebook!
	_add_lantern(t, Vector3(-9.0, 2.8, -18.5), true, 7.5) # Soft cozy spotlight on corner booth

func _build_general_store() -> void:
	var s := Node3D.new()
	s.name = "GeneralStore"
	add_child(s)
	var h := 4.6

	_add_box(s, Vector3(16.0, 0.14, 17.0), Vector3(12.0, 0.07, -12.5), _mats["wood"])
	# Walls (south door open x = 10..14!)
	_add_box(s, Vector3(16.0, h, 0.4), Vector3(12.0, h * 0.5, -21.0), _mats["store_wall"], true) # North
	_add_box(s, Vector3(0.4, h, 17.0), Vector3(4.0, h * 0.5, -12.5), _mats["store_wall"], true)  # West
	_add_box(s, Vector3(0.4, h, 17.0), Vector3(20.0, h * 0.5, -12.5), _mats["store_wall"], true) # East
	_add_box(s, Vector3(6.0, h, 0.4), Vector3(7.0, h * 0.5, -4.0), _mats["store_wall"], true)    # South-West
	_add_box(s, Vector3(6.0, h, 0.4), Vector3(17.0, h * 0.5, -4.0), _mats["store_wall"], true)   # South-East
	_add_box(s, Vector3(4.2, 1.3, 0.4), Vector3(12.0, h - 0.65, -4.0), _mats["store_wall"])

	# False-front facade & sign
	_add_box(s, Vector3(16.4, 2.0, 0.45), Vector3(12.0, h + 1.0, -3.9), _mats["wood_dark"])
	_add_sign(s, "CALAVERAS GENERAL STORE & ASSAYER", Vector3(12.0, h + 1.0, -3.55), 0.0, 0.013)
	_add_lantern(s, Vector3(9.6, 3.0, -3.4), true, 11.0)
	_add_lantern(s, Vector3(14.4, 3.0, -3.4), false)

	_store_roof = Node3D.new()
	_add_box(_store_roof, Vector3(16.8, 0.35, 17.8), Vector3(12.0, h + 0.18, -12.5), _mats["roof"])
	s.add_child(_store_roof)

	# Store interior counter, brass assay scale, stocked shelves & cracker barrels
	_add_box(s, Vector3(11.0, 1.0, 1.1), Vector3(12.0, 0.52, -16.0), _mats["wood_dark"], true)
	_add_cyl(s, 0.22, 0.25, 0.38, Vector3(8.5, 1.22, -16.0), _mats["brass"]) # Brass assay scale
	# Ordinary store supplies along shelves
	_add_box(s, Vector3(13.0, 2.4, 0.6), Vector3(12.0, 1.25, -20.4), _mats["wood_dark"], true)
	for gx in [7.2, 9.2, 11.2, 13.2, 15.2, 17.0]:
		_add_box(s, Vector3(0.7, 0.45, 0.4), Vector3(gx, 1.65, -20.2), _mats["canvas"] if int(gx) % 2 == 0 else _mats["wood_light"])
	_add_cyl(s, 0.55, 0.60, 1.0, Vector3(6.2, 0.55, -8.5), _mats["wood_dark"], true) # Cracker barrel
	_add_cyl(s, 0.55, 0.60, 0.9, Vector3(17.5, 0.50, -9.0), _mats["canvas"], true) # Cornmeal sack
	_add_lantern(s, Vector3(12.0, 3.7, -12.5), true, 16.0)

func _build_corral_and_camp() -> void:
	# ---- SMILEY'S CORRAL ----
	var c := Node3D.new()
	c.name = "Corral"
	add_child(c)
	# Split-rail fence (x = -26..-8, z = 12..26)
	for rail_y in [0.55, 1.10]:
		_add_box(c, Vector3(18.0, 0.14, 0.14), Vector3(-17.0, rail_y, 12.0), _mats["wood"], rail_y == 1.10)
		_add_box(c, Vector3(18.0, 0.14, 0.14), Vector3(-17.0, rail_y, 26.0), _mats["wood"], rail_y == 1.10)
		_add_box(c, Vector3(0.14, 0.14, 14.0), Vector3(-26.0, rail_y, 19.0), _mats["wood"], rail_y == 1.10)
		_add_box(c, Vector3(0.14, 0.14, 14.0), Vector3(-8.0, rail_y, 19.0), _mats["wood"], rail_y == 1.10)
	for px in [-26.0, -21.5, -17.0, -12.5, -8.0]:
		_add_box(c, Vector3(0.24, 1.45, 0.24), Vector3(px, 0.72, 12.0), _mats["wood_dark"])
		_add_box(c, Vector3(0.24, 1.45, 0.24), Vector3(px, 0.72, 26.0), _mats["wood_dark"])

	# Fifteen-Minute Nag (animated wheezing mare inside corral!)
	_nag_root = Node3D.new()
	_nag_root.position = Vector3(-17.0, 0.0, 18.5)
	c.add_child(_nag_root)
	_add_box(_nag_root, Vector3(2.1, 0.95, 0.85), Vector3(0, 1.35, 0), _mats["horse"]) # Body
	_add_box(_nag_root, Vector3(0.65, 0.55, 0.55), Vector3(1.35, 1.95, 0), _mats["horse"]) # Head
	_add_box(_nag_root, Vector3(0.38, 0.85, 0.42), Vector3(0.95, 1.72, 0), _mats["horse"], false, 0.0) # Neck
	for lx in [-0.75, 0.75]:
		for lz in [-0.28, 0.28]:
			_add_box(_nag_root, Vector3(0.20, 0.95, 0.20), Vector3(lx, 0.48, lz), _mats["wood_dark"])
	_nag_puff = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.22
	sm.height = 0.44
	_nag_puff.mesh = sm
	_nag_puff.material_override = _mat("puff", Color(0.94, 0.92, 0.88), 0.9, 0.0, Color.BLACK, 0.0, 0.55)
	_nag_puff.position = Vector3(1.85, 1.9, 0)
	_nag_root.add_child(_nag_puff)
	_add_sign(_nag_root, "The Fifteen-Minute Nag", Vector3(0, 2.7, 0), 0.0, 0.008)

	# Andrew Jackson's doghouse & wooden memorial cross beside corral
	var aj := Vector3(-5.5, 0.0, 23.0)
	_add_box(c, Vector3(1.4, 1.1, 1.6), aj + Vector3(0, 0.55, 0), _mats["wood"], true)
	_add_box(c, Vector3(0.18, 1.3, 0.14), aj + Vector3(1.5, 0.65, 0), _mats["wood_light"])
	_add_box(c, Vector3(0.85, 0.16, 0.14), aj + Vector3(1.5, 0.95, 0), _mats["wood_light"])
	_add_sign(c, "Andrew Jackson", aj + Vector3(1.5, 1.55, 0), 0.0, 0.007)

	# ---- PARSON WALKER'S CAMP-MEETING TENT ----
	var camp := Node3D.new()
	camp.name = "CampMeeting"
	add_child(camp)
	# Canvas canopy roof supported by timber poles (walkable right inside!)
	_add_box(camp, Vector3(13.0, 0.25, 9.5), Vector3(9.0, 3.8, 18.0), _mats["canvas"])
	for cx in [2.8, 9.0, 15.2]:
		for cz in [13.5, 22.5]:
			_add_box(camp, Vector3(0.24, 3.8, 0.24), Vector3(cx, 1.9, cz), _mats["wood_dark"], true)
	_add_lantern(camp, Vector3(9.0, 3.4, 15.0), true, 12.0)
	# Wooden benches/pews
	for bz in [15.5, 17.5, 19.8]:
		_add_box(camp, Vector3(3.6, 0.48, 0.55), Vector3(6.2, 0.25, bz), _mats["wood"], true)
		_add_box(camp, Vector3(3.6, 0.48, 0.55), Vector3(11.8, 0.25, bz), _mats["wood"], true)
	_add_sign(camp, "PARSON WALKER'S CAMP-MEETING", Vector3(9.0, 4.45, 13.3), 0.0, 0.011)

func _build_frog_pond_grove() -> void:
	var grove := Node3D.new()
	grove.name = "FrogPondGrove"
	add_child(grove)

	# Tranquil emerald Frog Pond + center water collider (walk right up to the lush banks!)
	_add_cyl(grove, 8.2, 8.6, 0.14, POND_CENTER + Vector3(0, 0.07, 0), _mats["pond_water"])
	_add_cyl(grove, 6.4, 6.4, 2.0, POND_CENTER + Vector3(0, 1.0, 0), _mats["pond_water"], true).visible = false

	# Floating Lily Pads, Blossoms & Hopping Pond Frogs!
	var pad_offsets := [
		Vector3(-3.2, 0.16, -2.0), Vector3(2.8, 0.16, -2.5), Vector3(1.5, 0.16, 3.1),
		Vector3(-3.8, 0.16, 2.4), Vector3(4.2, 0.16, 0.5), Vector3(-0.6, 0.16, -4.0)
	]
	for i in range(pad_offsets.size()):
		var p: Vector3 = POND_CENTER + pad_offsets[i]
		_add_cyl(grove, 0.85, 0.85, 0.06, p, _mats["lily"])
		if i % 2 == 0:
			_add_cyl(grove, 0.22, 0.18, 0.14, p + Vector3(0.25, 0.08, -0.15), _mats["blossom"])
		if i < 4:
			var frog := MeshInstance3D.new()
			var fm := SphereMesh.new()
			fm.radius = 0.28
			fm.height = 0.40
			frog.mesh = fm
			frog.material_override = _mats["frog"]
			frog.position = p + Vector3(0, 0.22, 0)
			grove.add_child(frog)
			_pond_frogs.append({"node": frog, "base_y": p.y + 0.22, "phase": float(i) * 1.7})

	# Cattails along the marshy rim
	for ang_i in range(14):
		var a := float(ang_i) * (TAU / 14.0) + 0.2
		var rp := POND_CENTER + Vector3(cos(a) * 8.4, 0.0, sin(a) * 8.4)
		_add_cyl(grove, 0.04, 0.05, 1.4, rp + Vector3(0, 0.7, 0), _mats["lily"])
		_add_cyl(grove, 0.09, 0.09, 0.35, rp + Vector3(0, 1.25, 0), _mats["wood_dark"])

	# Towering Sierra Ponderosa Pines shading the Frog Pond!
	var pine_spots := [
		Vector3(37.5, 0, -24.5), Vector3(43.5, 0, -27.0), Vector3(51.5, 0, -26.0),
		Vector3(57.5, 0, -21.0), Vector3(58.0, 0, -11.5), Vector3(52.5, 0, -6.0),
		Vector3(38.0, 0, -8.5)
	]
	for pp in pine_spots:
		_spawn_pine(grove, pp, 1.15)

	# Shimmering Golden & Sage Quaking Aspens framing the Frog Pond!
	var aspen_spots := [
		Vector3(39.5, 0, -20.5), Vector3(47.0, 0, -25.5), Vector3(54.5, 0, -18.5),
		Vector3(55.5, 0, -10.5), Vector3(45.5, 0, -6.5), Vector3(39.8, 0, -12.0)
	]
	for ap in aspen_spots:
		_spawn_aspen(grove, ap)

	# Soft wooden resting bench overlooking the shaded Frog Pond
	_add_box(grove, Vector3(2.2, 0.45, 0.65), Vector3(38.8, 0.25, -14.8), _mats["wood"], true, 0.35)

	# Gentle glowing pond fireflies
	for fi in range(10):
		var ff := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.09
		sm.height = 0.18
		ff.mesh = sm
		ff.material_override = _mats["lantern"]
		var base := POND_CENTER + Vector3(cos(fi * 0.8) * 7.0, 1.5 + float(fi % 3) * 0.5, sin(fi * 0.8) * 7.0)
		ff.position = base
		grove.add_child(ff)
		_fireflies.append({"node": ff, "base": base, "phase": float(fi) * 1.1})

func _spawn_pine(parent: Node3D, pos: Vector3, scale_f: float = 1.0) -> void:
	var tr := Node3D.new()
	tr.position = pos
	tr.scale = Vector3.ONE * scale_f
	parent.add_child(tr)
	_add_cyl(tr, 0.32, 0.46, 3.8, Vector3(0, 1.9, 0), _mats["pine_trunk"], true)
	_add_cyl(tr, 0.15, 2.5, 3.6, Vector3(0, 4.4, 0), _mats["pine_leaf"])
	_add_cyl(tr, 0.12, 2.0, 3.1, Vector3(0, 6.4, 0), _mats["pine_leaf"])
	_add_cyl(tr, 0.05, 1.4, 2.4, Vector3(0, 8.1, 0), _mats["pine_leaf"])

func _spawn_aspen(parent: Node3D, pos: Vector3) -> void:
	var tr := Node3D.new()
	tr.position = pos
	parent.add_child(tr)
	# Pale birch-white aspen trunk
	_add_cyl(tr, 0.20, 0.28, 4.2, Vector3(0, 2.1, 0), _mats["aspen_trunk"], true)
	var crown := Node3D.new()
	crown.position = Vector3(0, 4.8, 0)
	tr.add_child(crown)
	var offsets := [
		[Vector3(0, 0.8, 0), 1.8, "aspen_gold"],
		[Vector3(-1.1, -0.1, 0.6), 1.4, "aspen_sage"],
		[Vector3(1.1, 0.1, -0.5), 1.5, "aspen_gold"],
		[Vector3(0.2, 1.8, 0.2), 1.2, "aspen_gold"]
	]
	for o in offsets:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = float(o[1])
		sm.height = float(o[1]) * 1.7
		sm.radial_segments = 10
		sm.rings = 6
		mi.mesh = sm
		mi.material_override = _mats[String(o[2])]
		mi.position = o[0]
		crown.add_child(mi)
	_aspen_crowns.append({"node": crown, "phase": pos.x * 0.2 + pos.z * 0.1})

func _build_main_street_props() -> void:
	# Town Notice Board between Tavern & General Store
	var nb := Vector3(-1.5, 0.0, -3.7)
	_add_box(self, Vector3(0.22, 2.4, 0.22), nb + Vector3(-1.0, 1.2, 0), _mats["wood_dark"], true)
	_add_box(self, Vector3(0.22, 2.4, 0.22), nb + Vector3(1.0, 1.2, 0), _mats["wood_dark"], true)
	_add_box(self, Vector3(2.3, 1.35, 0.16), nb + Vector3(0, 1.65, 0), _mats["wood"])
	_add_box(self, Vector3(0.62, 0.78, 0.05), nb + Vector3(-0.5, 1.7, 0.10), _mats["paper"])
	_add_box(self, Vector3(0.62, 0.65, 0.05), nb + Vector3(0.45, 1.65, 0.10), _mats["paper"])
	_add_sign(self, "TOWN NOTICES", nb + Vector3(0, 2.55, 0.12), 0.0, 0.008)

	# Wooden Crate + Jim Smiley's Little Lattice Box (with Dan'l Webster inside!)
	_add_box(self, Vector3(1.15, 0.85, 1.15), lattice_box_pos + Vector3(0, 0.45, 0), _mats["wood"], true)
	var box_base := lattice_box_pos + Vector3(0, 1.12, 0)
	_add_box(self, Vector3(0.76, 0.08, 0.62), box_base + Vector3(0, -0.22, 0), _mats["wood_light"])
	_add_box(self, Vector3(0.76, 0.08, 0.62), box_base + Vector3(0, 0.24, 0), _mats["wood_light"])
	# Lattice slats so you can peek right inside at Dan'l Webster!
	for sx in [-0.34, -0.17, 0.0, 0.17, 0.34]:
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(sx, 0, 0.28), _mats["wood_dark"])
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(sx, 0, -0.28), _mats["wood_dark"])
	for sz in [-0.24, 0.0, 0.24]:
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(-0.34, 0, sz), _mats["wood_dark"])
		_add_box(self, Vector3(0.05, 0.48, 0.05), box_base + Vector3(0.34, 0, sz), _mats["wood_dark"])

	_danl_mesh = MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.18
	dm.height = 0.26
	_danl_mesh.mesh = dm
	_danl_mesh.material_override = _mats["frog"]
	_danl_mesh.position = box_base + Vector3(0, -0.05, 0)
	add_child(_danl_mesh)

	# Hitching posts & barrels along Main Street
	for hx in [-23.0, -11.0, 6.5, 17.5]:
		_add_box(self, Vector3(2.8, 0.14, 0.14), Vector3(hx, 1.0, -1.3), _mats["wood_dark"], true)
		_add_box(self, Vector3(0.16, 1.05, 0.16), Vector3(hx - 1.3, 0.52, -1.3), _mats["wood_dark"])
		_add_box(self, Vector3(0.16, 1.05, 0.16), Vector3(hx + 1.3, 0.52, -1.3), _mats["wood_dark"])
	for bp in [Vector3(-25.2, 0.5, -2.5), Vector3(-7.4, 0.5, -2.5), Vector3(4.5, 0.5, -2.5), Vector3(19.6, 0.5, -2.5)]:
		_add_cyl(self, 0.46, 0.50, 1.0, bp, _mats["wood_dark"], true)

func _build_perimeter_trees() -> void:
	var perimeter := [
		Vector3(-34, 0, -20), Vector3(-36, 0, -6), Vector3(-34, 0, 14), Vector3(-32, 0, 28),
		Vector3(-2, 0, -27), Vector3(16, 0, -27), Vector3(20, 0, 18), Vector3(22, 0, 28),
		Vector3(38, 0, 12), Vector3(48, 0, 10), Vector3(54, 0, 20)
	]
	for pt in perimeter:
		_spawn_pine(self, pt, 1.05)

func _build_world_bounds() -> void:
	# Invisible outer walls so players stay inside Angel's Camp valley
	_add_box(self, Vector3(120.0, 6.0, 1.0), Vector3(10.0, 3.0, -34.0), _mats["earth"], true).visible = false
	_add_box(self, Vector3(120.0, 6.0, 1.0), Vector3(10.0, 3.0, 34.0), _mats["earth"], true).visible = false
	_add_box(self, Vector3(1.0, 6.0, 72.0), Vector3(-42.0, 3.0, 0.0), _mats["earth"], true).visible = false
	_add_box(self, Vector3(1.0, 6.0, 72.0), Vector3(64.0, 3.0, 0.0), _mats["earth"], true).visible = false

func update_for_player(player_pos: Vector3, camera_mode: int) -> void:
	var p2 := Vector2(player_pos.x, player_pos.z)
	var in_tavern := TAVERN_BOUNDS.has_point(p2)
	var in_store := STORE_BOUNDS.has_point(p2)
	# Hide building roofs ONLY when in Overview mode (camera_mode == 2) so you can see inside from above!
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
	if Vector2(pos.x, pos.z).distance_to(Vector2(POND_CENTER.x, POND_CENTER.z)) < 14.5:
		return {"id": "frog_pond", "name": "The Frog Pond — Beneath the Pines & Aspens"}
	if pos.x >= 19.0 and pos.x <= 34.0 and pos.z >= -24.0 and pos.z <= -4.0:
		return {"id": "big_flume", "name": "The Big Flume & Angels Creek Claim"}
	if pos.z >= 10.0 and pos.x >= -28.0 and pos.x <= 18.0:
		return {"id": "corral_camp", "name": "Smiley's Corral & Parson Walker's Camp-Meeting"}
	return {"id": "main_street", "name": "Main Street — Angel's Camp, Calaveras County"}

func _process(delta: float) -> void:
	_time += delta

	# Hide picked bar teaspoon
	if _bar_teaspoon_mesh:
		_bar_teaspoon_mesh.visible = not GameState.picked_bar_teaspoon

	# Dan'l Webster gets noticeably plumper inside the lattice box after quail shot!
	if _danl_mesh:
		var target_s := 1.42 if GameState.danl_fed_quail_shot else 1.0
		_danl_mesh.scale = _danl_mesh.scale.lerp(Vector3(target_s, target_s * 0.9, target_s), clampf(delta * 5.0, 0.0, 1.0))

	# Flickering warm bar-room stove glow
	if _stove_light:
		_stove_light.light_energy = 2.2 + sin(_time * 7.5) * 0.35

	# Swaying golden aspen leaves in the breeze
	for ac in _aspen_crowns:
		ac["node"].rotation.z = sin(_time * 1.9 + float(ac["phase"])) * 0.045

	# Hopping pond frogs
	for pf in _pond_frogs:
		var hop := maxf(0.0, sin(_time * 2.5 + float(pf["phase"]))) * 0.38
		pf["node"].position.y = float(pf["base_y"]) + hop

	# Pond fireflies
	for ff in _fireflies:
		var ph := float(ff["phase"])
		ff["node"].position = ff["base"] + Vector3(sin(_time * 0.9 + ph) * 1.2, sin(_time * 1.6 + ph) * 0.45, cos(_time * 0.8 + ph) * 1.2)

	# Flume splash shimmer
	if _flume_splash:
		var s := 1.0 + sin(_time * 11.0) * 0.14
		_flume_splash.scale = Vector3(s, 1.0, s)

	# Fifteen-Minute Nag gentle grazing + occasional wheeze puff
	if _nag_root and _nag_puff:
		_nag_root.position.x = -17.0 + sin(_time * 0.45) * 1.6
		var cycle := fmod(_time, 4.0)
		if cycle < 0.7:
			var t := cycle / 0.7
			_nag_puff.visible = true
			_nag_puff.position = Vector3(1.8 + t * 0.8, 1.9 + t * 0.4, 0)
			_nag_puff.scale = Vector3.ONE * (0.5 + t * 1.1)
		else:
			_nag_puff.visible = false
