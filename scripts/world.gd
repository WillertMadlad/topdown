extends Node2D

const MAP_SIZE := Vector2(960, 640)
const WALL_THICKNESS := 32.0

func _ready() -> void:
	_add_ground()
	_add_borders()
	_add_wall(Rect2(180, 140, 140, 48))
	_add_wall(Rect2(560, 200, 48, 200))
	_add_wall(Rect2(280, 420, 220, 40))
	_add_hint()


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


func _add_wall(area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size * 0.5

	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	shape_node.shape = shape
	body.add_child(shape_node)

	var visual := Polygon2D.new()
	var half := area.size * 0.5
	visual.color = Color(0.32, 0.27, 0.24)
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
