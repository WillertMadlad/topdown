extends RefCounted

const OUTLINE := Color(0.05, 0.12, 0.07)
const PINE_DARK := Color(0.08, 0.28, 0.14)
const PINE_MID := Color(0.14, 0.42, 0.20)
const PINE_LIGHT := Color(0.28, 0.58, 0.28)
const TRUNK := Color(0.42, 0.24, 0.12)
const TRUNK_DARK := Color(0.26, 0.14, 0.08)
const TRUNK_LIGHT := Color(0.58, 0.34, 0.16)
const GRASS := Color(0.36, 0.58, 0.22)
const GRASS_DARK := Color(0.22, 0.42, 0.16)


static func bush_texture() -> ImageTexture:
	var image := Image.create(36, 28, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var dark := Color(0.06, 0.22, 0.10)
	var mid := Color(0.13, 0.40, 0.16)
	var light := Color(0.38, 0.64, 0.20)
	var pale := Color(0.58, 0.76, 0.26)
	var berry := Color(0.76, 0.10, 0.14)
	var berry_dark := Color(0.46, 0.05, 0.09)
	var berry_light := Color(0.94, 0.32, 0.30)
	_blob(image, 18, 15, 14, 10, dark)
	_blob(image, 12, 14, 7, 6, mid)
	_blob(image, 24, 13, 8, 6, mid)
	_blob(image, 18, 10, 8, 5, mid)
	_blob(image, 9, 16, 5, 5, mid)
	_blob(image, 27, 16, 5, 5, mid)
	_blob(image, 14, 19, 6, 4, mid)
	_blob(image, 22, 19, 6, 4, mid)
	_blob(image, 13, 9, 5, 3, light)
	_blob(image, 22, 8, 5, 3, light)
	_blob(image, 18, 14, 6, 4, light)
	_blob(image, 10, 13, 3, 2, light)
	_blob(image, 26, 12, 3, 2, light)
	_blob(image, 17, 11, 3, 2, pale)
	_blob(image, 23, 13, 2, 2, pale)
	_berries(image, 15, 6, berry, berry_dark, berry_light)
	_berries(image, 7, 12, berry, berry_dark, berry_light)
	_berries(image, 23, 11, berry, berry_dark, berry_light)
	_berries(image, 12, 17, berry, berry_dark, berry_light)
	_berries(image, 21, 18, berry, berry_dark, berry_light)
	_outline(image)
	return ImageTexture.create_from_image(image)


static func pine_texture() -> ImageTexture:
	var image := Image.create(28, 46, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_pine_bough(image, 13, 2, 3)
	_pine_bough(image, 13, 8, 6)
	_pine_bough(image, 13, 15, 8)
	_pine_bough(image, 13, 22, 10)
	_pine_bough(image, 13, 29, 12)
	_rect(image, 12, 36, 4, 8, TRUNK_DARK)
	_rect(image, 13, 36, 2, 8, TRUNK)
	_rect(image, 13, 37, 1, 6, TRUNK_LIGHT)
	_outline(image)
	return ImageTexture.create_from_image(image)


static func oak_texture(variant: int) -> ImageTexture:
	var image := Image.create(40, 44, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var dark := Color(0.10, 0.32, 0.14)
	var mid := Color(0.18, 0.46, 0.20)
	var light := Color(0.34, 0.62, 0.28)
	if variant == 1:
		dark = Color(0.08, 0.28, 0.13)
		mid = Color(0.14, 0.40, 0.18)
		light = Color(0.26, 0.54, 0.24)
	elif variant == 2:
		dark = Color(0.12, 0.34, 0.14)
		mid = Color(0.22, 0.50, 0.20)
		light = Color(0.40, 0.66, 0.28)
	elif variant == 3:
		dark = Color(0.16, 0.38, 0.12)
		mid = Color(0.36, 0.58, 0.18)
		light = Color(0.62, 0.76, 0.28)
	_blob(image, 15, 16, 10, 8, mid)
	_blob(image, 24, 15, 10, 8, mid)
	_blob(image, 19, 11, 8, 7, mid)
	_blob(image, 11, 17, 6, 5, mid)
	_blob(image, 29, 18, 6, 5, mid)
	_blob(image, 20, 20, 11, 6, dark)
	_blob(image, 14, 12, 5, 4, light)
	_blob(image, 21, 9, 4, 3, light)
	_blob(image, 9, 16, 3, 3, mid)
	_blob(image, 31, 16, 3, 3, mid)
	_blob(image, 17, 7, 3, 2, light)
	if variant >= 2:
		_blob(image, 25, 16, 4, 4, dark)
		_blob(image, 14, 19, 4, 3, dark)
		_blob(image, 22, 18, 3, 3, dark)
	if variant == 3:
		_blob(image, 18, 8, 4, 3, light)
		_blob(image, 27, 12, 3, 3, light)
	for step in range(12):
		var trunk_x := 17 + int(step / 4)
		_put(image, trunk_x, 26 + step, TRUNK_DARK)
		_put(image, trunk_x + 1, 26 + step, TRUNK)
		_put(image, trunk_x + 2, 26 + step, TRUNK)
		_put(image, trunk_x + 1, 26 + step, TRUNK_LIGHT)
	_outline(image)
	return ImageTexture.create_from_image(image)


static func _berries(image: Image, x: int, y: int, berry: Color, dark: Color, light: Color) -> void:
	_put(image, x + 1, y, light)
	_put(image, x + 2, y, berry)
	_put(image, x + 3, y, dark)
	_put(image, x, y + 1, berry)
	_put(image, x + 1, y + 1, light)
	_put(image, x + 2, y + 1, berry)
	_put(image, x + 3, y + 1, berry)
	_put(image, x + 4, y + 1, dark)
	_put(image, x, y + 2, dark)
	_put(image, x + 1, y + 2, berry)
	_put(image, x + 2, y + 2, light)
	_put(image, x + 3, y + 2, berry)
	_put(image, x + 4, y + 2, dark)
	_put(image, x + 1, y + 3, berry)
	_put(image, x + 2, y + 3, berry)
	_put(image, x + 3, y + 3, dark)
	_put(image, x + 2, y + 4, dark)


static func _pine_bough(image: Image, cx: int, top: int, half: int) -> void:
	for row in range(7):
		var width := 1 + int(float(row) / 6.0 * float(half))
		var y := top + row
		for x in range(cx - width, cx + width + 1):
			var color := PINE_MID
			if x < cx - width + 2:
				color = PINE_LIGHT
			elif x > cx + width - 2 or row > 4:
				color = PINE_DARK
			_put(image, x, y, color)
		if row >= 4:
			_put(image, cx - width - 1, y, PINE_DARK)
			_put(image, cx + width + 1, y - 1, PINE_MID)
			_put(image, cx + width + 2, y, PINE_DARK)


static func _blob(image: Image, cx: int, cy: int, rx: int, ry: int, color: Color) -> void:
	for y in range(cy - ry, cy + ry + 1):
		for x in range(cx - rx, cx + rx + 1):
			var dx := float(x - cx) / float(rx)
			var dy := float(y - cy) / float(ry)
			if dx * dx + dy * dy <= 1.0:
				_put(image, x, y, color)


static func _outline(image: Image) -> void:
	var copy := image.duplicate()
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if copy.get_pixel(x, y).a > 0.0:
				continue
			if _near_solid(copy, x, y):
				image.set_pixel(x, y, OUTLINE)


static func _near_solid(image: Image, x: int, y: int) -> bool:
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			if ox == 0 and oy == 0:
				continue
			var px := x + ox
			var py := y + oy
			if px < 0 or py < 0 or px >= image.get_width() or py >= image.get_height():
				continue
			if image.get_pixel(px, py).a > 0.0:
				return true
	return false


static func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			_put(image, px, py, color)


static func _put(image: Image, x: int, y: int, color: Color) -> void:
	if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
		return
	image.set_pixel(x, y, color)
