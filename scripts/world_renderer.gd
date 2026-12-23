extends Node2D
class_name WorldRenderer

const WORLD_WIDTH := 2400.0
const WORLD_HEIGHT := 1560.0

const TAVERN_RECT := Rect2(240, 220, 520, 400)
const STORE_RECT := Rect2(920, 240, 440, 380)
const POND_CENTER := Vector2(2040, 390)

var player_pos: Vector2 = Vector2(500, 760)
var time_elapsed: float = 0.0
var tavern_roof_alpha: float = 1.0
var store_roof_alpha: float = 1.0

var dust_motes: Array = []
var pine_trees: Array = []
var aspen_trees: Array = []
var pond_frogs: Array = []
var dragonflies: Array = []
var lanterns: Array = []
var lattice_box_pos: Vector2 = Vector2(848, 708)
var bar_teaspoon_pos: Vector2 = Vector2(602, 316)

# Separate overlay Node2D rendered above Y-sorted characters (roofs, tree canopies, lanterns, dust)
var canopy_overlay: Node2D

func _ready() -> void:
	z_index = -10
	_init_scenery()
	_build_collisions()
	canopy_overlay = _CanopyOverlay.new()
	canopy_overlay.world = self
	canopy_overlay.z_index = 20
	add_child(canopy_overlay)

func _init_scenery() -> void:
	# Drifting Gold Rush dust motes & warm fireflies near pond
	var rng := RandomNumberGenerator.new()
	rng.seed = 1849
	for _i in range(95):
		dust_motes.append({
			"pos": Vector2(rng.randf_range(60, WORLD_WIDTH - 60), rng.randf_range(60, WORLD_HEIGHT - 60)),
			"vel": Vector2(rng.randf_range(-10, 14), rng.randf_range(-6, 6)),
			"size": rng.randf_range(1.4, 3.2),
			"phase": rng.randf_range(0, TAU)
		})

	# Warm lantern positions around Angel's Camp
	lanterns = [
		Vector2(455, 628), Vector2(545, 628), # Tavern entrance
		Vector2(340, 435), # Tavern bar-room stove glow
		Vector2(665, 295), # Subtle dim lamp near Twain's corner booth
		Vector2(1095, 628), Vector2(1185, 628), # General store entrance
		Vector2(805, 650), # Notice board lamp
		Vector2(1505, 735), Vector2(1655, 735), # Creek bridge posts
		Vector2(770, 1020), Vector2(1070, 1020) # Camp-meeting tent lanterns
	]

	# Sierra Ponderosa Pines around camp perimeter & shading the Frog Pond!
	pine_trees = [
		# Town edges
		Vector2(110, 160), Vector2(150, 360), Vector2(105, 580), Vector2(120, 960), Vector2(140, 1340),
		Vector2(840, 140), Vector2(1380, 130), Vector2(1320, 1080), Vector2(1420, 1340),
		Vector2(1820, 1080), Vector2(2150, 1020), Vector2(2260, 1280),
		# Dense pine shade around the Frog Pond (northeast edge of town!)
		Vector2(1820, 190), Vector2(1940, 145), Vector2(2110, 150), Vector2(2260, 210),
		Vector2(2305, 355), Vector2(2285, 535), Vector2(2140, 620), Vector2(1800, 560)
	]

	# Shimmering golden-green Quaking Aspens framing the Frog Pond & creek!
	aspen_trees = [
		Vector2(1875, 250), Vector2(2025, 195), Vector2(2195, 255),
		Vector2(2235, 445), Vector2(2040, 585), Vector2(1880, 520),
		Vector2(1745, 360), Vector2(1760, 465),
		Vector2(1440, 960), Vector2(1720, 920)
	]

	# Pond frogs on lily pads
	pond_frogs = [
		{"base": Vector2(1975, 360), "phase": 0.4},
		{"base": Vector2(2085, 340), "phase": 2.1},
		{"base": Vector2(2040, 445), "phase": 4.0},
		{"base": Vector2(1940, 425), "phase": 5.3}
	]

	for i in range(4):
		dragonflies.append({
			"center": POND_CENTER + Vector2(rng.randf_range(-90, 90), rng.randf_range(-65, 65)),
			"rad": rng.randf_range(35, 70),
			"speed": rng.randf_range(1.2, 2.1),
			"phase": float(i) * 1.5
		})

