extends Node2D

const PIXEL := 2
const WIDTH := 40
const HEIGHT := 32

const HOOD := Color(0.55, 0.16, 0.14)
const HOOD_DARK := Color(0.34, 0.10, 0.10)
const SKIN := Color(0.86, 0.64, 0.46)
const SKIN_DARK := Color(0.68, 0.46, 0.32)
const EYE := Color(0.10, 0.08, 0.08)
const COAT := Color(0.62, 0.20, 0.18)
const COAT_DARK := Color(0.40, 0.12, 0.12)
const PANTS := Color(0.28, 0.24, 0.22)
const BOOT := Color(0.18, 0.14, 0.12)
const BLADE := Color(0.70, 0.72, 0.74)
const GRIP := Color(0.28, 0.18, 0.12)


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(PIXEL * 0.7, PIXEL * 0.7)
	sprite.texture = ImageTexture.create_from_image(_paint())
	add_child(sprite)


func _paint() -> Image:
	var image := Image.create(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_rect(image, 12, 2, 16, 3, HOOD)
	_rect(image, 10, 5, 20, 6, HOOD)
	_rect(image, 11, 3, 8, 1, Color(0.70, 0.24, 0.20))
	_rect(image, 10, 10, 3, 6, HOOD_DARK)
	_rect(image, 27, 10, 3, 6, HOOD_DARK)
	_rect(image, 13, 8, 14, 8, SKIN)
	_rect(image, 13, 15, 14, 1, SKIN_DARK)
	_rect(image, 16, 10, 2, 2, EYE)
	_rect(image, 22, 10, 2, 2, EYE)
	_rect(image, 18, 13, 4, 1, SKIN_DARK)
	_rect(image, 12, 16, 16, 2, HOOD)
	_rect(image, 11, 18, 18, 8, COAT)
	_rect(image, 11, 18, 18, 1, COAT_DARK)
	_rect(image, 19, 19, 2, 6, COAT_DARK)
	_rect(image, 8, 19, 3, 6, COAT)
	_rect(image, 29, 19, 3, 6, COAT)
	_rect(image, 8, 24, 3, 2, SKIN)
	_rect(image, 29, 24, 3, 2, SKIN)
	_rect(image, 13, 26, 5, 3, PANTS)
	_rect(image, 22, 26, 5, 3, PANTS)
	_rect(image, 12, 29, 6, 2, BOOT)
	_rect(image, 22, 29, 6, 2, BOOT)
	_rect(image, 31, 23, 2, 3, GRIP)
	_rect(image, 33, 22, 1, 4, Color(0.42, 0.42, 0.44))
	_rect(image, 34, 23, 5, 2, BLADE)
	_rect(image, 34, 24, 5, 1, Color(0.42, 0.44, 0.46))
	return image


func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			if px < 0 or py < 0 or px >= WIDTH or py >= HEIGHT:
				continue
			image.set_pixel(px, py, color)
