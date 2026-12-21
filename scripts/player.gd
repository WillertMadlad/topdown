extends CharacterBody2D

const MAP_SIZE := Vector2(960, 640)
const MAX_LEVEL := 100
const BASE_EXP := 100
const EXP_GROWTH := 1.2
const HEAVY_STRIKE_COST := 10
const VICTORY_EXP := 50
const Items = preload("res://scripts/items.gd")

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
var two_handed := false
var day := 1
var minute_of_day := 8 * 60
var coins := 0
var bag: Array = []
var equipped := {
	"weapon": "",
	"shield": "",
	"helm": "",
	"body": "",
	"legs": "",
	"gloves": "",
	"boots": "",
}

@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	health = max_health()
	magic = max_magic()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_SIZE.x)
	camera.limit_bottom = int(MAP_SIZE.y)


func set_two_handed(enabled: bool) -> void:
	two_handed = enabled


func shield_allowed() -> bool:
	return not two_handed


func combat_strength() -> int:
	return strength + gear_bonus("strength")


func combat_speed() -> int:
	return speed + gear_bonus("speed")


func combat_luck() -> int:
	return luck + gear_bonus("luck")


func gear_bonus(stat_name: String) -> int:
	var total := 0
	for slot in equipped.keys():
		var item := Items.get_item(str(equipped[slot]))
		if item.is_empty():
			continue
		total += int(item.get("bonuses", {}).get(stat_name, 0))
	return total


func sync_weapon_grip() -> void:
	var item := Items.get_item(str(equipped.get("weapon", "")))
	two_handed = not item.is_empty() and int(item.get("hands", 1)) == 2


func try_buy(item_id: String) -> String:
	var item := Items.get_item(item_id)
	if item.is_empty():
		return "That item is not for sale."
	var price := int(item.get("price", 0))
	if coins < price:
		return "You need %d coins." % price
	coins -= price
	bag.append(item_id)
	return "Bought %s." % item.get("name", item_id)


func try_sell(item_id: String) -> String:
	if not _take_from_bag(item_id):
		return "That is not in your bag."
	var price := Items.sell_price(item_id)
	coins += price
	return "Sold %s for %d coins." % [Items.display_name(item_id), price]


func equip_from_bag(item_id: String) -> String:
	var item := Items.get_item(item_id)
	if item.is_empty():
		return "That item is missing."
	var slot := str(item.get("slot", ""))
	if slot == "":
		return "That cannot be equipped."
	if slot == "shield" and weapon_hands() == 2:
		return "A two-handed weapon blocks the shield."
	if not _take_from_bag(item_id):
		return "That is not in your bag."
	var previous := str(equipped.get(slot, ""))
	if previous != "":
		bag.append(previous)
	equipped[slot] = item_id
	if slot == "weapon" and int(item.get("hands", 1)) == 2:
		var shield_id := str(equipped.get("shield", ""))
		if shield_id != "":
			bag.append(shield_id)
			equipped["shield"] = ""
	sync_weapon_grip()
	health = mini(health, max_health())
	return "Equipped %s." % item.get("name", item_id)


func unequip_slot(slot: String) -> String:
	var current := str(equipped.get(slot, ""))
	if current == "":
		return ""
	bag.append(current)
	equipped[slot] = ""
	sync_weapon_grip()
	health = mini(health, max_health())
	return "Put %s in your bag." % Items.display_name(current)


func use_from_bag(item_id: String) -> String:
	var item := Items.get_item(item_id)
	var heal := int(item.get("heal", 0))
	if heal <= 0:
		return "That cannot be used."
	if health >= max_health():
		return "Your health is already full."
	if not _take_from_bag(item_id):
		return "That is not in your bag."
	var before := health
	health = mini(max_health(), health + heal)
	return "Restored %d health." % (health - before)


func collect_spoils() -> Dictionary:
	var amount := 10 + randi() % 11
	coins += amount
	var item_id := ""
	if randf() < 0.4:
		item_id = Items.random_drop()
		bag.append(item_id)
	return {"coins": amount, "item": item_id}


func weapon_hands() -> int:
	var item := Items.get_item(str(equipped.get("weapon", "")))
	if item.is_empty():
		return 1
	return int(item.get("hands", 1))


func _take_from_bag(item_id: String) -> bool:
	var index := bag.find(item_id)
	if index < 0:
		return false
	bag.remove_at(index)
	return true


func clock_text() -> String:
	var hour := int(minute_of_day / 60)
	var mins := minute_of_day % 60
	return "Day %d   %02d:%02d" % [day, hour, mins]


func advance_minutes(amount: int) -> void:
	minute_of_day += amount
	while minute_of_day >= 24 * 60:
		minute_of_day -= 24 * 60
		day += 1


func sleep_hours(hours: int) -> void:
	advance_minutes(hours * 60)
	health = max_health()


func sleep_until_morning() -> void:
	var morning := 6 * 60
	if minute_of_day <= morning:
		minute_of_day = morning
	else:
		minute_of_day = morning
		day += 1
	health = max_health()


func sky_tint() -> Color:
	var hour := float(minute_of_day) / 60.0
	var dark := 0.0
	if hour >= 7.0 and hour < 17.0:
		dark = 0.0
	elif hour >= 17.0 and hour < 20.0:
		dark = (hour - 17.0) / 3.0 * 0.62
	elif hour >= 5.0 and hour < 7.0:
		dark = (7.0 - hour) / 2.0 * 0.62
	else:
		dark = 0.62
	return Color(0.04, 0.06, 0.14, dark)


func move_speed() -> float:
	return 100.0 + float(combat_speed()) * 14.0


func max_health() -> int:
	return (vitality + gear_bonus("vitality")) * 10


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
