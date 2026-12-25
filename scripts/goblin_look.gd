extends Node2D

const PIXEL := 2
const WIDTH := 48
const HEIGHT := 36
const SIZE := 0.49

@export var chief := false

const SKIN := Color(0.42, 0.68, 0.30)
const SKIN_DARK := Color(0.28, 0.48, 0.20)
const EAR := Color(0.50, 0.74, 0.34)
const EAR_DARK := Color(0.32, 0.52, 0.22)
const EYE := Color(0.96, 0.86, 0.22)
const PUPIL := Color(0.10, 0.10, 0.06)
const CLOTH := Color(0.40, 0.28, 0.16)
const CLOTH_DARK := Color(0.26, 0.16, 0.10)
const PANTS := Color(0.30, 0.24, 0.16)
const SHOE := Color(0.22, 0.14, 0.08)
const CLUB := Color(0.48, 0.32, 0.16)
const CLUB_DARK := Color(0.30, 0.18, 0.10)
const CROWN := Color(0.90, 0.74, 0.28)
const CHIEF_SKIN := Color(0.30, 0.50, 0.20)
const CHIEF_EAR := Color(0.36, 0.56, 0.24)
const CHIEF_CLOTH := Color(0.18, 0.28, 0.14)
const RED_EYE := Color(0.86, 0.18, 0.14)


func _ready() -> void:
	scale = Vector2(SIZE, SIZE)
	var sprite := Sprite2D.new()
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(PIXEL, PIXEL)
	sprite.texture = ImageTexture.create_from_image(_paint())
	add_child(sprite)


func _paint() -> Image:
	var image := Image.create(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var skin := CHIEF_SKIN if chief else SKIN
	var skin_dark := Color(0.18, 0.32, 0.12) if chief else SKIN_DARK
	var ear := CHIEF_EAR if chief else EAR
	var cloth := CHIEF_CLOTH if chief else CLOTH
	var eye := RED_EYE if chief else EYE
	_draw_ear(image, true, ear)
	_draw_ear(image, false, ear)
	_rect(image, 16, 8, 16, 3, skin)
	_rect(image, 14, 11, 20, 8, skin)
	_rect(image, 15, 19, 18, 2, skin_dark)
	_rect(image, 18, 13, 3, 3, eye)
	_rect(image, 27, 13, 3, 3, eye)
	_rect(image, 19, 14, 2, 2, PUPIL)
	_rect(image, 28, 14, 2, 2, PUPIL)
	_rect(image, 21, 17, 6, 1, skin_dark)
	_rect(image, 22, 18, 4, 1, Color(0.45, 0.12, 0.12))
	_rect(image, 20, 21, 4, 2, skin)
	_rect(image, 15, 23, 18, 7, cloth)
	_rect(image, 15, 23, 18, 1, CLOTH_DARK)
	_rect(image, 12, 24, 3, 5, cloth)
	_rect(image, 33, 24, 3, 5, cloth)
	_rect(image, 12, 28, 3, 2, skin)
	_rect(image, 33, 28, 3, 2, skin)
	_rect(image, 17, 30, 5, 3, PANTS)
	_rect(image, 26, 30, 5, 3, PANTS)
	_rect(image, 16, 33, 6, 2, SHOE)
	_rect(image, 26, 33, 6, 2, SHOE)
	if chief:
		_rect(image, 17, 5, 14, 2, CROWN)
		_rect(image, 17, 3, 2, 4, CROWN)
		_rect(image, 23, 2, 2, 5, CROWN)
		_rect(image, 29, 3, 2, 4, CROWN)
		_rect(image, 18, 26, 12, 1, CROWN)
		_rect(image, 35, 22, 3, 9, CLUB_DARK)
		_rect(image, 34, 20, 6, 4, CLUB)
		_rect(image, 35, 21, 4, 1, Color(0.62, 0.44, 0.22))
	else:
		_rect(image, 35, 24, 2, 8, CLUB_DARK)
		_rect(image, 34, 22, 5, 3, CLUB)
	return image


func _draw_ear(image: Image, left: bool, ear: Color) -> void:
	if left:
		_triangle(image, Vector2(2, 7), Vector2(15, 10), Vector2(15, 17), ear)
		_triangle(image, Vector2(6, 9), Vector2(14, 11), Vector2(14, 15), EAR_DARK)
	else:
		_triangle(image, Vector2(45, 7), Vector2(32, 10), Vector2(32, 17), ear)
		_triangle(image, Vector2(41, 9), Vector2(33, 11), Vector2(33, 15), EAR_DARK)


func _triangle(image: Image, a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var min_x := int(floor(minf(a.x, minf(b.x, c.x))))
	var max_x := int(ceil(maxf(a.x, maxf(b.x, c.x))))
	var min_y := int(floor(minf(a.y, minf(b.y, c.y))))
	var max_y := int(ceil(maxf(a.y, maxf(b.y, c.y))))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if _inside_triangle(Vector2(x + 0.5, y + 0.5), a, b, c):
				if x < 0 or y < 0 or x >= WIDTH or y >= HEIGHT:
					continue
				image.set_pixel(x, y, color)


func _inside_triangle(point: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var d1 := _edge(point, a, b)
	var d2 := _edge(point, b, c)
	var d3 := _edge(point, c, a)
	var has_neg := d1 < 0.0 or d2 < 0.0 or d3 < 0.0
	var has_pos := d1 > 0.0 or d2 > 0.0 or d3 > 0.0
	return not (has_neg and has_pos)


func _edge(point: Vector2, a: Vector2, b: Vector2) -> float:
	return (point.x - b.x) * (a.y - b.y) - (a.x - b.x) * (point.y - b.y)


func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			if px < 0 or py < 0 or px >= WIDTH or py >= HEIGHT:
				continue
			image.set_pixel(px, py, color)
