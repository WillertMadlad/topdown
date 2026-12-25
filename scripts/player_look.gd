extends Node2D

const PIXEL := 2
const WIDTH := 50
const HEIGHT := 32
const SHIFT := 8

const HAIR := Color(0.62, 0.40, 0.16)
const HAIR_LIGHT := Color(0.82, 0.60, 0.28)
const SKIN := Color(0.93, 0.72, 0.54)
const SKIN_DARK := Color(0.78, 0.52, 0.36)
const EYE := Color(0.10, 0.08, 0.08)
const TUNIC := Color(0.70, 0.52, 0.26)
const TUNIC_DARK := Color(0.52, 0.36, 0.16)
const PANTS := Color(0.42, 0.55, 0.70)
const PANTS_DARK := Color(0.30, 0.40, 0.54)
const SHOE := Color(0.46, 0.28, 0.14)
const HELM := Color(0.55, 0.36, 0.18)
const HELM_DARK := Color(0.36, 0.22, 0.10)
const HELM_RIM := Color(0.72, 0.52, 0.28)
const LEATHER := Color(0.48, 0.30, 0.16)
const LEATHER_DARK := Color(0.32, 0.18, 0.10)
const LEATHER_LIGHT := Color(0.64, 0.44, 0.24)
const CLOAK := Color(0.42, 0.36, 0.30)
const CLOAK_DARK := Color(0.28, 0.22, 0.18)
const CHIEF := Color(0.22, 0.38, 0.18)
const CHIEF_DARK := Color(0.14, 0.24, 0.12)
const GOLD := Color(0.82, 0.66, 0.28)

var sprite: Sprite2D
var shown_gear := ""
var facing := 1.0


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(PIXEL * 0.7, PIXEL * 0.7)
	add_child(sprite)
	refresh()


func _process(_delta: float) -> void:
	var player := get_parent()
	if player == null:
		return
	if _gear_key(player) != shown_gear:
		refresh()
	if player.velocity.x < -1.0:
		facing = -1.0
	elif player.velocity.x > 1.0:
		facing = 1.0
	scale.x = facing
	var pixel_pos: Vector2 = player.global_position.round()
	global_position = pixel_pos


func refresh() -> void:
	var player := get_parent()
	var gear := ""
	if player != null:
		gear = _gear_key(player)
	if sprite.texture != null and gear == shown_gear:
		return
	shown_gear = gear
	sprite.texture = ImageTexture.create_from_image(_paint(player))


func _gear_key(player: Node) -> String:
	var parts: PackedStringArray = []
	for slot in ["weapon", "shield", "helm", "body", "legs", "gloves", "boots"]:
		parts.append(str(player.equipped.get(slot, "")))
	return "|".join(parts)


func _slot(player: Node, slot: String) -> String:
	if player == null:
		return ""
	return str(player.equipped.get(slot, ""))


