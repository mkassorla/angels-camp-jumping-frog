extends RefCounted
class_name TextureFactory

static var _cache: Dictionary = {}

static func _hash2(x: int, y: int, seed_v: int = 0) -> float:
	var n := (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177
	n = (n ^ (n >> 16)) & 0x7fffffff
	return float(n) / 2147483647.0

static func _smooth_noise(fx: float, fy: float, seed_v: int = 0) -> float:
	var ix: int = int(floorf(fx))
	var iy: int = int(floorf(fy))
	var tx := fx - float(ix)
	var ty := fy - float(iy)
	tx = tx * tx * (3.0 - 2.0 * tx)
	ty = ty * ty * (3.0 - 2.0 * ty)
	var a := _hash2(ix, iy, seed_v)
	var b := _hash2(ix + 1, iy, seed_v)
	var c := _hash2(ix, iy + 1, seed_v)
	var d := _hash2(ix + 1, iy + 1, seed_v)
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), ty)

static func get_wood_planks(key: String, base: Color, horizontal: bool = true, plank_count: int = 6) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var plank_w := float(sz) / float(plank_count)
	for y in range(sz):
		for x in range(sz):
			var u := x if horizontal else y
			var v := y if horizontal else x
			var p_idx := int(float(v) / plank_w)
			var local_v := fmod(float(v), plank_w)
			var tone := (_hash2(p_idx, 11, key.hash()) - 0.5) * 0.14
			var grain := (_smooth_noise(float(u) * 0.06, float(v) * 0.45, p_idx + 7) - 0.5) * 0.14
			var fine := (_hash2(u, v, 3) - 0.5) * 0.04
			var col := Color(
				clampf(base.r + tone + grain + fine, 0.02, 1.0),
				clampf(base.g + tone * 0.9 + grain * 0.85 + fine, 0.02, 1.0),
				clampf(base.b + tone * 0.8 + grain * 0.75 + fine, 0.02, 1.0),
				1.0
			)
			# Dark plank groove seam
			if local_v < 1.6 or local_v > plank_w - 1.2:
				col = col.darkened(0.48)
			# Staggered vertical board joint + subtle nail heads
			var joint_u := (p_idx * 47 + 23) % sz
			if absi(u - joint_u) <= 1:
				col = col.darkened(0.42)
			elif absi(u - ((joint_u + 5) % sz)) <= 1 and absf(local_v - plank_w * 0.5) <= 1.5:
				col = col.darkened(0.55)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_shingles(key: String, base: Color) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var rows := 8
	var cols := 6
	var rh := float(sz) / float(rows)
	var cw := float(sz) / float(cols)
	for y in range(sz):
		var r_idx := int(float(y) / rh)
		var ly := fmod(float(y), rh)
		var x_off := (cw * 0.5) if (r_idx % 2 == 1) else 0.0
		for x in range(sz):
			var sx := fmod(float(x) + x_off, float(sz))
			var c_idx := int(sx / cw)
			var lx := fmod(sx, cw)
			var shade := (_hash2(c_idx, r_idx, 91) - 0.5) * 0.16
			var grain := (_smooth_noise(float(x) * 0.35, float(y) * 0.12, r_idx) - 0.5) * 0.10
			var col := Color(
				clampf(base.r + shade + grain, 0.02, 1.0),
				clampf(base.g + shade * 0.9 + grain, 0.02, 1.0),
				clampf(base.b + shade * 0.8 + grain, 0.02, 1.0),
				1.0
			)
			# Overlapping bottom shadow edge of each shingle row
			if ly > rh - 2.2:
				col = col.darkened(0.50)
			elif ly < 1.5:
				col = col.lightened(0.08)
			if lx < 1.2:
				col = col.darkened(0.35)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_terrain(key: String, c1: Color, c2: Color, pebble_col: Color, seed_v: int) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var n1 := _smooth_noise(float(x) * 0.07, float(y) * 0.07, seed_v)
			var n2 := _smooth_noise(float(x) * 0.22, float(y) * 0.22, seed_v + 17)
			var blend := clampf(n1 * 0.65 + n2 * 0.35, 0.0, 1.0)
			var col := c1.lerp(c2, blend)
			var speck := _hash2(x, y, seed_v + 31)
			if speck > 0.975:
				col = col.lerp(pebble_col, 0.65)
			elif speck < 0.03:
				col = col.darkened(0.18)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_road_dirt() -> ImageTexture:
	if _cache.has("road_dirt"):
		return _cache["road_dirt"]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var base1 := Color(0.64, 0.49, 0.32)
	var base2 := Color(0.50, 0.37, 0.23)
	for y in range(sz):
		for x in range(sz):
			var n := _smooth_noise(float(x) * 0.09, float(y) * 0.09, 44)
			var col := base1.lerp(base2, n)
			# Subtle wagon-wheel rut bands along road length
			var rut1 := exp(-pow((float(y) - 36.0) / 7.5, 2.0))
			var rut2 := exp(-pow((float(y) - 92.0) / 7.5, 2.0))
			col = col.darkened((rut1 + rut2) * 0.22)
			var p := _hash2(x, y, 77)
			if p > 0.97:
				col = col.lightened(0.16)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["road_dirt"] = tex
	return tex