func _build_collisions() -> void:
	var static_body := StaticBody2D.new()
	static_body.name = "WorldCollisions"
	add_child(static_body)

	var rects: Array = [
		# World outer bounds
		Rect2(-40, -40, WORLD_WIDTH + 80, 50),
		Rect2(-40, WORLD_HEIGHT - 10, WORLD_WIDTH + 80, 50),
		Rect2(-40, 0, 50, WORLD_HEIGHT),
		Rect2(WORLD_WIDTH - 10, 0, 50, WORLD_HEIGHT),

		# Angel's Tavern walls (door opening on south wall x = 460..540)
		Rect2(240, 220, 520, 18), # North wall
		Rect2(240, 220, 18, 400), # West wall
		Rect2(742, 220, 18, 400), # East wall
		Rect2(240, 602, 220, 18), # South-west wall
		Rect2(540, 602, 220, 18), # South-east wall
		# Tavern interior furniture
		Rect2(280, 286, 330, 32), # Mahogany bar counter
		Rect2(318, 412, 46, 46),  # Cast-iron bar-room stove
		Rect2(545, 452, 66, 44),  # Poker table

		# Calaveras General Store walls (door opening on south wall x = 1100..1180)
		Rect2(920, 240, 440, 18), # North wall
		Rect2(920, 240, 18, 380), # West wall
		Rect2(1342, 240, 18, 380), # East wall
		Rect2(920, 602, 180, 18), # South-west wall
		Rect2(1180, 602, 180, 18), # South-east wall
		# Store counter
		Rect2(970, 325, 340, 30),

		# Angels Creek water colliders (leaving wooden bridge open y = 720..845!)
		Rect2(1545, 0, 75, 715),
		Rect2(1545, 850, 75, 720),

		# Corral rails (walkable outside, keeps mare inside)
		Rect2(240, 1020, 360, 14),
		Rect2(240, 1340, 360, 14),
		Rect2(240, 1020, 14, 334),
		Rect2(586, 1020, 14, 334),

		# Camp-Meeting Tent back & sides
		Rect2(760, 1005, 320, 22),
		Rect2(760, 1005, 18, 155),
		Rect2(1062, 1005, 18, 155),

		# Frog Pond deep water center (walk right up to the lush shaded banks!)
		Rect2(1945, 325, 190, 130)
	]

	for r in rects:
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		cs.shape = shape
		cs.position = r.position + r.size * 0.5
		static_body.add_child(cs)

func _process(delta: float) -> void:
	time_elapsed += delta
	# Smooth roof fade-away when stepping inside Tavern or General Store
	var in_tavern := TAVERN_RECT.grow(-6).has_point(player_pos)
	var in_store := STORE_RECT.grow(-6).has_point(player_pos)
	tavern_roof_alpha = lerpf(tavern_roof_alpha, 0.06 if in_tavern else 1.0, clampf(delta * 7.0, 0.0, 1.0))
	store_roof_alpha = lerpf(store_roof_alpha, 0.06 if in_store else 1.0, clampf(delta * 7.0, 0.0, 1.0))

	# Drift dust motes
	for m in dust_motes:
		m["pos"] += m["vel"] * delta
		if m["pos"].x < 20: m["pos"].x = WORLD_WIDTH - 20
		if m["pos"].x > WORLD_WIDTH - 20: m["pos"].x = 20
		if m["pos"].y < 20: m["pos"].y = WORLD_HEIGHT - 20
		if m["pos"].y > WORLD_HEIGHT - 20: m["pos"].y = 20

	queue_redraw()
	if canopy_overlay:
		canopy_overlay.queue_redraw()

func get_zone_at(pos: Vector2) -> Dictionary:
	if TAVERN_RECT.grow(-4).has_point(pos):
		return {"id": "tavern", "name": "Angel's Tavern — Bar-Room"}
	if STORE_RECT.grow(-4).has_point(pos):
		return {"id": "general_store", "name": "Calaveras General Store & Assayer"}
	if pos.distance_to(POND_CENTER) < 285.0:
		return {"id": "frog_pond", "name": "The Frog Pond — Beneath the Pines & Aspens"}
	if pos.x >= 1390 and pos.x <= 1740 and pos.y >= 160 and pos.y <= 640:
		return {"id": "big_flume", "name": "The Big Flume & Angels Creek Claim"}
	if pos.y >= 950 and pos.x >= 200 and pos.x <= 1180:
		return {"id": "corral_camp", "name": "Smiley's Corral & Parson Walker's Camp-Meeting"}
	return {"id": "main_street", "name": "Main Street — Angel's Camp, Calaveras County"}

