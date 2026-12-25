extends StaticBody2D

@export var room_index := 0

var player_inside := false
var shape_node: CollisionShape2D
var visual: Polygon2D


func _ready() -> void:
	shape_node = get_node("CollisionShape2D")
	visual = get_node("Visual")


func _process(_delta: float) -> void:
	var player := get_parent().get_node_or_null("Player")
	if player == null:
		return
	var open: bool = player.room_is_rented(room_index) or player_inside
	shape_node.set_deferred("disabled", open)
	visual.visible = not open


func mark_inside(inside: bool) -> void:
	player_inside = inside
