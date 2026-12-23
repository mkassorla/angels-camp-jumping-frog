extends RefCounted
class_name PortraitFactory

static var _cache: Dictionary = {}

static func get_portrait(npc_id: String) -> ImageTexture:
	if _cache.has(npc_id):
		return _cache[npc_id]
	var sz := 128
	var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)

	# Warm oil-painted backdrop vignette tailored to character location!
	var bg_top := Color(0.24, 0.16, 0.10)
	var bg_bot := Color(0.11, 0.07, 0.05)
	if npc_id == "twain":
		bg_top = Color(0.18, 0.14, 0.12)
		bg_bot = Color(0.08, 0.06, 0.05)
	elif npc_id == "wheeler":
		bg_top = Color(0.38, 0.20, 0.09) # Warm iron stove glow!
	elif npc_id == "parson" or npc_id == "pete":
		bg_top = Color(0.26, 0.36, 0.44) # Sierra sky tint
		bg_bot = Color(0.20, 0.16, 0.10)
	elif npc_id == "hiram":
		bg_top = Color(0.28, 0.22, 0.14)

	for y in range(sz):
		var ty := float(y) / float(sz)
		for x in range(sz):
			var dx := (float(x) - 64.0) / 64.0
			var dy := (float(y) - 56.0) / 64.0
			var vig := clampf(1.0 - (dx * dx + dy * dy) * 0.42, 0.35, 1.15)
			var col := bg_top.lerp(bg_bot, ty) * vig
			col.a = 1.0
			img.set_pixel(x, y, col)

	var skin := Color(0.92, 0.77, 0.63)
	var coat := Color(0.32, 0.24, 0.17)
	var shirt := Color(0.92, 0.89, 0.80)
	var hair := Color(0.32, 0.22, 0.14)
	var eye_c := Color(0.22, 0.36, 0.48)

	match npc_id:
		"twain":
			coat = Color(0.95, 0.94, 0.90)
			hair = Color(0.95, 0.95, 0.97)
			eye_c = Color(0.28, 0.42, 0.56)
		"wheeler":
			coat = Color(0.46, 0.52, 0.56)
			hair = Color(0.82, 0.82, 0.84)
			eye_c = Color(0.34, 0.42, 0.36)
		"smiley":
			coat = Color(0.56, 0.18, 0.18)
			hair = Color(0.28, 0.18, 0.11)
			eye_c = Color(0.32, 0.24, 0.16)
		"hiram":
			coat = Color(0.22, 0.42, 0.28)
			hair = Color(0.45, 0.36, 0.26)
			eye_c = Color(0.26, 0.38, 0.44)
		"parson":
			coat = Color(0.15, 0.15, 0.18)
			hair = Color(0.62, 0.60, 0.58)
			eye_c = Color(0.26, 0.36, 0.48)
		"gus":
			coat = Color(0.58, 0.42, 0.28)
			hair = Color(0.34, 0.24, 0.16)
		"pete":
			coat = Color(0.68, 0.18, 0.14)
			hair = Color(0.68, 0.65, 0.62)
		_:
			coat = Color(0.68, 0.44, 0.20)
			hair = Color(0.36, 0.24, 0.14)

	# Shoulders & Flannel / Coat
	_ellipse(img, 64, 126, 48, 34, coat)
	# Authentic plaid flannel crisscross lines for the mining-camp locals!
	if npc_id in ["wheeler", "smiley", "hiram", "gus", "pete", "jed"]:
		var plaid_dark := coat.darkened(0.48)
		for py in range(92, 128):
			for px in range(16, 112):
				var nx := float(px - 64) / 48.0
				var ny := float(py - 126) / 34.0
				if nx * nx + ny * ny <= 1.0:
					if (px % 14) < 4 or (py % 14) < 4:
						_blend(img, px, py, Color(plaid_dark.r, plaid_dark.g, plaid_dark.b, 0.55))
		# Open flannel collar & wooden shirt buttons
		_ellipse(img, 64, 96, 11, 7, skin.darkened(0.12))
		_ellipse(img, 64, 108, 2, 2, Color(0.88, 0.82, 0.68))
		_ellipse(img, 64, 119, 2, 2, Color(0.88, 0.82, 0.68))
		if npc_id in ["wheeler", "hiram", "pete", "jed"]:
			_rect(img, 45, 97, 6, 31, Color(0.28, 0.16, 0.08))
			_rect(img, 77, 97, 6, 31, Color(0.28, 0.16, 0.08))
		if npc_id == "jed":
			_ellipse(img, 64, 96, 16, 6, Color(0.74, 0.18, 0.14)) # Red miner bandanna!
	else:
		_ellipse(img, 64, 124, 18, 28, shirt)
	# Lapels / Coat details
	if npc_id == "twain":
		# Crisp black string tie & lapels
		_line(img, 64, 96, 64, 122, Color(0.14, 0.12, 0.12), 3)
		_line(img, 54, 102, 74, 102, Color(0.14, 0.12, 0.12), 2)
		_line(img, 46, 98, 58, 124, Color(0.78, 0.76, 0.70), 2)
		_line(img, 82, 98, 70, 124, Color(0.78, 0.76, 0.70), 2)
	elif npc_id == "wheeler":
		# Suspenders over round waistcoat
		_rect(img, 46, 98, 6, 30, Color(0.32, 0.18, 0.10))
		_rect(img, 76, 98, 6, 30, Color(0.32, 0.18, 0.10))
	elif npc_id == "parson":
		# White clerical collar
		_rect(img, 55, 93, 18, 8, Color(0.97, 0.97, 0.98))
	elif npc_id == "gus":
		# Crisp white barkeeper apron
		_rect(img, 42, 102, 44, 26, Color(0.93, 0.91, 0.85))
	elif npc_id == "smiley":
		# Gold watch chain & vest buttons
		_ellipse(img, 64, 114, 2, 2, Color(0.90, 0.75, 0.28))
		_ellipse(img, 64, 122, 2, 2, Color(0.90, 0.75, 0.28))
		_line(img, 66, 115, 80, 120, Color(0.90, 0.75, 0.28), 2)

	# Neck & Ears
	_rect(img, 56, 82, 16, 16, skin.darkened(0.10))
	_ellipse(img, 39, 64, 5, 8, skin.darkened(0.08))
	_ellipse(img, 89, 64, 5, 8, skin.darkened(0.08))

	# Head (sculpted oval with warm shading)
	_shaded_oval(img, 64, 62, 24, 28, skin)

	# Wild Hair / Bald / Hats
	if npc_id == "twain":
		# Iconic billowing wild white hair!
		_ellipse(img, 64, 34, 28, 15, hair)
		_ellipse(img, 39, 44, 12, 14, hair)
		_ellipse(img, 89, 44, 12, 14, hair)
		_ellipse(img, 48, 30, 12, 10, hair.lightened(0.05))
		_ellipse(img, 80, 30, 12, 10, hair.lightened(0.05))
	elif npc_id == "wheeler":
		# Shiny bald dome + gentle side tufts
		_ellipse(img, 56, 44, 6, 4, Color(1.0, 0.94, 0.86, 0.55))
		_ellipse(img, 40, 56, 6, 9, hair)
		_ellipse(img, 88, 56, 6, 9, hair)
	elif npc_id == "smiley":
		# Jaunty gambler's derby hat
		_ellipse(img, 64, 38, 34, 7, Color(0.16, 0.13, 0.11))
		_ellipse(img, 64, 28, 22, 14, Color(0.22, 0.18, 0.15))
		_rect(img, 44, 32, 40, 4, Color(0.58, 0.15, 0.18))
	elif npc_id == "parson":
		# Tall black preacher hat
		_ellipse(img, 64, 38, 36, 6, Color(0.12, 0.12, 0.14))
		_rect(img, 44, 16, 40, 22, Color(0.15, 0.15, 0.18))
	elif npc_id == "pete" or npc_id == "jed":
		# Slouch prospector hat
		var hc := Color(0.42, 0.30, 0.17) if npc_id == "pete" else Color(0.32, 0.22, 0.14)
		_ellipse(img, 64, 39, 38, 8, hc)
		_ellipse(img, 64, 29, 21, 12, hc.lightened(0.08))
	else:
		# Parted hair (Hiram / Gus)
		_ellipse(img, 64, 38, 24, 11, hair)
		_ellipse(img, 42, 48, 7, 10, hair)
		_ellipse(img, 86, 48, 7, 10, hair)

	# Expressive Eyes & Eyebrows
	for ex in [53, 75]:
		_ellipse(img, ex, 60, 5, 4, Color(0.98, 0.97, 0.95))
		_ellipse(img, ex, 60, 3, 3, eye_c)
		_ellipse(img, ex, 60, 1, 1, Color(0.06, 0.06, 0.06))
		_rect(img, ex - 6, 52, 12, 3, hair)
		if npc_id == "hiram":
			_ring(img, ex, 60, 7, 2, Color(0.86, 0.72, 0.28))
	if npc_id == "hiram":
		_rect(img, 60, 59, 8, 2, Color(0.86, 0.72, 0.28))

	# Nose & Rosy cheeks
	_line(img, 64, 60, 62, 70, skin.darkened(0.18), 2)
	_ellipse(img, 48, 69, 5, 3, Color(0.88, 0.50, 0.44, 0.35))
	_ellipse(img, 80, 69, 5, 3, Color(0.88, 0.50, 0.44, 0.35))

	# Mouth / Mustaches / Beards / Twain's Corncob Pipe!
	_line(img, 57, 78, 71, 78, Color(0.55, 0.26, 0.22), 2)
	if npc_id == "twain":
		# Bushy white walrus mustache + corncob pipe + curling smoke!
		_ellipse(img, 64, 75, 16, 5, hair)
		_line(img, 70, 78, 92, 83, Color(0.45, 0.28, 0.14), 3) # Pipe stem
		_rect(img, 90, 73, 10, 13, Color(0.88, 0.74, 0.34)) # Corncob bowl
		_ellipse(img, 95, 73, 5, 2, Color(0.98, 0.48, 0.16)) # Warm ember!
		_ellipse(img, 98, 60, 6, 5, Color(0.92, 0.92, 0.96, 0.42))
		_ellipse(img, 104, 46, 9, 7, Color(0.92, 0.92, 0.96, 0.32))
		_ellipse(img, 100, 30, 11, 8, Color(0.92, 0.92, 0.96, 0.22))
	elif npc_id == "gus" or npc_id == "smiley":
		_ellipse(img, 64, 75, 12, 4, hair)
	elif npc_id == "pete":
		_ellipse(img, 64, 83, 19, 14, hair)
	elif npc_id == "parson":
		_ellipse(img, 64, 85, 14, 9, hair)

	# Gilded portrait inner border
	for i in range(sz):
		for b in range(3):
			img.set_pixel(i, b, Color(0.80, 0.62, 0.28))
			img.set_pixel(i, sz - 1 - b, Color(0.80, 0.62, 0.28))
			img.set_pixel(b, i, Color(0.80, 0.62, 0.28))
			img.set_pixel(sz - 1 - b, i, Color(0.80, 0.62, 0.28))

	var tex := ImageTexture.create_from_image(img)
	_cache[npc_id] = tex
	return tex