func _draw() -> void:
	# 1. Sierra Foothills red-ochre earth & warm meadow grass
	draw_rect(Rect2(0, 0, WORLD_WIDTH, WORLD_HEIGHT), Color(0.55, 0.43, 0.28))

	# Grassy foothills & shaded grove around the Frog Pond
	draw_circle(Vector2(2030, 390), 340, Color(0.32, 0.44, 0.26, 0.85))
	draw_circle(Vector2(2040, 390), 255, Color(0.24, 0.38, 0.23, 0.78))
	draw_circle(Vector2(420, 1210), 290, Color(0.45, 0.47, 0.28, 0.6))
	draw_circle(Vector2(920, 1180), 260, Color(0.42, 0.46, 0.27, 0.65))
	draw_circle(Vector2(1580, 420), 240, Color(0.37, 0.44, 0.28, 0.5))

	# 2. Dusty Main Street & connecting dirt trails
	draw_rect(Rect2(80, 710, 1780, 145), Color(0.66, 0.52, 0.34))
	# Wagon wheel ruts along Main Street
	draw_line(Vector2(100, 755), Vector2(1800, 755), Color(0.52, 0.39, 0.24, 0.55), 5.0)
	draw_line(Vector2(100, 810), Vector2(1800, 810), Color(0.52, 0.39, 0.24, 0.55), 5.0)
	# Trail south to Corral & Camp-Meeting
	draw_rect(Rect2(620, 855, 110, 320), Color(0.62, 0.49, 0.32))
	# Trail north-east from creek bridge up to the Frog Pond under pines & aspens
	draw_polyline(PackedVector2Array([
		Vector2(1680, 780), Vector2(1790, 730), Vector2(1865, 620), Vector2(1910, 520)
	]), Color(0.60, 0.48, 0.31, 0.85), 54.0)
	# Creek trail north to Big Flume
	draw_rect(Rect2(1430, 390, 95, 325), Color(0.58, 0.46, 0.30))

	# 3. Wooden Boardwalks along Main Street
	_draw_boardwalk(Rect2(220, 622, 1160, 78))
	_draw_boardwalk(Rect2(240, 862, 920, 48))

	# 4. Angels Creek & Wooden Footbridge
	_draw_creek()

	# 5. The Frog Pond under the Pines & Aspens
	_draw_frog_pond()

	# 6. Angel's Tavern Interior (always drawn under the fading roof!)
	_draw_tavern_interior()

	# 7. Calaveras General Store Interior
	_draw_store_interior()

	# 8. The Unfinished Big Flume (story reference!)
	_draw_big_flume()

	# 9. Smiley's Corral (with Fifteen-Minute Nag & Andrew Jackson memorial) & Camp-Meeting Tent
	_draw_corral_and_camp()

	# 10. Main Street Gold Rush props: Notice Board, Barrels, Hitching Posts, Lattice Box
	_draw_main_street_props()

func _draw_boardwalk(r: Rect2) -> void:
	draw_rect(r, Color(0.47, 0.33, 0.20))
	draw_rect(r, Color(0.28, 0.19, 0.11), false, 2.0)
	var x := r.position.x + 14.0
	while x < r.end.x:
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color(0.32, 0.22, 0.13, 0.7), 1.5)
		x += 16.0

func _draw_creek() -> void:
	# Muddy creek banks
	draw_rect(Rect2(1532, 0, 102, WORLD_HEIGHT), Color(0.38, 0.32, 0.22))
	# Flowing water
	draw_rect(Rect2(1544, 0, 78, WORLD_HEIGHT), Color(0.18, 0.42, 0.52))
	# Animated water ripples
	for i in range(28):
		var wy := fmod(float(i) * 58.0 + time_elapsed * 42.0, WORLD_HEIGHT)
		var wx := 1560.0 + sin(time_elapsed * 2.0 + float(i)) * 12.0
		draw_line(Vector2(wx, wy), Vector2(wx + 22.0, wy + 8.0), Color(0.65, 0.85, 0.92, 0.45), 2.0)

	# Timber footbridge spanning Angels Creek at Main Street
	var br := Rect2(1522, 720, 122, 126)
	draw_rect(br, Color(0.45, 0.30, 0.18))
	for px in range(1528, 1642, 14):
		draw_line(Vector2(px, br.position.y), Vector2(px, br.end.y), Color(0.26, 0.16, 0.09), 1.5)
	# Bridge guardrails
	draw_rect(Rect2(1520, 718, 126, 8), Color(0.32, 0.21, 0.12))
	draw_rect(Rect2(1520, 840, 126, 8), Color(0.32, 0.21, 0.12))

