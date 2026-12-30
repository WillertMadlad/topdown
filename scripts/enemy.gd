extends Area2D

@export var display_name := "Bandit"
@export var level := 0
@export var strength := 6
@export var speed := 7.0
@export var vitality := 8
@export var luck := 3
@export var defence := 0
@export var hunts := false
@export var aggro_range := 170.0
@export var respawn_hours := 0
@export var drop_id := ""
@export var bonus_drop_id := ""
@export var bonus_drop_chance := 0.0

var health := 0
var defending := false
var defeated := false
var ignore_until_msec := 0
var hold_until_clear := false
var respawn_at := -1
var home := Vector2.ZERO
var body_shape: CircleShape2D


func _ready() -> void:
	health = max_health()
	home = global_position
	body_shape = CircleShape2D.new()
	body_shape.radius = 10.0
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_try_respawn()
	if not hunts or defeated or not monitoring:
		return
	var player := get_parent().get_node_or_null("Player")
	if player == null or player.in_combat:
		return
	var combat := get_parent().get_node_or_null("Combat")
	if combat != null and combat.fighting:
		return
	var offset: Vector2 = player.global_position - global_position
	var distance := offset.length()
	if distance > aggro_range:
		hold_until_clear = false
		return
	if hold_until_clear or Time.get_ticks_msec() < ignore_until_msec:
		return
	if distance <= 28.0:
		_try_attack(player)
		return
	var step := offset.normalized() * (100.0 + float(speed) * 14.0) * 0.75 * delta
	_step_toward(step)
	var face := -1.0 if step.x < 0.0 else 1.0
	scale.x = absf(scale.x) * face


func max_health() -> int:
	return vitality * 10


func silence() -> void:
	monitoring = false


func rearm() -> void:
	if defeated:
		return
	ignore_until_msec = Time.get_ticks_msec() + 500
	hold_until_clear = true
	monitoring = true


func _step_toward(step: Vector2) -> void:
	var next := global_position + step
	if not _blocked(next):
		global_position = next
	elif not _blocked(global_position + Vector2(step.x, 0.0)):
		global_position += Vector2(step.x, 0.0)
	elif not _blocked(global_position + Vector2(0.0, step.y)):
		global_position += Vector2(0.0, step.y)


func _blocked(at: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	if space == null:
		return false
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = body_shape
	params.transform = Transform2D(0.0, at)
	params.collision_mask = 1
	params.exclude = [self]
	for hit in space.intersect_shape(params, 4):
		if hit.collider is StaticBody2D:
			return true
	return false


func schedule_respawn(player: Node) -> void:
	mark_defeated()
	respawn_at = int(player.world_minutes()) + respawn_hours * 60


func respawn_state() -> Dictionary:
	return {
		"defeated": defeated,
		"respawn_at": respawn_at,
	}


func apply_respawn_state(state: Dictionary) -> void:
	respawn_at = int(state.get("respawn_at", -1))
	if not bool(state.get("defeated", false)):
		return
	var player := get_parent().get_node_or_null("Player")
	if player != null and respawn_at >= 0 and int(player.world_minutes()) >= respawn_at:
		respawn_at = -1
		return
	mark_defeated()


func mark_defeated() -> void:
	defeated = true
	monitoring = false
	visible = false
	var shape_node := get_node_or_null("CollisionShape2D")
	if shape_node:
		shape_node.set_deferred("disabled", true)


func _try_respawn() -> void:
	if not defeated or respawn_at < 0:
		return
	var player := get_parent().get_node_or_null("Player")
	if player == null or int(player.world_minutes()) < respawn_at:
		return
	defeated = false
	respawn_at = -1
	health = max_health()
	defending = false
	visible = true
	global_position = home
	hold_until_clear = true
	ignore_until_msec = Time.get_ticks_msec() + 500
	var shape_node := get_node_or_null("CollisionShape2D")
	if shape_node:
		shape_node.disabled = false
	monitoring = true


func _on_body_entered(body: Node) -> void:
	_try_attack(body)


func _try_attack(body: Node) -> void:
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
