extends CharacterBody2D

const MAP_SIZE := Vector2(960, 640)

@export var strength := 8
@export var speed := 10
@export var vitality := 12
@export var luck := 6

var health := 0
var defending := false
var in_combat := false

@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	health = max_health()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_SIZE.x)
	camera.limit_bottom = int(MAP_SIZE.y)


func move_speed() -> float:
	return 100.0 + float(speed) * 14.0


func max_health() -> int:
	return vitality * 10


func _physics_process(_delta: float) -> void:
	if in_combat:
		velocity = Vector2.ZERO
		return

	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
		- float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
		- float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	velocity = direction * move_speed()
	move_and_slide()

	if direction.length_squared() > 0.0:
		rotation = direction.angle()
