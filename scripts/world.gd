extends Node2D

const MAP_SIZE := Vector2(2560, 640)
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
	_add_forest()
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
		Save.apply_enemies(self, Save.pending_slot)
	_add_clock()


func _add_roads() -> void:
	_add_road(Rect2(40, 500, 880, 56))
	_add_road(Rect2(640, 186, 48, 370))


func _add_road(area: Rect2) -> void:
	_add_patch(area, ROAD_EDGE)
	_add_patch(Rect2(area.position.x + 6, area.position.y + 6, area.size.x - 12, area.size.y - 12), ROAD_COLOR)


func _add_forest() -> void:
	var woods := Node2D.new()
	woods.name = "Forest"
	add_child(woods)
	_add_patch(Rect2(960, 32, 1568, 576), Color(0.07, 0.2, 0.11))
	_add_patch(Rect2(1020, 60, 280, 120), Color(0.1, 0.27, 0.13))
	_add_patch(Rect2(1360, 360, 280, 150), Color(0.09, 0.24, 0.12))
	_add_patch(Rect2(2000, 70, 420, 180), Color(0.06, 0.18, 0.1))
	_add_patch(Rect2(1188, 300, 200, 110), Color(0.16, 0.32, 0.16))
	_add_patch(Rect2(1860, 300, 200, 110), Color(0.16, 0.32, 0.16))
	_add_road(Rect2(880, 500, 200, 56))
	_add_trail(Rect2(1040, 468, 80, 70))
	_add_trail(Rect2(1052, 188, 46, 320))
	_add_trail(Rect2(1052, 188, 1360, 42))
	_add_trail(Rect2(1508, 188, 42, 250))
	_add_trail(Rect2(1920, 220, 46, 100))
	_add_trail(Rect2(2280, 220, 46, 200))
	_add_trail(Rect2(2388, 220, 46, 120))
	_add_patch(Rect2(2360, 300, 160, 100), Color(0.14, 0.28, 0.14))

	var oaks: Array[Vector2] = [
		Vector2(990, 100), Vector2(1160, 90), Vector2(1280, 120),
		Vector2(1410, 80), Vector2(1560, 110), Vector2(1680, 90),
		Vector2(990, 280), Vector2(1160, 300), Vector2(1280, 470),
		Vector2(1430, 360), Vector2(1430, 490), Vector2(1620, 300),
		Vector2(1688, 450), Vector2(1120, 590), Vector2(1280, 580),
		Vector2(1500, 570), Vector2(1660, 590),
		Vector2(1780, 100), Vector2(1920, 80), Vector2(2100, 110),
		Vector2(2240, 90), Vector2(2400, 120), Vector2(2500, 80),
		Vector2(1780, 400), Vector2(1780, 540), Vector2(2100, 500),
		Vector2(2200, 400), Vector2(2420, 500), Vector2(2500, 360),
		Vector2(2500, 560),
	]
	var smalls: Array[Vector2] = [
		Vector2(1080, 70), Vector2(1340, 150), Vector2(990, 400),
		Vector2(1230, 560), Vector2(1580, 500),
		Vector2(1840, 160), Vector2(2140, 450), Vector2(2360, 300),
	]
	var pines: Array[Vector2] = [
		Vector2(1088, 140), Vector2(1500, 100), Vector2(1620, 160),
		Vector2(1200, 500), Vector2(1360, 530), Vector2(1688, 300),
		Vector2(1840, 70), Vector2(2040, 160), Vector2(2160, 520),
		Vector2(2360, 560), Vector2(2480, 200),
	]
	for spot in oaks:
		_add_forest_tree(spot, 0)
	for spot in smalls:
		_add_forest_tree(spot, 2)
	for spot in pines:
		_add_forest_tree(spot, 1)

	var bushes: Array[Vector2] = [
		Vector2(1000, 160), Vector2(1118, 270), Vector2(1118, 400),
		Vector2(1200, 262), Vector2(1320, 262), Vector2(1440, 268),
		Vector2(1470, 330), Vector2(1240, 450), Vector2(1400, 450),
		Vector2(1560, 260), Vector2(1680, 200), Vector2(1680, 360),
		Vector2(1130, 590), Vector2(1400, 590), Vector2(1200, 340),
		Vector2(1760, 270), Vector2(1880, 260), Vector2(2080, 270),
		Vector2(2200, 260), Vector2(2360, 270), Vector2(1980, 450),
		Vector2(2340, 460), Vector2(2480, 280),
	]
	var index := 0
	for spot in bushes:
		_add_bush(spot, index % 3 == 0)
		index += 1

	_add_wall(Rect2(1248, 468, 72, 12), Color(0.42, 0.28, 0.16))
	_add_mushrooms(Vector2(1260, 340))
	_add_mushrooms(Vector2(1330, 360))
	_add_mushrooms(Vector2(1900, 340))
	_add_mushrooms(Vector2(1980, 360))
	var chief_sign := Label.new()
	chief_sign.text = "CHIEF"
	chief_sign.position = Vector2(2396, 286)
	chief_sign.z_index = 5
	chief_sign.add_theme_font_size_override("font_size", 18)
	chief_sign.add_theme_color_override("font_color", Color(0.9, 0.55, 0.28))
	add_child(chief_sign)
	var sign := Label.new()
	sign.text = "FOREST"
	sign.position = Vector2(1004, 448)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.86, 0.93, 0.72))
	add_child(sign)


