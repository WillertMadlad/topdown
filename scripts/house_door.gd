extends StaticBody2D

var player_inside := false
var shape_node: CollisionShape2D
var visual: Polygon2D


func _ready() -> void:
	shape_node = get_node("CollisionShape2D")
	visual = get_node("Visual")
	var sensor := get_node_or_null("InsideSensor")
	if sensor != null:
		sensor.body_entered.connect(_on_sensor_body_entered)
		sensor.body_exited.connect(_on_sensor_body_exited)


func _process(_delta: float) -> void:
	var player := get_parent().get_node_or_null("Player")
	if player == null:
		return
	var open: bool = player.house_is_rented() or player_inside
	shape_node.set_deferred("disabled", open)
	visual.visible = not open


func _on_sensor_body_entered(body: Node) -> void:
	if body != null and body.name == "Player":
		player_inside = true


func _on_sensor_body_exited(body: Node) -> void:
	if body != null and body.name == "Player":
		player_inside = false
