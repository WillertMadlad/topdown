extends CharacterBody2D

const MAP_SIZE := Vector2(960, 640)
const MAX_LEVEL := 100
const BASE_EXP := 100
const EXP_GROWTH := 1.2
const HEAVY_STRIKE_COST := 10
const VICTORY_EXP := 50

@export var strength := 8
@export var speed := 10
@export var vitality := 12
@export var luck := 6

var level := 1
var experience := 0
var magic := 0
var mastery_level := 1
var mastery_experience := 0
var health := 0
var defending := false
var in_combat := false

@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	health = max_health()
	magic = max_magic()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_SIZE.x)
	camera.limit_bottom = int(MAP_SIZE.y)


func move_speed() -> float:
	return 100.0 + float(speed) * 14.0


func max_health() -> int:
	return vitality * 10


func max_magic() -> int:
	return 25 + level * 5


func exp_for_level(current_level: int) -> int:
	if current_level >= MAX_LEVEL:
		return 0
	return int(round(float(BASE_EXP) * pow(EXP_GROWTH, current_level - 1)))


func experience_text() -> String:
	if level >= MAX_LEVEL:
		return "Max level"
	return "%d / %d" % [experience, exp_for_level(level)]


func mastery_text() -> String:
	if mastery_level >= MAX_LEVEL:
		return "Max level"
	return "%d / %d" % [mastery_experience, exp_for_level(mastery_level)]


func gain_experience(amount: int) -> int:
	return _gain_level_exp(amount, false)


func gain_mastery_experience(amount: int) -> int:
	return _gain_level_exp(amount, true)


func _gain_level_exp(amount: int, mastery: bool) -> int:
	if amount <= 0:
		return 0
	var current_level := mastery_level if mastery else level
	if current_level >= MAX_LEVEL:
		return 0
	if mastery:
		mastery_experience += amount
	else:
		experience += amount
	var gained := 0
	while true:
		current_level = mastery_level if mastery else level
		if current_level >= MAX_LEVEL:
			break
		var need := exp_for_level(current_level)
		var current_exp := mastery_experience if mastery else experience
		if current_exp < need:
			break
		if mastery:
			mastery_experience -= need
			mastery_level += 1
		else:
			experience -= need
			level += 1
			strength += 2
			speed += 2
			vitality += 2
			if level % 5 == 0:
				luck += 1
		gained += 1
	if mastery and mastery_level >= MAX_LEVEL:
		mastery_experience = 0
	elif not mastery and level >= MAX_LEVEL:
		experience = 0
	if not mastery and gained > 0:
		magic = max_magic()
		health = max_health()
	return gained


func level_up_text(levels_gained: int) -> String:
	var luck_gain := 0
	var first_new_level := level - levels_gained + 1
	for reached in range(first_new_level, level + 1):
		if reached % 5 == 0:
			luck_gain += 1
	var text := "Level %d. Strength, Speed, and Vitality +%d. Magic is now %d." % [level, levels_gained * 2, max_magic()]
	if luck_gain > 0:
		text += " Luck +%d." % luck_gain
	return text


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