func _paint(player: Node) -> Image:
	var image := Image.create(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_draw_body(image)
	_draw_legs(image, _slot(player, "legs"))
	_draw_boots(image, _slot(player, "boots"))
	_draw_armor(image, _slot(player, "body"))
	_draw_gloves(image, _slot(player, "gloves"))
	if _slot(player, "helm") != "":
		_draw_helm(image)
	_draw_shield(image, _slot(player, "shield"))
	_draw_weapon(image, _slot(player, "weapon"))
	return image


func _draw_body(image: Image) -> void:
	_rect(image, 9, 2, 10, 2, HAIR)
	_rect(image, 7, 4, 14, 4, HAIR)
	_rect(image, 10, 2, 7, 1, HAIR_LIGHT)
	_rect(image, 8, 6, 3, 2, HAIR)
	_rect(image, 17, 6, 3, 2, HAIR)
	_rect(image, 8, 8, 12, 7, SKIN)
	_rect(image, 7, 9, 1, 4, SKIN)
	_rect(image, 20, 9, 1, 4, SKIN)
	_rect(image, 8, 14, 12, 1, SKIN_DARK)
	_rect(image, 11, 10, 2, 2, EYE)
	_rect(image, 16, 10, 2, 2, EYE)
	_rect(image, 13, 13, 3, 1, SKIN_DARK)
	_rect(image, 12, 15, 4, 2, SKIN)
	_rect(image, 8, 17, 12, 8, TUNIC)
	_rect(image, 8, 17, 12, 1, TUNIC_DARK)
	_rect(image, 13, 18, 2, 5, TUNIC_DARK)
	_rect(image, 6, 18, 2, 6, TUNIC)
	_rect(image, 20, 18, 2, 6, TUNIC)
	_rect(image, 6, 23, 2, 2, SKIN)
	_rect(image, 20, 23, 2, 2, SKIN)
	_rect(image, 9, 25, 4, 4, PANTS)
	_rect(image, 15, 25, 4, 4, PANTS)
	_rect(image, 9, 25, 4, 1, PANTS_DARK)
	_rect(image, 15, 25, 4, 1, PANTS_DARK)
	_rect(image, 8, 29, 5, 2, SHOE)
	_rect(image, 15, 29, 5, 2, SHOE)


func _draw_legs(image: Image, legs_id: String) -> void:
	if legs_id == "":
		return
	_rect(image, 8, 25, 5, 4, LEATHER)
	_rect(image, 15, 25, 5, 4, LEATHER)
	_rect(image, 8, 25, 5, 1, LEATHER_DARK)
	_rect(image, 15, 25, 5, 1, LEATHER_DARK)
	_rect(image, 9, 27, 3, 1, LEATHER_LIGHT)
	_rect(image, 16, 27, 3, 1, LEATHER_LIGHT)


func _draw_boots(image: Image, boots_id: String) -> void:
	if boots_id == "":
		return
	_rect(image, 8, 27, 5, 4, LEATHER_DARK)
	_rect(image, 15, 27, 5, 4, LEATHER_DARK)
	_rect(image, 8, 27, 5, 1, LEATHER)
	_rect(image, 15, 27, 5, 1, LEATHER)
	_rect(image, 7, 29, 6, 2, LEATHER_DARK)
	_rect(image, 15, 29, 6, 2, LEATHER_DARK)


func _draw_armor(image: Image, body_id: String) -> void:
	if body_id == "leather_body":
		_rect(image, 7, 17, 14, 8, LEATHER)
		_rect(image, 7, 17, 14, 1, LEATHER_DARK)
		_rect(image, 13, 18, 2, 6, LEATHER_DARK)
		_rect(image, 6, 18, 2, 5, LEATHER)
		_rect(image, 20, 18, 2, 5, LEATHER)
		_rect(image, 8, 23, 12, 1, LEATHER_LIGHT)
	elif body_id == "torn_cloak":
		_rect(image, 6, 16, 16, 8, CLOAK)
		_rect(image, 5, 18, 2, 7, CLOAK_DARK)
		_rect(image, 21, 18, 2, 6, CLOAK)
		_rect(image, 7, 24, 3, 2, CLOAK_DARK)
		_rect(image, 12, 24, 2, 3, CLOAK)
		_rect(image, 17, 24, 3, 1, CLOAK_DARK)
		_rect(image, 8, 17, 12, 1, CLOAK_DARK)
	elif body_id == "chiefs_vest":
		_rect(image, 7, 17, 14, 8, CHIEF)
		_rect(image, 7, 17, 14, 1, CHIEF_DARK)
		_rect(image, 13, 18, 2, 6, GOLD)
		_rect(image, 6, 18, 2, 5, CHIEF)
		_rect(image, 20, 18, 2, 5, CHIEF)
		_rect(image, 8, 23, 12, 1, GOLD)
	elif body_id != "":
		_rect(image, 7, 17, 14, 8, LEATHER)


func _draw_gloves(image: Image, gloves_id: String) -> void:
	if gloves_id == "":
		return
	_rect(image, 5, 22, 3, 3, LEATHER)
	_rect(image, 20, 22, 3, 3, LEATHER)
	_rect(image, 5, 22, 3, 1, LEATHER_LIGHT)
	_rect(image, 20, 22, 3, 1, LEATHER_LIGHT)


func _draw_helm(image: Image) -> void:
	_rect(image, 9, 1, 10, 2, HELM)
	_rect(image, 7, 3, 14, 5, HELM)
	_rect(image, 10, 1, 6, 1, HELM_RIM)
	_rect(image, 6, 7, 16, 2, HELM_DARK)
	_rect(image, 6, 8, 2, 4, HELM)
	_rect(image, 20, 8, 2, 4, HELM)
	_rect(image, 12, 4, 4, 1, HELM_RIM)


func _draw_shield(image: Image, shield_id: String) -> void:
	if shield_id == "":
		return
	var face := Color(0.62, 0.42, 0.20)
	var rim := Color(0.38, 0.24, 0.12)
	var boss := Color(0.78, 0.62, 0.28)
	if shield_id == "iron_shield":
		face = Color(0.62, 0.66, 0.70)
		rim = Color(0.32, 0.36, 0.40)
		boss = Color(0.82, 0.84, 0.86)
	_rect(image, 1, 18, 6, 8, rim)
	_rect(image, 2, 17, 4, 10, rim)
	_rect(image, 2, 19, 4, 6, face)
	_rect(image, 3, 18, 2, 8, face)
	_rect(image, 3, 21, 2, 2, boss)


func _draw_weapon(image: Image, weapon_id: String) -> void:
	if weapon_id == "":
		return
	var blade := Color(0.72, 0.76, 0.80)
	var edge := Color(0.42, 0.52, 0.62)
	var guard := Color(0.32, 0.34, 0.38)
	var grip := Color(0.28, 0.20, 0.14)
	var length := 14
	var thick := 3
	var y := 22
	if weapon_id == "wooden_sword":
		blade = Color(0.74, 0.54, 0.28)
		edge = Color(0.50, 0.34, 0.16)
		guard = Color(0.42, 0.28, 0.12)
		grip = Color(0.34, 0.22, 0.12)
		length = 11
		thick = 2
	elif weapon_id == "bandit_knife":
		blade = Color(0.66, 0.68, 0.70)
		edge = Color(0.34, 0.36, 0.38)
		guard = Color(0.28, 0.22, 0.16)
		grip = Color(0.22, 0.16, 0.12)
		length = 6
		thick = 2
		y = 23
	elif weapon_id == "greatsword":
		blade = Color(0.80, 0.82, 0.86)
		edge = Color(0.42, 0.50, 0.60)
		guard = Color(0.62, 0.48, 0.20)
		grip = Color(0.30, 0.18, 0.10)
		length = 16
		thick = 4
		y = 21
	_rect(image, 20, y + 1, 3, 2, grip)
	_rect(image, 22, y - 1, 2, thick + 2, guard)
	_rect(image, 24, y, length, thick, blade)
	_rect(image, 24, y, length, 1, Color(blade.r + 0.08, blade.g + 0.08, blade.b + 0.08))
	_rect(image, 24, y + thick - 1, length, 1, edge)
	_rect(image, 24 + length - 1, y + 1, 1, maxi(thick - 1, 1), edge)


func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			var draw_x := px + SHIFT
			if draw_x < 0 or py < 0 or draw_x >= WIDTH or py >= HEIGHT:
				continue
			image.set_pixel(draw_x, py, color)