func _draw_frog_pond() -> void:
	# Soft marshy rim
	draw_circle(POND_CENTER, 152, Color(0.29, 0.36, 0.21))
	# Shimmering Sierra pond water (layered ellipse via circles)
	draw_circle(POND_CENTER + Vector2(-28, 0), 112, Color(0.14, 0.39, 0.44))
	draw_circle(POND_CENTER + Vector2(32, 6), 108, Color(0.14, 0.39, 0.44))
	draw_circle(POND_CENTER + Vector2(0, 4), 86, Color(0.11, 0.32, 0.39))

	# Animated water ripples
	for r_i in range(3):
		var rad := fmod(time_elapsed * 22.0 + float(r_i) * 34.0, 95.0)
		var alpha := clampf(1.0 - rad / 95.0, 0.0, 0.5)
		draw_arc(POND_CENTER + Vector2(float(r_i - 1) * 28.0, float(r_i - 1) * 10.0), rad, 0, TAU, 24, Color(0.65, 0.88, 0.90, alpha), 1.5)

	# Lily pads & blossoms
	var pads := [
		Vector2(1975, 360), Vector2(2085, 340), Vector2(2040, 445),
		Vector2(1940, 425), Vector2(2115, 410), Vector2(2010, 325)
	]
	for p in pads:
		draw_circle(p, 15.0, Color(0.24, 0.56, 0.26))
		draw_circle(p + Vector2(5, -3), 4.0, Color(0.14, 0.39, 0.44)) # Lily pad notch
		if int(p.x) % 2 == 0:
			draw_circle(p + Vector2(-3, -2), 4.5, Color(0.98, 0.88, 0.90))

	# Little animated hopping green pond frogs!
	for pf in pond_frogs:
		var hop := maxf(0.0, sin(time_elapsed * 2.4 + float(pf["phase"]))) * 6.0
		var fp: Vector2 = pf["base"] + Vector2(0, -hop)
		draw_circle(fp, 5.5, Color(0.32, 0.68, 0.25))
		draw_circle(fp + Vector2(-2, -3), 1.8, Color(0.95, 0.95, 0.4))
		draw_circle(fp + Vector2(2, -3), 1.8, Color(0.95, 0.95, 0.4))

	# Cattails along the marshy edge
	var reeds := [Vector2(1898, 355), Vector2(1906, 372), Vector2(2175, 360), Vector2(2165, 450), Vector2(1960, 505)]
	for rd in reeds:
		var sway := sin(time_elapsed * 1.8 + rd.x * 0.03) * 3.0
		draw_line(rd, rd + Vector2(sway, -22), Color(0.26, 0.44, 0.20), 2.5)
		draw_line(rd + Vector2(sway * 0.8, -14), rd + Vector2(sway, -21), Color(0.36, 0.21, 0.11), 5.0)

	# Darting teal dragonflies
	for df in dragonflies:
		var ang := time_elapsed * float(df["speed"]) + float(df["phase"])
		var dp: Vector2 = df["center"] + Vector2(cos(ang) * float(df["rad"]), sin(ang * 1.4) * float(df["rad"]) * 0.6)
		draw_circle(dp, 2.5, Color(0.35, 0.88, 0.95))
		draw_line(dp + Vector2(-5, -2), dp + Vector2(5, 2), Color(0.85, 0.95, 1.0, 0.7), 1.2)

