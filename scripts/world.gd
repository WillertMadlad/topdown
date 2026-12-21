extends Node2D

const MAP_SIZE := Vector2(960, 640)
const WALL_THICKNESS := 32.0

const ROAD_COLOR := Color(0.62, 0.54, 0.36)
const ROAD_EDGE := Color(0.42, 0.36, 0.26)
const HOUSE_WALL := Color(0.73, 0.66, 0.52)
const HOUSE_FLOOR := Color(0.5, 0.36, 0.22)
const HOUSE_DOOR := Color(0.36, 0.22, 0.14)
const ROOF_COLOR := Color(0.62, 0.24, 0.2)

func _ready() -> void:
	_add_ground()
	_add_meadow()
	_add_roads()
	_add_house()
	_add_bed()
	_add_shop()
	_add_borders()
	_add_wall(Rect2(180, 140, 140, 48))
	_add_wall(Rect2(560, 200, 48, 200))
	_add_wall(Rect2(280, 420, 220, 40))
	_add_hint()
	var Save = preload("res://scripts/save_game.gd")
	if Save.load_on_start:
		Save.load_on_start = false
		Save.apply_slot(get_node("Player"), Save.pending_slot)
	_add_clock()


func _add_roads() -> void:
	_add_road(Rect2(40, 500, 880, 56))
	_add_road(Rect2(640, 186, 48, 370))


func _add_road(area: Rect2) -> void:
	_add_patch(area, ROAD_EDGE)
	_add_patch(Rect2(area.position.x + 6, area.position.y + 6, area.size.x - 12, area.size.y - 12), ROAD_COLOR)


func _add_house() -> void:
	var bounds := Rect2(564, 36, 200, 150)
	_add_patch(Rect2(582, 54, 164, 114), HOUSE_FLOOR)
	_add_patch(Rect2(640, 168, 48, 18), HOUSE_DOOR)
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 54, 18, 114), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 18, 54, 18, 114), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 168, 76, 18), HOUSE_WALL)
	_add_wall(Rect2(688, 168, 76, 18), HOUSE_WALL)

	var roof := Polygon2D.new()
	roof.color = ROOF_COLOR
	roof.z_index = 2
	roof.polygon = PackedVector2Array([
		Vector2(544, 78),
		Vector2(664, 8),
		Vector2(784, 78),
	])
	add_child(roof)
	_add_patch(Rect2(700, 78, 22, 28), Color(0.45, 0.62, 0.78))
	_add_patch(Rect2(748, 20, 16, 28), Color(0.42, 0.28, 0.24))


func _add_meadow() -> void:
	_add_patch(Rect2(40, 80, 220, 90), Color(0.2, 0.46, 0.24))
	_add_patch(Rect2(300, 40, 180, 70), Color(0.18, 0.42, 0.22))
	_add_patch(Rect2(40, 360, 160, 80), Color(0.22, 0.48, 0.26))
	_add_patch(Rect2(760, 360, 150, 90), Color(0.2, 0.45, 0.24))
	_add_pond(Vector2(280, 450))
	for spot in [Vector2(90, 120), Vector2(210, 250), Vector2(340, 180), Vector2(860, 140), Vector2(800, 430), Vector2(200, 430), Vector2(480, 90)]:
		_add_tree(spot)
	for flower in [Vector2(230, 200), Vector2(300, 330), Vector2(300, 360), Vector2(520, 460), Vector2(880, 240), Vector2(430, 580), Vector2(720, 400)]:
		_add_flower(flower)
	_add_fence()


func _add_pond(center: Vector2) -> void:
	_add_patch(Rect2(center.x - 46, center.y - 28, 92, 56), Color(0.2, 0.42, 0.58))
	_add_patch(Rect2(center.x - 28, center.y - 16, 50, 28), Color(0.45, 0.7, 0.82))


func _add_tree(origin: Vector2) -> void:
	_add_wall(Rect2(origin.x - 6, origin.y + 8, 12, 22), Color(0.38, 0.26, 0.16))
	var canopy := Polygon2D.new()
	canopy.color = Color(0.12, 0.42, 0.22)
	canopy.z_index = 3
	canopy.polygon = PackedVector2Array([
		origin + Vector2(0, -28),
		origin + Vector2(26, 6),
		origin + Vector2(12, 10),
		origin + Vector2(0, 4),
		origin + Vector2(-12, 10),
		origin + Vector2(-26, 6),
	])
	add_child(canopy)


func _add_flower(origin: Vector2) -> void:
	var bloom := Polygon2D.new()
	bloom.color = Color(0.86, 0.45, 0.55)
	bloom.polygon = PackedVector2Array([
		origin + Vector2(0, -5),
		origin + Vector2(5, 0),
		origin + Vector2(0, 5),
		origin + Vector2(-5, 0),
	])
	add_child(bloom)


func _add_fence() -> void:
	var wood := Color(0.55, 0.4, 0.24)
	_add_wall(Rect2(520, 210, 110, 10), wood)
	_add_wall(Rect2(700, 210, 90, 10), wood)
	_add_wall(Rect2(520, 210, 10, 70), wood)
	_add_wall(Rect2(780, 210, 10, 70), wood)