func _add_trail(area: Rect2) -> void:
	_add_patch(area, Color(0.34, 0.28, 0.18))
	_add_patch(Rect2(area.position.x + 5, area.position.y + 5, area.size.x - 10, area.size.y - 10), Color(0.5, 0.42, 0.26))


func _add_forest_tree(origin: Vector2, kind: int) -> void:
	var tree := Node2D.new()
	tree.position = origin
	add_child(tree)
	if kind == 1:
		_build_pine(tree)
		_add_wall(Rect2(origin.x - 5, origin.y - 16, 10, 30), Color(0.3, 0.18, 0.1))
	else:
		var scale := 0.68 if kind == 2 else 1.0
		_build_oak(tree, scale)
		var trunk_w := 14.0 * scale
		var trunk_h := 28.0 * scale
		_add_wall(Rect2(origin.x - trunk_w * 0.5, origin.y - trunk_h * 0.45, trunk_w, trunk_h), Color(0.4, 0.25, 0.14))


func _build_oak(tree: Node2D, scale: float) -> void:
	_add_shape(tree, _scaled([
		Vector2(-26, 6), Vector2(-8, 14), Vector2(18, 10), Vector2(30, -2), Vector2(6, -8), Vector2(-18, -2),
	], scale), Color(0.02, 0.05, 0.03, 0.4), 0)
	_add_shape(tree, _scaled([
		Vector2(0, -52), Vector2(18, -40), Vector2(34, -22), Vector2(28, -4),
		Vector2(10, -12), Vector2(-8, -8), Vector2(-30, -16), Vector2(-34, -34), Vector2(-16, -48),
	], scale), Color(0.06, 0.26, 0.12), 12)
	_add_shape(tree, _scaled([
		Vector2(-4, -46), Vector2(14, -34), Vector2(22, -16), Vector2(4, -14), Vector2(-16, -22), Vector2(-22, -38),
	], scale), Color(0.14, 0.42, 0.2), 12)
	_add_shape(tree, _scaled([
		Vector2(-8, -44), Vector2(2, -36), Vector2(-4, -30), Vector2(-14, -34),
	], scale), Color(0.32, 0.58, 0.28), 13)
	_add_shape(tree, _scaled([
		Vector2(-20, -8), Vector2(-6, 8), Vector2(10, 10), Vector2(22, -2), Vector2(4, -12),
	], scale), Color(0.1, 0.36, 0.16), 4)
	_add_shape(tree, _scaled([
		Vector2(-16, 2), Vector2(-8, -10), Vector2(-2, 4),
	], scale), Color(0.33, 0.22, 0.12), 2)
	_add_shape(tree, _scaled([
		Vector2(4, 4), Vector2(14, -6), Vector2(10, 6),
	], scale), Color(0.33, 0.22, 0.12), 2)