func _draw_tavern_interior() -> void:
	# Floor planks
	draw_rect(TAVERN_RECT, Color(0.36, 0.24, 0.15))
	for y in range(int(TAVERN_RECT.position.y), int(TAVERN_RECT.end.y), 18):
		draw_line(Vector2(TAVERN_RECT.position.x, y), Vector2(TAVERN_RECT.end.x, y), Color(0.26, 0.17, 0.10, 0.6), 1.2)

	# Walls
	draw_rect(TAVERN_RECT, Color(0.22, 0.14, 0.08), false, 14.0)
	# Door threshold gap
	draw_rect(Rect2(462, 602, 76, 22), Color(0.45, 0.31, 0.19))

	# Mahogany Bar Counter & bottles
	draw_rect(Rect2(280, 286, 330, 34), Color(0.30, 0.15, 0.08))
	draw_rect(Rect2(280, 286, 330, 8), Color(0.46, 0.26, 0.14))
	# Back shelf bottles
	draw_rect(Rect2(300, 238, 250, 14), Color(0.24, 0.13, 0.07))
	for bx in range(315, 535, 24):
		var col := Color(0.55, 0.26, 0.10) if bx % 48 == 0 else Color(0.24, 0.50, 0.26)
		draw_rect(Rect2(bx, 232, 7, 14), col)
	# Bar stools
	for sx in [315, 375, 435, 495, 555]:
		draw_circle(Vector2(sx, 336), 9.0, Color(0.42, 0.25, 0.13))

	# Subtle Tin Teaspoon on far end of bar counter (if not yet picked up!)
	if not GameState.picked_bar_teaspoon:
		draw_line(bar_teaspoon_pos + Vector2(-7, 0), bar_teaspoon_pos + Vector2(3, 0), Color(0.82, 0.84, 0.88), 2.2)
		draw_circle(bar_teaspoon_pos + Vector2(6, 0), 3.2, Color(0.86, 0.88, 0.92))

	# Cast-iron Bar-Room Stove (glowing warmly beside Simon Wheeler!)
	var stove_pos := Vector2(341, 435)
	var flicker := 0.85 + 0.15 * sin(time_elapsed * 7.5)
	draw_circle(stove_pos, 68.0 * flicker, Color(1.0, 0.48, 0.14, 0.18))
	draw_circle(stove_pos, 23.0, Color(0.16, 0.16, 0.18))
	draw_circle(stove_pos, 15.0, Color(0.22, 0.21, 0.22))
	draw_rect(Rect2(stove_pos.x - 7, stove_pos.y + 4, 14, 8), Color(1.0, 0.45, 0.10, flicker))
	# Wheeler's wooden rocking chair next to the stove
	draw_rect(Rect2(368, 444, 30, 26), Color(0.44, 0.28, 0.15))

	# Card Table & chairs
	draw_rect(Rect2(545, 452, 66, 44), Color(0.20, 0.38, 0.22))
	draw_rect(Rect2(545, 452, 66, 44), Color(0.32, 0.18, 0.09), false, 4.0)
	# Scattered playing cards on table
	draw_rect(Rect2(562, 466, 8, 10), Color(0.95, 0.93, 0.86))
	draw_rect(Rect2(582, 470, 8, 10), Color(0.95, 0.93, 0.86))

	# Dim Corner Booth for the Stranger in White (Mark Twain Easter Egg!)
	draw_rect(Rect2(648, 250, 86, 120), Color(0.22, 0.14, 0.09, 0.72))
	draw_rect(Rect2(666, 268, 52, 34), Color(0.35, 0.21, 0.12)) # Small corner table
	draw_rect(Rect2(674, 276, 12, 16), Color(0.92, 0.88, 0.78)) # Notebook on Twain's table!
	draw_circle(Vector2(704, 282), 5.0, Color(0.55, 0.35, 0.18)) # Mug

func _draw_store_interior() -> void:
	draw_rect(STORE_RECT, Color(0.42, 0.31, 0.20))
	for y in range(int(STORE_RECT.position.y), int(STORE_RECT.end.y), 18):
		draw_line(Vector2(STORE_RECT.position.x, y), Vector2(STORE_RECT.end.x, y), Color(0.31, 0.22, 0.13, 0.55), 1.2)
	draw_rect(STORE_RECT, Color(0.25, 0.17, 0.10), false, 14.0)
	draw_rect(Rect2(1102, 602, 76, 22), Color(0.47, 0.33, 0.20))

	# Store counter & brass assay scale
	draw_rect(Rect2(970, 325, 340, 30), Color(0.38, 0.24, 0.13))
	draw_circle(Vector2(1015, 338), 7.0, Color(0.84, 0.68, 0.25)) # Brass assay scale
	# Ordinary store goods along shelves (pans, flour sacks, crates, pouches)
	draw_rect(Rect2(950, 262, 360, 18), Color(0.28, 0.17, 0.09))
	for sx in range(965, 1295, 36):
		draw_rect(Rect2(sx, 258, 20, 14), Color(0.68, 0.58, 0.42) if sx % 72 == 0 else Color(0.55, 0.46, 0.36))
	# Cracker barrel & flour sacks
	draw_circle(Vector2(980, 470), 20.0, Color(0.45, 0.29, 0.15))
	draw_circle(Vector2(1290, 480), 22.0, Color(0.76, 0.70, 0.56))
	draw_circle(Vector2(1265, 515), 18.0, Color(0.72, 0.66, 0.52))

