extends Area2D

@export var room_index := 0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body == null or body.name != "Player":
		return
	var door := get_parent().get_node_or_null("InnDoor%d" % room_index)
	if door != null and door.has_method("mark_inside"):
		door.mark_inside(true)


func _on_body_exited(body: Node) -> void:
	if body == null or body.name != "Player":
		return
	var door := get_parent().get_node_or_null("InnDoor%d" % room_index)
	if door != null and door.has_method("mark_inside"):
		door.mark_inside(false)
