extends RefCounted
## Town buildings and their interiors: house, bed, shop, blacksmith, inn
## (plus inn basement and upstairs rooms).

const Kit = preload("res://scripts/world_kit.gd")

static func add_house(w: Node2D) -> void:
	var bounds := Rect2(564, 36, 200, 150)
	Kit.add_planks(w, Rect2(582, 54, 164, 114))
	Kit.add_patch(w, Rect2(640, 168, 48, 18), Kit.HOUSE_DOOR)
	Kit.add_wall(w, Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x, 54, 18, 114), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x + bounds.size.x - 18, 54, 18, 114), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x, 168, 76, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x + bounds.size.x - 76, 168, 76, 18), Kit.HOUSE_WALL)

	Kit.add_patch(w, Rect2(582, 54, 164, 4), Kit.HOUSE_TRIM)
	Kit.add_patch(w, Rect2(582, 54, 4, 114), Kit.HOUSE_TRIM)
	Kit.add_patch(w, Rect2(742, 54, 4, 114), Kit.HOUSE_TRIM)
	Kit.add_window(w, Vector2(640, 38))
	Kit.add_rug(w, Rect2(638, 136, 52, 26))
	Kit.add_shelf(w, Vector2(708, 62), false, 34)
	Kit.add_plant(w, Vector2(690, 108))
	Kit.add_patch(w, Rect2(700, 132, 28, 10), Color(0.42, 0.28, 0.18))
	Kit.add_patch(w, Rect2(704, 128, 20, 6), Color(0.62, 0.58, 0.50))
	var door := StaticBody2D.new()
	door.name = "HouseDoor"
	door.position = Vector2(664, 177)
	door.set_script(load("res://scripts/house_door.gd"))
	var door_shape := CollisionShape2D.new()
	door_shape.name = "CollisionShape2D"
	var door_rect := RectangleShape2D.new()
	door_rect.size = Vector2(48, 18)
	door_shape.shape = door_rect
	door.add_child(door_shape)
	var visual := Polygon2D.new()
	visual.name = "Visual"
	visual.color = Color(0.36, 0.20, 0.12)
	visual.polygon = PackedVector2Array([
		Vector2(-24, -9), Vector2(24, -9), Vector2(24, 9), Vector2(-24, 9),
	])
	door.add_child(visual)
	var sensor := Area2D.new()
	sensor.name = "InsideSensor"
	sensor.position = Vector2(0, -67)
	sensor.collision_layer = 0
	sensor.collision_mask = 1
	var sensor_shape := CollisionShape2D.new()
	var sensor_rect := RectangleShape2D.new()
	sensor_rect.size = Vector2(196, 140)
	sensor_shape.shape = sensor_rect
	sensor.add_child(sensor_shape)
	door.add_child(sensor)
	w.add_child(door)

static func add_bed(w: Node2D) -> void:
	var frame := Color(0.72, 0.68, 0.62)
	var post := Color(0.48, 0.44, 0.40)
	Kit.add_patch(w, Rect2(592, 82, 62, 54), frame)
	Kit.add_patch(w, Rect2(596, 86, 54, 12), Color(0.92, 0.90, 0.86))
	Kit.add_patch(w, Rect2(596, 98, 54, 32), Color(0.30, 0.50, 0.74))
	Kit.add_patch(w, Rect2(596, 98, 54, 4), Color(0.46, 0.66, 0.86))
	Kit.add_patch(w, Rect2(604, 108, 38, 3), Color(0.24, 0.42, 0.64))
	for corner in [Vector2(590, 80), Vector2(646, 80), Vector2(590, 128), Vector2(646, 128)]:
		Kit.add_patch(w, Rect2(corner.x, corner.y, 8, 8), post)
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
	bed.set("requires_house_rent", true)
	w.add_child(bed)

static func add_shop(w: Node2D) -> void:
	var bounds := Rect2(16, 254, 220, 236)
	Kit.add_planks(w, Rect2(34, 272, 184, 200))
	Kit.add_wall(w, Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x, 272, 18, 200), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x + bounds.size.x - 18, 272, 18, 200), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x, 472, 82, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(154, 472, 82, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(40, 316, 172, 16), Color(0.42, 0.28, 0.18))
	Kit.add_patch(w, Rect2(34, 272, 184, 4), Kit.HOUSE_TRIM)
	Kit.add_patch(w, Rect2(34, 272, 4, 200), Kit.HOUSE_TRIM)
	Kit.add_patch(w, Rect2(214, 272, 4, 200), Kit.HOUSE_TRIM)
	Kit.add_window(w, Vector2(102, 254))
	Kit.add_shelf(w, Vector2(44, 278), true, 34)
	Kit.add_shelf(w, Vector2(180, 278), true, 34)
	Kit.add_shelf(w, Vector2(44, 348), true, 34)
	Kit.add_shelf(w, Vector2(180, 348), true, 34)
	Kit.add_rug(w, Rect2(78, 398, 80, 48))
	Kit.add_plant(w, Vector2(196, 428))
	Kit.add_patch(w, Rect2(40, 314, 172, 4), Color(0.62, 0.46, 0.28))
	Kit.add_keeper(w, Vector2(126, 300), "shop")
	Kit.add_signpost(w, Vector2(188, 478), "SHOP")
	var shop := Area2D.new()
	shop.name = "Shop"
	shop.position = Vector2(126, 400)
	shop.collision_layer = 0
	shop.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(150, 90)
	shape_node.shape = shape
	shop.add_child(shape_node)
	shop.set_script(load("res://scripts/shop.gd"))
	w.add_child(shop)

