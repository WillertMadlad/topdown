extends Area2D

@export var display_name := "Bandit"
@export var strength := 6
@export var speed := 7
@export var vitality := 8
@export var luck := 3

var health := 0
var defending := false
var defeated := false
var ignore_until_msec := 0


func _ready() -> void:
	health = max_health()
	body_entered.connect(_on_body_entered)


func max_health() -> int:
	return vitality * 10


func silence() -> void:
	monitoring = false


func rearm() -> void:
	if defeated:
		return
	ignore_until_msec = Time.get_ticks_msec() + 500
	monitoring = true


func mark_defeated() -> void:
	defeated = true
	monitoring = false
	visible = false
	var shape_node := get_node_or_null("CollisionShape2D")
	if shape_node:
		shape_node.set_deferred("disabled", true)


func _on_body_entered(body: Node) -> void:
	if defeated or not monitoring:
		return
	if Time.get_ticks_msec() < ignore_until_msec:
		return
	if body == null or body.name != "Player":
		return
	var combat := get_parent().get_node_or_null("Combat")
	if combat == null or combat.fighting:
		return
	silence()
	combat.begin(self)
