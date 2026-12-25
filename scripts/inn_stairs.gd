extends Area2D

@export var dest := Vector2.ZERO

var cooling := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(_delta: float) -> void:
	if not cooling:
		return
	var player := get_parent().get_node_or_null("Player")
	if player != null and global_position.distance_to(player.global_position) > 36.0:
		cooling = false


func _on_body_entered(body: Node) -> void:
	if cooling or body == null or body.name != "Player":
		return
	cooling = true
	body.global_position = dest
	var camera := body.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
	for other in get_parent().get_children():
		if other != self and other.has_method("hold"):
			other.hold()


func hold() -> void:
	cooling = true