static func add_blacksmith(w: Node2D) -> void:
	var bounds := Rect2(250, 254, 220, 236)
	Kit.add_planks(w, Rect2(268, 272, 184, 200))
	Kit.add_wall(w, Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x, 272, 18, 200), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x + bounds.size.x - 18, 272, 18, 200), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(bounds.position.x, 472, 82, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(372, 472, 82, 18), Kit.HOUSE_WALL)
	Kit.add_wall(w, Rect2(274, 316, 172, 16), Color(0.42, 0.28, 0.18))
	Kit.add_patch(w, Rect2(268, 272, 184, 4), Kit.HOUSE_TRIM)
	Kit.add_patch(w, Rect2(268, 272, 4, 200), Kit.HOUSE_TRIM)
	Kit.add_patch(w, Rect2(448, 272, 4, 200), Kit.HOUSE_TRIM)
	Kit.add_window(w, Vector2(336, 254))
	Kit.add_shelf(w, Vector2(278, 278), true, 34)
	Kit.add_shelf(w, Vector2(414, 278), true, 34)
	Kit.add_shelf(w, Vector2(278, 348), true, 34)
	Kit.add_shelf(w, Vector2(414, 348), true, 34)
	Kit.add_rug(w, Rect2(310, 398, 80, 48))
	Kit.add_plant(w, Vector2(430, 428))
	Kit.add_patch(w, Rect2(274, 314, 172, 4), Color(0.62, 0.46, 0.28))
	Kit.add_keeper(w, Vector2(360, 300), "blacksmith")
	Kit.add_signpost(w, Vector2(422, 478), "SMITHY")
	var smith := Area2D.new()
	smith.name = "Blacksmith"
	smith.position = Vector2(360, 400)
	smith.collision_layer = 0
	smith.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(150, 90)
	shape_node.shape = shape
	smith.add_child(shape_node)
	smith.set_script(load("res://scripts/blacksmith.gd"))
	w.add_child(smith)

static func add_inn(w: Node2D) -> void:
	var bounds := Rect2(40, 30, 332, 160)
	var wall := Color(0.50, 0.34, 0.28)
	Kit.add_planks(w, Rect2(58, 48, 296, 124))
	Kit.add_wall(w, Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), wall)
	Kit.add_wall(w, Rect2(bounds.position.x, 48, 18, 124), wall)
	Kit.add_wall(w, Rect2(bounds.position.x + bounds.size.x - 18, 48, 18, 124), wall)
	Kit.add_wall(w, Rect2(bounds.position.x, 172, 128, 18), wall)
	Kit.add_wall(w, Rect2(216, 172, 148, 18), wall)
	Kit.add_wall(w, Rect2(76, 86, 190, 14), Color(0.38, 0.22, 0.14))
	Kit.add_window(w, Vector2(158, 30))
	Kit.add_patch(w, Rect2(64, 56, 10, 20), Color(0.72, 0.55, 0.22))
	Kit.add_patch(w, Rect2(78, 54, 10, 22), Color(0.28, 0.46, 0.62))
	Kit.add_patch(w, Rect2(92, 56, 10, 20), Color(0.62, 0.22, 0.20))
	Kit.add_patch(w, Rect2(106, 54, 10, 22), Color(0.36, 0.58, 0.32))
	Kit.add_patch(w, Rect2(98, 122, 48, 20), Color(0.42, 0.26, 0.16))
	Kit.add_patch(w, Rect2(162, 122, 48, 20), Color(0.42, 0.26, 0.16))
	Kit.add_stairs_mark(w, Vector2(86, 146), "Down")
	Kit.add_stairs_mark(w, Vector2(298, 146), "Up")
	Kit.add_keeper(w, Vector2(138, 62), "inn")
	Kit.add_stairs(w, Vector2(86, 146), Vector2(210, 2260))
	Kit.add_stairs(w, Vector2(298, 146), Vector2(200, 2688))
	Kit.add_signpost(w, Vector2(228, 172), "INN")
	var inn := Area2D.new()
	inn.name = "Inn"
	inn.position = Vector2(198, 122)
	inn.collision_layer = 0
	inn.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(180, 90)
	shape_node.shape = shape
	inn.add_child(shape_node)
	inn.set_script(load("res://scripts/inn.gd"))
	w.add_child(inn)