static func get_water(key: String, deep: Color, shallow: Color) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var w1 := sin(float(x) * 0.22 + float(y) * 0.09) * 0.5 + 0.5
			var w2 := _smooth_noise(float(x) * 0.14, float(y) * 0.14, 123)
			var caustic := pow(clampf(w1 * 0.55 + w2 * 0.55, 0.0, 1.0), 3.0)
			var col := deep.lerp(shallow, w2 * 0.7)
			col = col.lerp(Color(0.82, 0.96, 0.98), caustic * 0.42)
			col.a = 0.88
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_stone_cobble(key: String, base: Color) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var row := y / 22
			var off := (row % 2) * 16
			var col_i := (x + off) / 32
			var lx := (x + off) % 32
			var ly := y % 22
			var shade := (_hash2(col_i, row, 55) - 0.5) * 0.18
			var grit := (_smooth_noise(float(x) * 0.28, float(y) * 0.28, 19) - 0.5) * 0.12
			var col := Color(
				clampf(base.r + shade + grit, 0.05, 1.0),
				clampf(base.g + shade + grit, 0.05, 1.0),
				clampf(base.b + shade + grit, 0.05, 1.0),
				1.0
			)
			if lx < 2 or ly < 2:
				col = col.darkened(0.45)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_birch_bark() -> ImageTexture:
	if _cache.has("birch_bark"):
		return _cache["birch_bark"]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var n := _smooth_noise(float(x) * 0.08, float(y) * 0.35, 81)
			var col := Color(0.88, 0.86, 0.80).lerp(Color(0.76, 0.74, 0.68), n)
			# Signature horizontal dark aspen/birch bark knots!
			var knot := _smooth_noise(float(x) * 0.04, float(y) * 0.52, 99)
			if knot > 0.78:
				col = col.lerp(Color(0.20, 0.18, 0.15), (knot - 0.78) * 3.8)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["birch_bark"] = tex
	return tex

static func get_window_glow() -> ImageTexture:
	if _cache.has("window_glow"):
		return _cache["window_glow"]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var frame := Color(0.24, 0.15, 0.09)
	for y in range(sz):
		for x in range(sz):
			var border: bool = x < 9 or x >= sz - 9 or y < 9 or y >= sz - 9
			var mullion: bool = absi(x - sz / 2) < 4 or absi(y - sz / 2) < 4
			if border or mullion:
				img.set_pixel(x, y, frame)
			else:
				var dx := (float(x) - 64.0) / 64.0
				var dy := (float(y) - 64.0) / 64.0
				var dist := sqrt(dx * dx + dy * dy)
				var warm := Color(1.0, 0.84, 0.44).lerp(Color(0.78, 0.42, 0.14), clampf(dist, 0.0, 1.0))
				img.set_pixel(x, y, warm)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["window_glow"] = tex
	return tex