func _draw_big_flume() -> void:
	# Unfinished timber water flume trestle spanning Angels Creek (cited in the story!)
	var flume_y := 290.0
	draw_rect(Rect2(1410, flume_y, 265, 30), Color(0.46, 0.31, 0.17))
	draw_rect(Rect2(1410, flume_y + 6, 255, 18), Color(0.22, 0.50, 0.60, 0.85))
	# Jagged unfinished end planks + spilling waterfall splash!
	draw_rect(Rect2(1660, flume_y - 3, 24, 9), Color(0.52, 0.36, 0.20))
	draw_rect(Rect2(1660, flume_y + 22, 16, 9), Color(0.52, 0.36, 0.20))
	var splash := 10.0 + sin(time_elapsed * 9.0) * 3.0
	draw_circle(Vector2(1682, flume_y + 18), splash, Color(0.68, 0.88, 0.95, 0.55))
	# Trestle support posts
	for px in [1425, 1495, 1565, 1635]:
		draw_rect(Rect2(px, flume_y + 30, 10, 46), Color(0.32, 0.20, 0.10))
	# Sluice box & stacked lumber
	draw_rect(Rect2(1468, 420, 62, 20), Color(0.44, 0.29, 0.16))
	draw_rect(Rect2(1472, 424, 54, 12), Color(0.25, 0.52, 0.60, 0.8))
	draw_string(ThemeDB.fallback_font, Vector2(1418, 276), "THE BIG FLUME (UNFINISHED)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.95, 0.88, 0.72, 0.85))

func _draw_corral_and_camp() -> void:
	# Corral dusty paddock
	draw_rect(Rect2(246, 1026, 344, 318), Color(0.58, 0.45, 0.29))
	# Split-rail fence
	draw_rect(Rect2(240, 1020, 360, 334), Color(0.36, 0.23, 0.12), false, 8.0)
	for post_x in range(240, 605, 60):
		draw_circle(Vector2(post_x, 1020), 6.0, Color(0.26, 0.16, 0.08))
		draw_circle(Vector2(post_x, 1354), 6.0, Color(0.26, 0.16, 0.08))

	# Smiley's Fifteen-Minute Nag (slow asthmatic mare inside corral!)
	var nag_pos := Vector2(410 + sin(time_elapsed * 0.6) * 28.0, 1170 + cos(time_elapsed * 0.4) * 14.0)
	draw_circle(nag_pos + Vector2(0, 12), 16.0, Color(0, 0, 0, 0.22)) # Shadow
	draw_rect(Rect2(nag_pos.x - 20, nag_pos.y - 8, 38, 20), Color(0.46, 0.28, 0.16)) # Body
	draw_circle(nag_pos + Vector2(20, -6), 9.0, Color(0.42, 0.25, 0.14)) # Head
	draw_line(nag_pos + Vector2(-20, 0), nag_pos + Vector2(-28, 8), Color(0.20, 0.13, 0.08), 3.0) # Tail
	# Occasional asthma wheeze puff!
	if fmod(time_elapsed, 4.0) < 0.7:
		var puff_t := fmod(time_elapsed, 4.0) / 0.7
		draw_circle(nag_pos + Vector2(30 + puff_t * 14.0, -6 - puff_t * 8.0), 5.0 + puff_t * 4.0, Color(0.92, 0.90, 0.85, 0.55 * (1.0 - puff_t)))
	draw_string(ThemeDB.fallback_font, nag_pos + Vector2(-56, -24), "The Fifteen-Minute Nag", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.96, 0.90, 0.76, 0.85))

	# Andrew Jackson's small doghouse & wooden memorial marker beside corral
	var aj_pos := Vector2(640, 1270)
	draw_rect(Rect2(aj_pos.x - 16, aj_pos.y - 16, 32, 26), Color(0.42, 0.27, 0.15))
	draw_circle(aj_pos + Vector2(0, 4), 7.0, Color(0.14, 0.10, 0.08))
	draw_rect(Rect2(aj_pos.x + 26, aj_pos.y - 14, 8, 24), Color(0.52, 0.38, 0.22))
	draw_rect(Rect2(aj_pos.x + 18, aj_pos.y - 8, 24, 6), Color(0.52, 0.38, 0.22))
	draw_string(ThemeDB.fallback_font, aj_pos + Vector2(-34, 24), "Andrew Jackson", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.92, 0.85, 0.70, 0.8))

	# Parson Walker's Canvas Camp-Meeting Tent & wooden benches
	draw_rect(Rect2(760, 1005, 320, 155), Color(0.88, 0.83, 0.72))
	draw_rect(Rect2(760, 1005, 320, 155), Color(0.56, 0.48, 0.36), false, 4.0)
	draw_line(Vector2(760, 1082), Vector2(1080, 1082), Color(0.68, 0.60, 0.48), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(818, 1052), "PARSON WALKER'S CAMP-MEETING", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.32, 0.22, 0.14))
	# Wooden pews
	for by in [1205, 1245, 1285]:
		draw_rect(Rect2(810, by, 95, 14), Color(0.45, 0.30, 0.17))
		draw_rect(Rect2(935, by, 95, 14), Color(0.45, 0.30, 0.17))

