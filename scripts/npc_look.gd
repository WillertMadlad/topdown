extends Node2D

const PIXEL := 2
const WIDTH := 50
const HEIGHT := 32

@export var role := "shop"

const SKIN := Color(0.93, 0.72, 0.54)
const SKIN_DARK := Color(0.78, 0.52, 0.36)
const EYE := Color(0.10, 0.08, 0.08)
const SHOE := Color(0.36, 0.22, 0.12)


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
	var hair := Color(0.42, 0.28, 0.16)
	var cloth := Color(0.28, 0.40, 0.62)
	var cloth_dark := Color(0.18, 0.26, 0.42)
	var pants := Color(0.24, 0.22, 0.28)
	if role == "inn":
		hair = Color(0.55, 0.32, 0.16)
		cloth = Color(0.62, 0.28, 0.22)
		cloth_dark = Color(0.42, 0.16, 0.14)
		pants = Color(0.28, 0.22, 0.18)
	elif role == "guild":
		hair = Color(0.52, 0.28, 0.16)
		cloth = Color(0.40, 0.22, 0.38)
		cloth_dark = Color(0.28, 0.14, 0.26)
	elif role == "dungeon":
		hair = Color(0.28, 0.22, 0.16)
		cloth = Color(0.36, 0.28, 0.18)
		cloth_dark = Color(0.22, 0.16, 0.10)
		pants = Color(0.22, 0.18, 0.14)
	elif role == "nurse":
		hair = Color(0.46, 0.30, 0.20)
		cloth = Color(0.88, 0.92, 0.94)
		cloth_dark = Color(0.62, 0.70, 0.76)
		pants = Color(0.42, 0.46, 0.52)
	elif role.begins_with("rescuer_"):
		var entry: Dictionary = preload("res://scripts/rescuers.gd").get_rescuer(role.substr(8))
		if not entry.is_empty():
			hair = Color(entry.get("hair", hair))
			cloth = Color(entry.get("cloth", cloth))
			cloth_dark = Color(entry.get("cloth_dark", cloth_dark))
			pants = Color(entry.get("pants", pants))
	_rect(image, 9, 2, 10, 2, hair)
	_rect(image, 7, 4, 14, 4, hair)
	_rect(image, 8, 6, 3, 2, hair)
	_rect(image, 17, 6, 3, 2, hair)
	_rect(image, 8, 8, 12, 7, SKIN)
	_rect(image, 7, 9, 1, 4, SKIN)
	_rect(image, 20, 9, 1, 4, SKIN)
	_rect(image, 8, 14, 12, 1, SKIN_DARK)
	_rect(image, 11, 10, 2, 2, EYE)
	_rect(image, 16, 10, 2, 2, EYE)
	_rect(image, 13, 13, 3, 1, SKIN_DARK)
	_rect(image, 12, 15, 4, 2, SKIN)
	_rect(image, 8, 17, 12, 8, cloth)
	_rect(image, 8, 17, 12, 1, cloth_dark)
	_rect(image, 13, 18, 2, 5, cloth_dark)
	_rect(image, 6, 18, 2, 6, cloth)
	_rect(image, 20, 18, 2, 6, cloth)
	_rect(image, 6, 23, 2, 2, SKIN)
	_rect(image, 20, 23, 2, 2, SKIN)
	if role == "guild":
		_rect(image, 6, 8, 2, 9, hair)
		_rect(image, 20, 8, 2, 9, hair)
		_rect(image, 8, 24, 12, 1, cloth_dark)
		_rect(image, 8, 25, 12, 4, cloth)
		_rect(image, 7, 27, 14, 2, cloth)
	else:
		_rect(image, 9, 25, 4, 4, pants)
		_rect(image, 15, 25, 4, 4, pants)
	_rect(image, 8, 29, 5, 2, SHOE)
	_rect(image, 15, 29, 5, 2, SHOE)
	if role == "nurse":
		_rect(image, 8, 1, 12, 5, Color(0.94, 0.96, 0.98))
		_rect(image, 12, 0, 4, 3, Color(0.80, 0.28, 0.28))
	return image


func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			if px < 0 or py < 0 or px >= WIDTH or py >= HEIGHT:
				continue
			image.set_pixel(px, py, color)