static func get_fabric(key: String, base: Color, stripe_col: Color, plaid: bool = false) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 64
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var weave := ((x + y) % 2) * 0.04 - 0.02
			var col := Color(
				clampf(base.r + weave, 0.02, 1.0),
				clampf(base.g + weave, 0.02, 1.0),
				clampf(base.b + weave, 0.02, 1.0),
				1.0
			)
			if plaid:
				var vx := (x % 16)
				var vy := (y % 16)
				var in_v := vx < 5
				var in_h := vy < 5
				if in_v and in_h:
					col = col.lerp(stripe_col.darkened(0.25), 0.72)
				elif in_v or in_h:
					col = col.lerp(stripe_col, 0.50)
				# Fine accent flannel pinstripe
				if vx == 10 or vy == 10:
					col = col.lerp(Color(0.92, 0.88, 0.78), 0.25)
			elif (x % 8) == 0:
				col = col.lerp(stripe_col, 0.24)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_denim(key: String = "old_denim", faded: float = 0.0) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var sz := 64
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	var indigo := Color(0.18, 0.28, 0.44).lerp(Color(0.36, 0.45, 0.56), faded)
	var thread := Color(0.46, 0.54, 0.64)
	for y in range(sz):
		for x in range(sz):
			# Classic diagonal denim twill + dusty Gold-Rush wear
			var twill := 1.0 if ((x + y) % 4 == 0) else 0.0
			var wear := (_smooth_noise(float(x) * 0.14, float(y) * 0.14, key.hash() & 0xff) - 0.5) * 0.16
			var dust := _hash2(x, y, 49) * 0.05
			var col := indigo.lerp(thread, twill * 0.24)
			col = Color(
				clampf(col.r + wear + dust * 0.9, 0.05, 1.0),
				clampf(col.g + wear + dust * 0.7, 0.05, 1.0),
				clampf(col.b + wear * 0.8 + dust * 0.3, 0.08, 1.0),
				1.0
			)
			# Subtle copper-thread vertical outseam
			if x == 31 or x == 32:
				col = col.lerp(Color(0.76, 0.52, 0.24), 0.45)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_face_texture(npc_id: String, skin: Color, eye_col: Color, brow_col: Color, facial_hair_col: Color, has_stache: bool, has_beard: bool, has_glasses: bool) -> ImageTexture:
	var key := "face_" + npc_id
	if _cache.has(key):
		return _cache[key]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(skin)

	# SphereMesh UV places front (+Z) around u = 0.25 (x ~ 32) or u = 0.75 depending on rotation;
	# We'll apply this texture cleanly to a curved face decal/sphere aligned so center is x = 64, y = 64!
	# Subtle cheek warmth & nose shading
	for y in range(sz):
		for x in range(sz):
			var nx := (float(x) - 64.0) / 64.0
			var ny := (float(y) - 64.0) / 64.0
			var col := skin
			# Rosy cheeks
			var c_left := sqrt(pow((float(x) - 42.0) / 14.0, 2.0) + pow((float(y) - 72.0) / 10.0, 2.0))
			var c_right := sqrt(pow((float(x) - 86.0) / 14.0, 2.0) + pow((float(y) - 72.0) / 10.0, 2.0))
			if c_left < 1.0:
				col = col.lerp(Color(0.88, 0.52, 0.45), (1.0 - c_left) * 0.26)
			if c_right < 1.0:
				col = col.lerp(Color(0.88, 0.52, 0.45), (1.0 - c_right) * 0.26)
			# Subtle jaw shading
			if ny > 0.35:
				col = col.darkened((ny - 0.35) * 0.22)
			# Subtle nose bridge shadow
			if absi(x - 64) < 4 and y > 54 and y < 74:
				col = col.darkened(0.08)
			img.set_pixel(x, y, col)

	# Eyes (whites, iris, pupils, sparkle highlight)
	for ex in [48, 80]:
		_draw_disc(img, ex, 58, 7, Color(0.97, 0.96, 0.94))
		_draw_disc(img, ex, 58, 4, eye_col)
		_draw_disc(img, ex, 58, 2, Color(0.08, 0.08, 0.08))
		_draw_disc(img, ex - 1, 56, 1, Color(1.0, 1.0, 1.0))
		# Expressive eyebrows
		_draw_rect(img, ex - 9, 45, 18, 4, brow_col)
		if has_glasses:
			_draw_ring(img, ex, 58, 10, 2, Color(0.82, 0.68, 0.26))
	if has_glasses:
		_draw_rect(img, 58, 57, 12, 2, Color(0.82, 0.68, 0.26))

	# Friendly mouth / smile
	_draw_rect(img, 54, 84, 20, 3, Color(0.55, 0.26, 0.22))

	# Mustache & Beard
	if has_stache:
		_draw_rect(img, 45, 76, 38, 7, facial_hair_col)
		_draw_disc(img, 46, 80, 4, facial_hair_col)
		_draw_disc(img, 82, 80, 4, facial_hair_col)
	if has_beard:
		for y in range(86, 120):
			var half_w := int(34.0 * (1.0 - float(y - 86) / 48.0))
			_draw_rect(img, 64 - half_w, y, half_w * 2, 1, facial_hair_col)

	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func _draw_disc(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	for y in range(maxi(0, cy - r), mini(img.get_height(), cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(img.get_width(), cx + r + 1)):
			if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r:
				img.set_pixel(x, y, col)

static func _draw_ring(img: Image, cx: int, cy: int, r: int, thick: int, col: Color) -> void:
	var r_in := (r - thick) * (r - thick)
	var r_out := r * r
	for y in range(maxi(0, cy - r), mini(img.get_height(), cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(img.get_width(), cx + r + 1)):
			var d2 := (x - cx) * (x - cx) + (y - cy) * (y - cy)
			if d2 >= r_in and d2 <= r_out:
				img.set_pixel(x, y, col)

static func _draw_rect(img: Image, rx: int, ry: int, rw: int, rh: int, col: Color) -> void:
	for y in range(maxi(0, ry), mini(img.get_height(), ry + rh)):
		for x in range(maxi(0, rx), mini(img.get_width(), rx + rw)):
			img.set_pixel(x, y, col)