func _draw_main_street_props() -> void:
	# Town Notice Board between Tavern and General Store
	var nb := Vector2(805, 650)
	draw_rect(Rect2(nb.x - 24, nb.y - 26, 48, 34), Color(0.38, 0.24, 0.13))
	draw_rect(Rect2(nb.x - 19, nb.y - 21, 16, 18), Color(0.92, 0.86, 0.72))
	draw_rect(Rect2(nb.x + 2, nb.y - 19, 16, 14), Color(0.88, 0.80, 0.65))
	draw_string(ThemeDB.fallback_font, nb + Vector2(-36, -32), "TOWN NOTICES", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.95, 0.88, 0.70))

	# Hitching posts & wooden barrels
	for hx in [320, 660, 1000, 1280]:
		draw_line(Vector2(hx - 24, 696), Vector2(hx + 24, 696), Color(0.34, 0.22, 0.12), 5.0)
		draw_circle(Vector2(hx - 24, 696), 4.0, Color(0.24, 0.15, 0.08))
		draw_circle(Vector2(hx + 24, 696), 4.0, Color(0.24, 0.15, 0.08))

	for bp in [Vector2(256, 652), Vector2(738, 652), Vector2(936, 652), Vector2(1344, 652)]:
		draw_circle(bp, 13.0, Color(0.44, 0.27, 0.14))
		draw_circle(bp, 13.0, Color(0.20, 0.14, 0.09), false, 2.0)

	# Wooden Crate + Jim Smiley's Little Lattice Box (with Dan'l Webster inside!)
	draw_rect(Rect2(lattice_box_pos.x - 19, lattice_box_pos.y - 14, 38, 30), Color(0.48, 0.32, 0.17))
	draw_rect(Rect2(lattice_box_pos.x - 19, lattice_box_pos.y - 14, 38, 30), Color(0.26, 0.17, 0.09), false, 2.0)
	# Lattice box sitting on top
	var lb := Rect2(lattice_box_pos.x - 13, lattice_box_pos.y - 18, 26, 20)
	draw_rect(lb, Color(0.66, 0.50, 0.30))
	# Dan'l Webster visible through lattice slats (looks noticeably plumper if fed quail shot!)
	var frog_rad := 7.0 if GameState.danl_fed_quail_shot else 5.0
	draw_circle(lb.get_center(), frog_rad, Color(0.28, 0.58, 0.22))
	# Lattice cross-slats
	for lx in range(int(lb.position.x) + 5, int(lb.end.x), 6):
		draw_line(Vector2(lx, lb.position.y), Vector2(lx, lb.end.y), Color(0.36, 0.24, 0.12), 1.5)
	draw_rect(lb, Color(0.30, 0.19, 0.10), false, 2.0)