func _build_pine(tree: Node2D) -> void:
	_add_shape(tree, PackedVector2Array([
		Vector2(-18, 8), Vector2(0, 16), Vector2(18, 8), Vector2(8, 0), Vector2(-8, 0),
	]), Color(0.02, 0.05, 0.03, 0.4), 0)
	_add_shape(tree, PackedVector2Array([
		Vector2(0, -62), Vector2(16, -30), Vector2(-16, -30),
	]), Color(0.05, 0.22, 0.14), 12)
	_add_shape(tree, PackedVector2Array([
		Vector2(0, -46), Vector2(24, -12), Vector2(-24, -12),
	]), Color(0.08, 0.32, 0.18), 12)
	_add_shape(tree, PackedVector2Array([
		Vector2(0, -28), Vector2(28, 10), Vector2(-28, 10),
	]), Color(0.07, 0.28, 0.15), 4)
	_add_shape(tree, PackedVector2Array([
		Vector2(-6, -50), Vector2(0, -58), Vector2(5, -46),
	]), Color(0.24, 0.48, 0.26), 13)


func _add_bush(origin: Vector2, broad: bool) -> void:
	var bush := Node2D.new()
	bush.position = origin
	add_child(bush)
	var spread := 1.25 if broad else 1.0
	_add_shape(bush, _scaled([
		Vector2(-14, 4), Vector2(0, 10), Vector2(16, 4), Vector2(8, -2), Vector2(-8, -2),
	], spread), Color(0.02, 0.05, 0.03, 0.35), 1)
	_add_shape(bush, _scaled([
		Vector2(-12, -2), Vector2(-4, -12), Vector2(8, -10), Vector2(14, 0), Vector2(4, 8), Vector2(-8, 8),
	], spread), Color(0.08, 0.28, 0.12), 4)
	_add_shape(bush, _scaled([
		Vector2(-2, -8), Vector2(10, -4), Vector2(8, 6), Vector2(-2, 4),
	], spread), Color(0.18, 0.46, 0.2), 5)
	_add_shape(bush, _scaled([
		Vector2(-6, -6), Vector2(-1, -10), Vector2(2, -4),
	], spread), Color(0.34, 0.58, 0.28), 5)
	_add_shape(bush, PackedVector2Array([
		Vector2(7, -1), Vector2(10, 2), Vector2(7, 5), Vector2(4, 2),
	]), Color(0.72, 0.16, 0.22), 6)
	_add_shape(bush, PackedVector2Array([
		Vector2(-7, 1), Vector2(-4, 4), Vector2(-7, 7), Vector2(-10, 4),
	]), Color(0.55, 0.12, 0.28), 6)
	if broad:
		_add_wall(Rect2(origin.x - 8, origin.y - 6, 16, 12), Color(0.1, 0.3, 0.14))


func _add_mushrooms(origin: Vector2) -> void:
	var patch := Node2D.new()
	patch.position = origin
	add_child(patch)
	for spot in [Vector2.ZERO, Vector2(8, 4), Vector2(-6, 5)]:
		_add_shape(patch, PackedVector2Array([
			spot + Vector2(-3, 0), spot + Vector2(0, -6), spot + Vector2(3, 0),
		]), Color(0.72, 0.28, 0.22), 4)
		_add_shape(patch, PackedVector2Array([
			spot + Vector2(-1, 0), spot + Vector2(1, 0), spot + Vector2(1, 4), spot + Vector2(-1, 4),
		]), Color(0.9, 0.88, 0.8), 4)


func _scaled(points: Array, scale: float) -> PackedVector2Array:
	var scaled := PackedVector2Array()
	for point in points:
		scaled.append(point * scale)
	return scaled


func _add_shape(parent: Node2D, points: PackedVector2Array, color: Color, z: int) -> void:
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.color = color
	poly.z_index = z
	parent.add_child(poly)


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
