extends Node2D

const PIXEL := 2
const WIDTH := 40
const HEIGHT := 36

@export var tier := 1

const BONE := Color(0.90, 0.88, 0.80)
const BONE_DARK := Color(0.62, 0.60, 0.54)
const SOCKET := Color(0.08, 0.08, 0.10)
const RED := Color(0.82, 0.16, 0.14)
const RUST := Color(0.55, 0.42, 0.28)
const STEEL := Color(0.62, 0.66, 0.72)
const STEEL_DARK := Color(0.34, 0.36, 0.42)
const GOLD := Color(0.86, 0.70, 0.28)
const CLOTH := Color(0.28, 0.16, 0.18)
const CLOTH_DARK := Color(0.16, 0.08, 0.10)
const CAPE := Color(0.22, 0.10, 0.28)
const CAPE_DARK := Color(0.12, 0.06, 0.16)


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
	var eye := RED if tier >= 4 else SOCKET
	if tier >= 6:
		_rect(image, 8, 12, 24, 16, CAPE)
		_rect(image, 8, 12, 24, 2, CAPE_DARK)
	elif tier >= 5:
		_rect(image, 9, 13, 22, 14, CLOTH)
		_rect(image, 9, 13, 22, 2, CLOTH_DARK)
	_rect(image, 14, 3, 12, 10, BONE)
	_rect(image, 14, 12, 12, 2, BONE_DARK)
	_rect(image, 16, 6, 3, 3, eye)
	_rect(image, 22, 6, 3, 3, eye)
	_rect(image, 19, 10, 2, 2, BONE_DARK)
	_rect(image, 15, 14, 10, 2, BONE)
	_rect(image, 16, 16, 8, 8, BONE)
	_rect(image, 17, 18, 6, 1, BONE_DARK)
	_rect(image, 17, 21, 6, 1, BONE_DARK)
	_rect(image, 12, 16, 3, 8, BONE)
	_rect(image, 25, 16, 3, 8, BONE)
	_rect(image, 11, 23, 3, 3, BONE_DARK)
	_rect(image, 26, 23, 3, 3, BONE_DARK)
	_rect(image, 16, 24, 3, 7, BONE)
	_rect(image, 21, 24, 3, 7, BONE)
	_rect(image, 15, 31, 5, 3, BONE_DARK)
	_rect(image, 21, 31, 5, 3, BONE_DARK)
	if tier == 1:
		_rect(image, 28, 18, 2, 10, RUST)
		_rect(image, 27, 16, 4, 3, BONE_DARK)
	elif tier == 2:
		_rect(image, 28, 14, 2, 12, STEEL)
		_rect(image, 27, 24, 4, 2, RUST)
		_rect(image, 13, 15, 14, 2, RUST)
		_rect(image, 8, 16, 4, 8, STEEL)
	elif tier == 3:
		_rect(image, 13, 4, 14, 3, STEEL)
		_rect(image, 14, 15, 12, 8, STEEL)
		_rect(image, 15, 16, 10, 6, STEEL_DARK)
		_rect(image, 8, 16, 4, 8, STEEL)
		_rect(image, 28, 14, 2, 12, STEEL)
		_rect(image, 27, 24, 4, 2, GOLD)
	elif tier == 4:
		_rect(image, 12, 3, 16, 4, STEEL_DARK)
		_rect(image, 13, 15, 14, 9, STEEL_DARK)
		_rect(image, 15, 17, 10, 5, Color(0.18, 0.16, 0.20))
		_rect(image, 7, 16, 5, 9, STEEL_DARK)
		_rect(image, 28, 12, 3, 14, STEEL)
		_rect(image, 27, 24, 5, 2, RED)
	elif tier == 5:
		_rect(image, 13, 1, 14, 3, GOLD)
		_rect(image, 15, 0, 2, 2, GOLD)
		_rect(image, 23, 0, 2, 2, GOLD)
		_rect(image, 12, 15, 16, 10, STEEL)
		_rect(image, 14, 17, 12, 6, STEEL_DARK)
		_rect(image, 28, 10, 3, 16, STEEL)
		_rect(image, 26, 24, 7, 3, GOLD)
	else:
		_rect(image, 12, 1, 16, 4, GOLD)
		_rect(image, 18, 0, 4, 2, RED)
		_rect(image, 12, 15, 16, 10, STEEL_DARK)
		_rect(image, 14, 17, 12, 6, Color(0.16, 0.12, 0.18))
		_rect(image, 28, 9, 3, 18, STEEL)
		_rect(image, 26, 25, 8, 3, GOLD)
		_rect(image, 6, 15, 5, 10, STEEL_DARK)
	return image


func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			if px < 0 or py < 0 or px >= WIDTH or py >= HEIGHT:
				continue
			image.set_pixel(px, py, color)