# Overlay drawn above characters: fading roofs, swaying pine & aspen canopies, warm lantern glow, drifting dust
class _CanopyOverlay extends Node2D:
	var world: WorldRenderer

	func _draw() -> void:
		if world == null:
			return

		# 1. Angel's Tavern Shingled Roof (fades away smoothly when player walks inside!)
		if world.tavern_roof_alpha > 0.07:
			var a := world.tavern_roof_alpha
			var r := WorldRenderer.TAVERN_RECT
			draw_rect(r, Color(0.31, 0.20, 0.13, a))
			for ry in range(int(r.position.y) + 16, int(r.end.y), 22):
				draw_line(Vector2(r.position.x, ry), Vector2(r.end.x, ry), Color(0.22, 0.14, 0.09, a * 0.8), 2.0)
			# False-front Western signboard
			draw_rect(Rect2(r.position.x + 80, r.end.y - 46, 360, 38), Color(0.24, 0.15, 0.09, a))
			draw_rect(Rect2(r.position.x + 80, r.end.y - 46, 360, 38), Color(0.76, 0.60, 0.30, a), false, 2.0)
			draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 148, r.end.y - 20), "ANGEL'S TAVERN — EST. 1849", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.96, 0.88, 0.66, a))

		# 2. Calaveras General Store Roof (fades away smoothly on entry!)
		if world.store_roof_alpha > 0.07:
			var a2 := world.store_roof_alpha
			var s := WorldRenderer.STORE_RECT
			draw_rect(s, Color(0.34, 0.24, 0.16, a2))
			for ry in range(int(s.position.y) + 16, int(s.end.y), 22):
				draw_line(Vector2(s.position.x, ry), Vector2(s.end.x, ry), Color(0.24, 0.16, 0.10, a2 * 0.8), 2.0)
			draw_rect(Rect2(s.position.x + 42, s.end.y - 46, 356, 38), Color(0.22, 0.16, 0.10, a2))
			draw_rect(Rect2(s.position.x + 42, s.end.y - 46, 356, 38), Color(0.76, 0.60, 0.30, a2), false, 2.0)
			draw_string(ThemeDB.fallback_font, Vector2(s.position.x + 70, s.end.y - 20), "CALAVERAS GENERAL STORE", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.96, 0.88, 0.66, a2))

		# 3. Tall Sierra Ponderosa Pines (deep evergreen layered boughs swaying gently)
		for tp in world.pine_trees:
			var sway := sin(world.time_elapsed * 1.1 + tp.x * 0.01) * 3.0
			draw_circle(tp + Vector2(10, 14), 48.0, Color(0.05, 0.08, 0.05, 0.25)) # Cool dappled shade
			draw_circle(tp + Vector2(sway * 0.5, 0), 42.0, Color(0.11, 0.27, 0.16, 0.94))
			draw_circle(tp + Vector2(sway * 0.8, -6), 30.0, Color(0.15, 0.34, 0.20, 0.95))
			draw_circle(tp + Vector2(sway, -10), 17.0, Color(0.20, 0.42, 0.24, 0.95))

		# 4. Trembling Quaking Aspens (pale birch trunks & shimmering golden-green leaves!)
		for ap in world.aspen_trees:
			var shimmer := sin(world.time_elapsed * 2.6 + ap.y * 0.02) * 3.5
			draw_circle(ap + Vector2(8, 12), 40.0, Color(0.06, 0.10, 0.06, 0.22)) # Shade
			draw_circle(ap + Vector2(shimmer * 0.6, 0), 34.0, Color(0.46, 0.58, 0.24, 0.88))
			draw_circle(ap + Vector2(-8 + shimmer, -6), 24.0, Color(0.76, 0.72, 0.26, 0.84))
			draw_circle(ap + Vector2(10 + shimmer, 4), 20.0, Color(0.86, 0.78, 0.30, 0.78))

		# 5. Warm Flickering Gold Rush Lantern Halos
		for lp in world.lanterns:
			var flick := 0.88 + 0.12 * sin(world.time_elapsed * 6.5 + lp.x * 0.1)
			draw_circle(lp, 44.0 * flick, Color(1.0, 0.72, 0.30, 0.14))
			draw_circle(lp, 18.0 * flick, Color(1.0, 0.82, 0.44, 0.26))
			draw_circle(lp, 4.0, Color(1.0, 0.94, 0.72, 0.92))

		# 6. Drifting Gold Rush Dust Motes & Pond Fireflies
		for m in world.dust_motes:
			var alpha := 0.22 + 0.20 * sin(world.time_elapsed * 2.0 + float(m["phase"]))
			var col := Color(0.95, 0.86, 0.62, alpha)
			if m["pos"].distance_to(WorldRenderer.POND_CENTER) < 320.0:
				col = Color(0.84, 0.98, 0.64, alpha * 1.4) # Soft pond fireflies!
			draw_circle(m["pos"], float(m["size"]), col)