static func _blend(img: Image, x: int, y: int, col: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	if col.a >= 0.99:
		img.set_pixel(x, y, col)
	else:
		var dst := img.get_pixel(x, y)
		img.set_pixel(x, y, dst.lerp(Color(col.r, col.g, col.b, 1.0), col.a))

static func _ellipse(img: Image, cx: int, cy: int, rx: int, ry: int, col: Color) -> void:
	for y in range(cy - ry, cy + ry + 1):
		for x in range(cx - rx, cx + rx + 1):
			var nx := float(x - cx) / maxf(1.0, float(rx))
			var ny := float(y - cy) / maxf(1.0, float(ry))
			if nx * nx + ny * ny <= 1.0:
				_blend(img, x, y, col)

static func _shaded_oval(img: Image, cx: int, cy: int, rx: int, ry: int, col: Color) -> void:
	for y in range(cy - ry, cy + ry + 1):
		for x in range(cx - rx, cx + rx + 1):
			var nx := float(x - cx) / maxf(1.0, float(rx))
			var ny := float(y - cy) / maxf(1.0, float(ry))
			var d := nx * nx + ny * ny
			if d <= 1.0:
				var light := clampf(1.06 - (nx * 0.16 + ny * 0.14 + d * 0.18), 0.72, 1.08)
				_blend(img, x, y, Color(col.r * light, col.g * light, col.b * light, 1.0))

static func _rect(img: Image, rx: int, ry: int, rw: int, rh: int, col: Color) -> void:
	for y in range(ry, ry + rh):
		for x in range(rx, rx + rw):
			_blend(img, x, y, col)

static func _line(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color, thick: int = 2) -> void:
	var steps := maxi(1, maxi(absi(x1 - x0), absi(y1 - y0)))
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var px := int(lerpf(float(x0), float(x1), t))
		var py := int(lerpf(float(y0), float(y1), t))
		_ellipse(img, px, py, maxi(1, thick / 2), maxi(1, thick / 2), col)

static func _ring(img: Image, cx: int, cy: int, r: int, thick: int, col: Color) -> void:
	for y in range(cy - r - 1, cy + r + 2):
		for x in range(cx - r - 1, cx + r + 2):
			var d := sqrt(float((x - cx) * (x - cx) + (y - cy) * (y - cy)))
			if d >= float(r - thick) and d <= float(r):
				_blend(img, x, y, col)