func _add_bed() -> void:
	var frame := Color(0.34, 0.2, 0.12)
	var post := Color(0.24, 0.14, 0.08)
	_add_patch(Rect2(592, 86, 62, 50), frame)
	_add_patch(Rect2(592, 80, 62, 14), Color(0.4, 0.24, 0.14))
	_add_patch(Rect2(592, 128, 62, 8), frame)
	_add_patch(Rect2(600, 96, 46, 28), Color(0.9, 0.86, 0.76))
	_add_patch(Rect2(604, 98, 38, 10), Color(0.96, 0.94, 0.9))
	_add_patch(Rect2(600, 110, 46, 14), Color(0.62, 0.18, 0.24))
	_add_patch(Rect2(600, 110, 46, 3), Color(0.78, 0.32, 0.36))
	for corner in [Vector2(590, 82), Vector2(646, 82), Vector2(590, 128), Vector2(646, 128)]:
		_add_patch(Rect2(corner.x, corner.y, 8, 8), post)
	var bed := Area2D.new()
	bed.name = "Bed"
	bed.position = Vector2(623, 110)
	bed.collision_layer = 0
	bed.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(70, 58)
	shape_node.shape = shape
	bed.add_child(shape_node)
	bed.set_script(load("res://scripts/bed.gd"))
	add_child(bed)


func _add_shop() -> void:
	var bounds := Rect2(32, 246, 156, 142)
	_add_patch(Rect2(46, 262, 128, 108), Color(0.46, 0.34, 0.22))
	var timber := Color(0.5, 0.34, 0.2)
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 16), timber)
	_add_wall(Rect2(bounds.position.x, 262, 14, 108), timber)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 14, 262, 14, 108), timber)
	_add_wall(Rect2(bounds.position.x, 370, 46, 18), timber)
	_add_wall(Rect2(126, 370, 62, 18), timber)
	_add_wall(Rect2(52, 286, 116, 14), Color(0.42, 0.26, 0.16))
	var roof := Polygon2D.new()
	roof.color = Color(0.28, 0.38, 0.48)
	roof.z_index = 2
	roof.polygon = PackedVector2Array([
		Vector2(20, 262),
		Vector2(110, 198),
		Vector2(200, 262),
	])
	add_child(roof)
	_add_patch(Rect2(48, 372, 28, 10), Color(0.72, 0.18, 0.18))
	_add_patch(Rect2(76, 372, 28, 10), Color(0.93, 0.9, 0.82))
	var keeper := Polygon2D.new()
	keeper.color = Color(0.25, 0.38, 0.62)
	keeper.z_index = 4
	keeper.polygon = PackedVector2Array([
		Vector2(110, 268),
		Vector2(122, 280),
		Vector2(110, 292),
		Vector2(98, 280),
	])
	add_child(keeper)
	var sign := Label.new()
	sign.text = "SHOP"
	sign.position = Vector2(78, 392)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.96, 0.86, 0.42))
	add_child(sign)
	var shop := Area2D.new()
	shop.name = "Shop"
	shop.position = Vector2(110, 328)
	shop.collision_layer = 0
	shop.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(90, 48)
	shape_node.shape = shape
	shop.add_child(shape_node)
	shop.set_script(load("res://scripts/shop.gd"))
	add_child(shop)


func _add_clock() -> void:
	var clock := CanvasLayer.new()
	clock.name = "Clock"
	clock.layer = 9
	clock.set_script(load("res://scripts/clock.gd"))
	add_child(clock)


func _add_ground() -> void:
	var ground := Polygon2D.new()
	ground.color = Color(0.16, 0.38, 0.2)
	ground.polygon = PackedVector2Array([
		Vector2.ZERO,
		Vector2(MAP_SIZE.x, 0),
		MAP_SIZE,
		Vector2(0, MAP_SIZE.y),
	])
	add_child(ground)
	move_child(ground, 0)


func _add_borders() -> void:
	var t := WALL_THICKNESS
	_add_wall(Rect2(-t, -t, MAP_SIZE.x + t * 2.0, t))
	_add_wall(Rect2(-t, MAP_SIZE.y, MAP_SIZE.x + t * 2.0, t))
	_add_wall(Rect2(-t, 0, t, MAP_SIZE.y))
	_add_wall(Rect2(MAP_SIZE.x, 0, t, MAP_SIZE.y))


func _add_patch(area: Rect2, color: Color) -> void:
	var patch := Polygon2D.new()
	patch.color = color
	patch.polygon = PackedVector2Array([
		area.position,
		area.position + Vector2(area.size.x, 0),
		area.position + area.size,
		area.position + Vector2(0, area.size.y),
	])
	add_child(patch)


func _add_wall(area: Rect2, color: Color = Color(0.32, 0.27, 0.24)) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size * 0.5

	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	shape_node.shape = shape
	body.add_child(shape_node)

	var visual := Polygon2D.new()
	var half := area.size * 0.5
	visual.color = color
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		half,
		Vector2(-half.x, half.y),
	])
	body.add_child(visual)
	add_child(body)


func _add_hint() -> void:
	var layer := CanvasLayer.new()
	var label := Label.new()
	label.text = "WASD to move    Tab stats    Esc menu    E at the bed or shop"
	label.position = Vector2(16, 12)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.layer = 8
	layer.add_child(label)
	add_child(layer)