static func add_inn_basement(w: Node2D) -> void:
	Kit.add_patch(w, Rect2(0, 2072, Kit.MAP_SIZE.x, 360), Color(0.10, 0.09, 0.08))
	var wall := Color(0.28, 0.26, 0.24)
	Kit.add_patch(w, Rect2(96, 2136, 388, 248), Color(0.32, 0.30, 0.28))
	Kit.add_wall(w, Rect2(80, 2120, 420, 16), wall)
	Kit.add_wall(w, Rect2(80, 2120, 16, 280), wall)
	Kit.add_wall(w, Rect2(484, 2120, 16, 280), wall)
	Kit.add_wall(w, Rect2(80, 2384, 420, 16), wall)
	Kit.add_barrel(w, Vector2(180, 2200))
	Kit.add_barrel(w, Vector2(220, 2220))
	Kit.add_barrel(w, Vector2(400, 2190))
	Kit.add_patch(w, Rect2(300, 2260, 70, 28), Color(0.40, 0.28, 0.16))
	Kit.add_patch(w, Rect2(150, 2300, 36, 22), Color(0.46, 0.34, 0.20))
	Kit.add_stairs_mark(w, Vector2(160, 2320), "Up")
	Kit.add_stairs(w, Vector2(160, 2320), Vector2(126, 146))
	var sign := Label.new()
	sign.text = "BASEMENT"
	sign.position = Vector2(230, 2408)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.86, 0.78, 0.58))
	w.add_child(sign)

static func add_inn_upstairs(w: Node2D) -> void:
	Kit.add_patch(w, Rect2(0, 2440, Kit.MAP_SIZE.x, 400), Color(0.12, 0.10, 0.09))
	var wall := Color(0.50, 0.34, 0.28)
	Kit.add_planks(w, Rect2(96, 2496, 620, 300))
	Kit.add_wall(w, Rect2(80, 2480, 652, 16), wall)
	Kit.add_wall(w, Rect2(80, 2480, 16, 332), wall)
	Kit.add_wall(w, Rect2(716, 2480, 16, 332), wall)
	Kit.add_wall(w, Rect2(80, 2796, 652, 16), wall)
	for room_index in range(3):
		add_inn_room(w, room_index)
	Kit.add_stairs_mark(w, Vector2(150, 2720), "Down")
	Kit.add_stairs(w, Vector2(150, 2720), Vector2(258, 146))
	var sign := Label.new()
	sign.text = "ROOMS"
	sign.position = Vector2(360, 2818)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.96, 0.86, 0.42))
	w.add_child(sign)

static func add_inn_room(w: Node2D, room_index: int) -> void:
	var left := 120 + room_index * 190
	var wall := Color(0.42, 0.28, 0.22)
	Kit.add_wall(w, Rect2(left, 2496, 12, 150), wall)
	Kit.add_wall(w, Rect2(left + 158, 2496, 12, 150), wall)
	Kit.add_wall(w, Rect2(left, 2496, 170, 12), wall)
	Kit.add_wall(w, Rect2(left, 2634, 58, 12), wall)
	Kit.add_wall(w, Rect2(left + 112, 2634, 58, 12), wall)
	Kit.add_patch(w, Rect2(left + 28, 2520, 52, 58), Color(0.72, 0.68, 0.62))
	Kit.add_patch(w, Rect2(left + 32, 2526, 44, 12), Color(0.92, 0.90, 0.86))
	Kit.add_patch(w, Rect2(left + 32, 2538, 44, 32), Color(0.30, 0.50, 0.74))
	Kit.add_patch(w, Rect2(left + 100, 2540, 36, 16), Color(0.42, 0.26, 0.16))
	var bed := Area2D.new()
	bed.name = "InnBed%d" % (room_index + 1)
	bed.position = Vector2(left + 54, 2548)
	bed.collision_layer = 0
	bed.collision_mask = 1
	var bed_shape := CollisionShape2D.new()
	var bed_rect := RectangleShape2D.new()
	bed_rect.size = Vector2(64, 58)
	bed_shape.shape = bed_rect
	bed.add_child(bed_shape)
	bed.set_script(load("res://scripts/bed.gd"))
	w.add_child(bed)

	var door := StaticBody2D.new()
	door.name = "InnDoor%d" % room_index
	door.position = Vector2(left + 85, 2640)
	door.set_script(load("res://scripts/inn_door.gd"))
	door.set("room_index", room_index)
	var door_shape := CollisionShape2D.new()
	door_shape.name = "CollisionShape2D"
	var door_rect := RectangleShape2D.new()
	door_rect.size = Vector2(54, 16)
	door_shape.shape = door_rect
	door.add_child(door_shape)
	var visual := Polygon2D.new()
	visual.name = "Visual"
	visual.color = Color(0.36, 0.20, 0.12)
	visual.polygon = PackedVector2Array([
		Vector2(-27, -8), Vector2(27, -8), Vector2(27, 8), Vector2(-27, 8),
	])
	door.add_child(visual)
	w.add_child(door)

	var room := Area2D.new()
	room.name = "InnRoom%d" % room_index
	room.position = Vector2(left + 85, 2570)
	room.collision_layer = 0
	room.collision_mask = 1
	room.set_script(load("res://scripts/inn_room.gd"))
	room.set("room_index", room_index)
	var room_shape := CollisionShape2D.new()
	var room_rect := RectangleShape2D.new()
	room_rect.size = Vector2(140, 120)
	room_shape.shape = room_rect
	room.add_child(room_shape)
	w.add_child(room)
