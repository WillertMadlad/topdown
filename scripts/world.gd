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
	_add_roads()
	_add_house()
	_add_borders()
	_add_wall(Rect2(180, 140, 140, 48))
	_add_wall(Rect2(560, 200, 48, 200))
	_add_wall(Rect2(280, 420, 220, 40))
	_add_hint()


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
	label.text = "WASD to move    Touch the bandit to fight    Tab for stats"
	label.position = Vector2(16, 12)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(label)
	add_child(layer)
