extends CharacterBody2D

const MAP_SIZE := Vector2(2816, 5600)
const MAX_LEVEL := 100
const BASE_EXP := 100
const EXP_GROWTH := 1.5
const HEAVY_STRIKE_COST := 10
const VICTORY_EXP := 50
const WALK_SCREEN_MINUTES := 10.0
const SLEEP_RESTORE := 100
const RANK_QUESTS_FOR_PROMOTION := 5
const HOUSE_RENT_PRICE := 1000
const HOUSE_RENT_DAYS := 7
const HUNGER_MAX := 100.0
const ENERGY_MAX := 100.0
const HUNGER_DRAIN_HOURS := 48.0
const ENERGY_DRAIN_HOURS := 24.0
const EXHAUSTED_STRENGTH_PENALTY := 4
const EXHAUSTED_SPEED_PENALTY := 8
const EXHAUSTED_MOVE_MULTIPLIER := 0.2
const COMBAT_ENERGY_DRAIN := 4.0
const COMBAT_HUNGER_DRAIN := 2.0
const Items = preload("res://scripts/items.gd")
const DeathRules = preload("res://scripts/death_rules.gd")

@export var strength := 8
@export var speed := 10
@export var vitality := 12
@export var luck := 6

var level := 1
var player_name := ""
var experience := 0
var magic := 0
var mastery_level := 1
var mastery_experience := 0
var armor_level := 1
var armor_experience := 0
var mining_level := 1
var mining_experience := 0
var blacksmith_level := 1
var blacksmith_experience := 0
var health := 0
var defending := false
var in_combat := false
var two_handed := false
var day := 1
var minute_of_day := 8 * 60
var walk_minutes := 0.0
var heal_effects := {}
var hunger := 100.0
var energy := 100.0
var coins := 0
var debt := 0
var rescuer := ""
var inn_room_until: Array = [0, 0, 0]
var house_until := 0
var hunt_turnins := 0
var relic_turnins := 0
var quests := {"relic": "none"}
var chest_opened := false
var guild_rank := 0
var rank_quests := 0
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
	camera.limit_left = -1216
	camera.limit_top = -256
	camera.limit_right = int(MAP_SIZE.x)
	_update_camera_floor()


func set_two_handed(enabled: bool) -> void:
	two_handed = enabled


func shield_allowed() -> bool:
	return not two_handed


func hero_name() -> String:
	return player_name if player_name != "" else "Player"


func combat_strength() -> int:
	var total := strength + gear_bonus("strength")
	if is_exhausted():
		total -= EXHAUSTED_STRENGTH_PENALTY
	return total


func combat_speed() -> int:
	var total := speed + gear_bonus("speed")
	if is_exhausted():
		total -= EXHAUSTED_SPEED_PENALTY
	return total


func is_exhausted() -> bool:
	return energy <= 0.0


func combat_luck() -> int:
	return luck + gear_bonus("luck")


func defence_value() -> int:
	return gear_bonus("defence") + armor_level


func defence_reduction() -> int:
	return mitigation_for(defence_value())


func mitigation_for(defence: int) -> int:
	if defence <= 0:
		return 0
	var past := maxi(defence - 10, 0)
	return defence - int(round(float(past * past) / 100.0))


func gear_bonus(stat_name: String) -> int:
	var total := 0
	for slot in equipped.keys():
		var item_str := str(equipped[slot])
		if item_str == "":
			continue
		var item := Items.get_item(Items.base_id(item_str))
		if item.is_empty():
			continue
		var bonuses := Items.item_bonuses(item_str)
		total += int(bonuses.get(stat_name, 0))
	return total


func sync_weapon_grip() -> void:
	var item_str := str(equipped.get("weapon", ""))
	if item_str == "":
		two_handed = false
		return
	var item := Items.get_item(Items.base_id(item_str))
	two_handed = not item.is_empty() and int(item.get("hands", 1)) == 2


func try_buy(item_id: String) -> String:
	var item := Items.get_item(item_id)
	if item.is_empty():
		return "That item is not for sale."
	var price := int(item.get("price", 0))
	if coins < price:
		return "You need %d coins." % price
	coins -= price
	bag.append(Items.make_item_string(item_id, 50))
	return "Bought %s." % item.get("name", item_id)


func meal_minutes_left() -> int:
	tick_heals()
	if not heal_active("meal"):
		return 0
	return maxi(0, int(heal_effects["meal"].get("ends", 0)) - world_minutes())


func try_buy_inn_meal() -> String:
	var item := Items.get_item("stew")
	if item.is_empty():
		return "That meal is not for sale."
	var price := int(item.get("price", 0))
	var left := meal_minutes_left()
	if left > 11 * 60:
		return "You can buy another meal when the timer is 11 hours or less."
	var hunger_gain := int(item.get("hunger", 0))
	if health >= max_health() and (hunger_gain <= 0 or hunger >= HUNGER_MAX):
		return "Your health is already full."
	if coins < price:
		return "You need %d coins." % price
	coins -= price
	if hunger_gain > 0:
		hunger = minf(HUNGER_MAX, hunger + float(hunger_gain))
	var minutes := int(item.get("heal_minutes", 720))
	var heal_amount := int(item.get("heal", 0))
	var heal_percent := int(item.get("heal_percent", 0))
	if heal_percent > 0:
		heal_amount = int(round(float(max_health()) * float(heal_percent) / 100.0))
	heal_effects["meal"] = {
		"item": "stew",
		"health": heal_amount,
		"magic": int(item.get("magic", 0)),
		"duration": minutes,
		"ends": world_minutes() + minutes,
		"restored_health": 0,
		"restored_magic": 0,
	}
	return "You ate Stew. It will restore over %s." % _duration_text(minutes)


func try_sell(item_id: String) -> String:
	if not Items.take_from_bag(bag, item_id):
		return "That is not in your bag."
	var price := Items.sell_price(item_id)
	var debt_paid := _debt_share_from(price)
	coins += price - debt_paid
	return "Sold %s for %d coins.%s" % [Items.display_name(item_id), price, _debt_share_text(debt_paid)]


func equip_from_bag(item_id: String) -> String:
	var parsed := Items.parse_item_string(item_id)
	var item := Items.get_item(parsed.id)
	if item.is_empty():
		return "That item is missing."
	var slot := str(item.get("slot", ""))
	if slot == "":
		return "That cannot be equipped."
	if slot == "shield" and weapon_hands() == 2:
		return "A two-handed weapon blocks the shield."
	if not Items.take_from_bag(bag, item_id):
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
	refresh_look()
	return "Equipped %s." % Items.display_name(item_id)


func unequip_slot(slot: String) -> String:
	var current := str(equipped.get(slot, ""))
	if current == "":
		return ""
	bag.append(current)
	equipped[slot] = ""
	sync_weapon_grip()
	health = mini(health, max_health())
	refresh_look()
	return "Put %s in your bag." % Items.display_name(current)


func item_count(wanted: String) -> int:
	return Items.item_count(bag, wanted)


func bandage_count() -> int:
	return item_count("bandage")


func claim_hunt() -> String:
	if item_count("goblin_ear") < 3:
		return "You need 3 goblin ears. You have %d." % item_count("goblin_ear")
	for _ear in range(3):
		Items.take_from_bag(bag, "goblin_ear")
	var reward := 80
	var debt_paid := _debt_share_from(reward)
	coins += reward - debt_paid
	hunt_turnins += 1
	var text := "Turned in 3 goblin ears for 80 coins.%s" % _debt_share_text(debt_paid)
	if guild_rank == 0:
		text += complete_rank_quest()
	return text


func quest_state(quest_name: String) -> String:
	return str(quests.get(quest_name, "none"))


func accept_relic_quest() -> String:
	if str(quests.get("relic", "none")) != "none":
		return "Seraphine has already taken care of that."
	quests["relic"] = "accepted"
	return "Quest accepted: Relic Recovery. It shows in the guild Quests tab."


func claim_relic() -> String:
	var state := str(quests.get("relic", "none"))
	if state == "turned_in":
		return "The relic quest is complete."
	if state != "accepted":
		return "No relic quest is active. Talk to Seraphine at the guild."
	if item_count("relic") < 1:
		return "You need the Sealed Relic. You have none."
	Items.take_from_bag(bag, "relic")
	var reward := 120
	var debt_paid := _debt_share_from(reward)
	coins += reward - debt_paid
	relic_turnins += 1
	quests["relic"] = "turned_in"
	var text := "Returned the Sealed Relic for 120 coins.%s" % _debt_share_text(debt_paid)
	if guild_rank == 0:
		text += complete_rank_quest()
	return text


func complete_rank_quest() -> String:
	if guild_rank >= 7:
		return ""
	if rank_quests < RANK_QUESTS_FOR_PROMOTION:
		rank_quests += 1
	if rank_quests >= RANK_QUESTS_FOR_PROMOTION and debt > 0:
		return " Rank %s quests: %d / %d. Your guild debt blocks promotion." % [guild_rank_name(), rank_quests, RANK_QUESTS_FOR_PROMOTION]
	var promoted := _promote_if_ready()
	if promoted != "":
		return promoted
	return " Rank %s quests: %d / %d." % [guild_rank_name(), rank_quests, RANK_QUESTS_FOR_PROMOTION]


func _promote_if_ready() -> String:
	if guild_rank >= 7:
		return ""
	if rank_quests >= RANK_QUESTS_FOR_PROMOTION:
		guild_rank += 1
		rank_quests = 0
		return " Guild rank is now %s." % guild_rank_name()
	return ""


func _debt_share_from(amount: int) -> int:
	if debt <= 0 or amount <= 0:
		return 0
	var share := int(floor(float(amount) * float(DeathRules.REWARD_DEBT_SHARE)))
	var paid := mini(debt, share)
	debt -= paid
	return paid


func _debt_share_text(debt_paid: int) -> String:
	if debt_paid <= 0:
		return ""
	if debt_paid == 1:
		return " 1 coin goes to your guild debt."
	return " %d coins go to your guild debt." % debt_paid


func pay_debt() -> String:
	if debt <= 0:
		return "You have no guild debt."
	var paid := mini(coins, debt)
	if paid <= 0:
		return "You have no coins to pay. Guild debt: %d coins." % debt
	coins -= paid
	debt -= paid
	var text := "Paid %d coins to the guild. Guild debt: %d coins." % [paid, debt]
	if debt <= 0:
		text += _promote_if_ready()
	return text


func guild_rank_name() -> String:
	var ranks := ["F", "E", "D", "C", "B", "A", "S", "SS"]
	return ranks[clampi(guild_rank, 0, ranks.size() - 1)]


func in_dungeon() -> bool:
	var at := global_position
	if at.x > -960.0 and at.x < -390.0 and at.y > 0.0 and at.y < 540.0:
		return true
	return at.x > -1000.0 and at.x < 200.0 and at.y > 3000.0 and at.y < 5100.0


func use_from_bag(item_id: String) -> String:
	var parsed := Items.parse_item_string(item_id)
	var item := Items.get_item(parsed.id)
	if str(item.get("use", "")) == "dungeon_exit":
		if not in_dungeon():
			return "The dungeon exit only works inside the dungeon."
		if not Items.take_from_bag(bag, item_id):
			return "That is not in your bag."
		global_position = Vector2(-900, 560)
		return "The dungeon exit takes you outside."
	var heal := int(item.get("heal", 0))
	var heal_percent := int(item.get("heal_percent", 0))
	if heal_percent > 0:
		heal = int(round(float(max_health()) * float(heal_percent) / 100.0))
	var magic_gain := int(item.get("magic", 0))
	var hunger_gain := int(item.get("hunger", 0))
	var slot := str(item.get("heal_slot", ""))
	if heal <= 0 and magic_gain <= 0 and hunger_gain <= 0:
		return "That cannot be used."
	var useful := false
	if heal > 0 and health < max_health():
		useful = true
	if magic_gain > 0 and magic < max_magic():
		useful = true
	if hunger_gain > 0 and hunger < HUNGER_MAX:
		useful = true
	if not useful:
		if heal > 0 and magic_gain <= 0 and hunger_gain <= 0:
			return "Your health is already full."
		if magic_gain > 0 and heal <= 0 and hunger_gain <= 0:
			return "Your magic is already full."
		if hunger_gain > 0 and heal <= 0 and magic_gain <= 0:
			return "You are not hungry."
		return "You don't need that right now."
	if slot != "" and heal_active(slot):
		return _heal_busy_text(slot)
	if not Items.take_from_bag(bag, item_id):
		return "That is not in your bag."
	if hunger_gain > 0:
		hunger = minf(HUNGER_MAX, hunger + float(hunger_gain))
	var minutes := int(item.get("heal_minutes", 0))
	if slot == "" or minutes <= 0:
		if heal > 0:
			health = mini(max_health(), health + heal)
		if magic_gain > 0:
			magic = mini(max_magic(), magic + magic_gain)
		return "Restored."
	heal_effects[slot] = {
		"item": item_id,
		"health": heal,
		"magic": magic_gain,
		"duration": minutes,
		"ends": world_minutes() + minutes,
		"restored_health": 0,
		"restored_magic": 0,
	}
	return "%s will restore over %s." % [item.get("name", parsed.id), _duration_text(minutes)]


func room_is_rented(room_index: int) -> bool:
	if room_index < 0 or room_index >= inn_room_until.size():
		return false
	return int(inn_room_until[room_index]) > world_minutes()


func room_hours_left(room_index: int) -> int:
	if not room_is_rented(room_index):
		return 0
	var left := int(inn_room_until[room_index]) - world_minutes()
	return int(ceil(float(left) / 60.0))


func rent_inn_room(room_index: int) -> String:
	const ROOM_PRICE := 20
	if room_index < 0 or room_index >= inn_room_until.size():
		return "That room is not here."
	if room_is_rented(room_index):
		return "Room %d is already yours for %d more hours." % [room_index + 1, room_hours_left(room_index)]
	if coins < ROOM_PRICE:
		return "A room costs %d coins." % ROOM_PRICE
	coins -= ROOM_PRICE
	inn_room_until[room_index] = world_minutes() + 24 * 60
	return "You rented room %d for 24 hours." % (room_index + 1)


func house_is_rented() -> bool:
	return int(house_until) > world_minutes()


func house_minutes_left() -> int:
	if not house_is_rented():
		return 0
	return int(house_until) - world_minutes()


func house_days_left() -> int:
	var left := house_minutes_left()
	if left <= 0:
		return 0
	return int(ceil(float(left) / 1440.0))


func rent_house() -> String:
	if house_is_rented():
		var days := house_days_left()
		return "The house is already yours for %d more %s." % [days, "day" if days == 1 else "days"]
	if coins < HOUSE_RENT_PRICE:
		return "Renting the house costs %d coins for %d days." % [HOUSE_RENT_PRICE, HOUSE_RENT_DAYS]
	coins -= HOUSE_RENT_PRICE
	house_until = world_minutes() + HOUSE_RENT_DAYS * 24 * 60
	return "You rented the house for %d days." % HOUSE_RENT_DAYS


func collect_spoils() -> Dictionary:
	var amount := 10 + randi() % 11
	coins += amount
	var item_id := ""
	if randf() < 0.4:
		item_id = Items.random_drop()
		bag.append(item_id)
	return {"coins": amount, "item": item_id}


func weapon_hands() -> int:
	var item_str := str(equipped.get("weapon", ""))
	if item_str == "":
		return 1
	var item := Items.get_item(Items.base_id(item_str))
	if item.is_empty():
		return 1
	return int(item.get("hands", 1))


func clock_text() -> String:
	var hour := int(minute_of_day / 60)
	var mins := minute_of_day % 60
	return "Day %d   %02d:%02d" % [day, hour, mins]


func world_minutes() -> int:
	return (day - 1) * 24 * 60 + minute_of_day


func heal_active(slot: String) -> bool:
	if not heal_effects.has(slot):
		return false
	return world_minutes() < int(heal_effects[slot].get("ends", 0))


func tick_heals() -> void:
	var now := world_minutes()
	var finished: Array[String] = []
	for slot in heal_effects.keys():
		var effect: Dictionary = heal_effects[slot]
		var duration := maxi(1, int(effect.get("duration", 1)))
		var ends := int(effect.get("ends", now))
		var start := ends - duration
		var elapsed := clampi(now - start, 0, duration)
		var health_target := int(effect.get("health", 0))
		var magic_target := int(effect.get("magic", 0))
		if elapsed < duration:
			health_target = int(floor(float(health_target) * float(elapsed) / float(duration)))
			magic_target = int(floor(float(magic_target) * float(elapsed) / float(duration)))
		var health_gain := health_target - int(effect.get("restored_health", 0))
		var magic_gain := magic_target - int(effect.get("restored_magic", 0))
		if health_gain > 0:
			health = mini(max_health(), health + health_gain)
		if magic_gain > 0:
			magic = mini(max_magic(), magic + magic_gain)
		effect["restored_health"] = health_target
		effect["restored_magic"] = magic_target
		heal_effects[slot] = effect
		if now >= ends:
			finished.append(str(slot))
	for slot in finished:
		heal_effects.erase(slot)


func heal_status_text() -> String:
	tick_heals()
	var parts: PackedStringArray = []
	for slot in ["food", "drink", "meal", "bandage"]:
		if not heal_active(slot):
			continue
		var effect: Dictionary = heal_effects[slot]
		var left := int(effect.get("ends", 0)) - world_minutes()
		var name := Items.display_name(str(effect.get("item", "")))
		parts.append("%s, %s left" % [name, _duration_text(left)])
	if parts.is_empty():
		return ""
	return "Healing: " + ", ".join(parts)


func _heal_busy_text(slot: String) -> String:
	match slot:
		"food":
			return "You are already eating."
		"drink":
			return "You are already drinking."
		"meal":
			return "You are already eating a meal."
		"bandage":
			return "You already have a bandage on."
		_:
			return "That heal is already active."


func _duration_text(minutes: int) -> String:
	if minutes >= 60 and minutes % 60 == 0:
		var hours := int(minutes / 60)
		return "%d hour" % hours if hours == 1 else "%d hours" % hours
	if minutes >= 60:
		return "%d hours %d min" % [int(minutes / 60), minutes % 60]
	return "%d min" % minutes


func advance_minutes(amount: int) -> void:
	minute_of_day += amount
	while minute_of_day >= 24 * 60:
		minute_of_day -= 24 * 60
		day += 1
	_drain_needs(amount)
	tick_heals()


func _drain_needs(minutes: int) -> void:
	if minutes <= 0:
		return
	energy = maxf(0.0, energy - float(minutes) * ENERGY_MAX / (ENERGY_DRAIN_HOURS * 60.0))
	hunger = maxf(0.0, hunger - float(minutes) * HUNGER_MAX / (HUNGER_DRAIN_HOURS * 60.0))


func drain_from_combat() -> void:
	energy = maxf(0.0, energy - COMBAT_ENERGY_DRAIN)
	hunger = maxf(0.0, hunger - COMBAT_HUNGER_DRAIN)


func sleep_hours(hours: int) -> void:
	advance_minutes(hours * 60)
	energy = ENERGY_MAX
	_restore_from_sleep()


func sleep_until_morning() -> void:
	var morning := 6 * 60
	var elapsed := 0
	if minute_of_day <= morning:
		elapsed = morning - minute_of_day
		minute_of_day = morning
	else:
		elapsed = (24 * 60 - minute_of_day) + morning
		minute_of_day = morning
		day += 1
	_drain_needs(elapsed)
	energy = ENERGY_MAX
	tick_heals()
	_restore_from_sleep()


func _restore_from_sleep() -> void:
	health = mini(max_health(), health + SLEEP_RESTORE)
	magic = mini(max_magic(), magic + SLEEP_RESTORE)


func note_travel(distance: float, screen_width: float) -> void:
	if distance <= 0.0 or screen_width <= 0.0:
		return
	walk_minutes += distance / screen_width * WALK_SCREEN_MINUTES
	var whole := int(walk_minutes)
	if whole <= 0:
		return
	advance_minutes(whole)
	walk_minutes -= float(whole)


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
	var value := 100.0 + float(combat_speed()) * 14.0
	if is_exhausted():
		value *= EXHAUSTED_MOVE_MULTIPLIER
	return value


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


func armor_text() -> String:
	if armor_level >= MAX_LEVEL:
		return "Max level"
	return "%d / %d" % [armor_experience, exp_for_level(armor_level)]


func mining_text() -> String:
	if mining_level >= MAX_LEVEL:
		return "Max level"
	return "%d / %d" % [mining_experience, exp_for_level(mining_level)]


func blacksmith_text() -> String:
	if blacksmith_level >= MAX_LEVEL:
		return "Max level"
	return "%d / %d" % [blacksmith_experience, exp_for_level(blacksmith_level)]


func monster_experience(monster_level: int) -> int:
	var fight_level := maxi(monster_level, 1)
	var base := 40 + fight_level * 10
	var gap := level - fight_level
	var gained := base
	if gap > 0:
		gained = int(round(float(base) * (1.0 - 0.02 * float(gap))))
	return maxi(1, gained)


func gain_experience(amount: int) -> int:
	return _gain_level_exp(amount, "player")


func gain_mastery_experience(amount: int) -> int:
	return _gain_level_exp(amount, "sword")


func gain_armor_experience(amount: int) -> int:
	return _gain_level_exp(amount, "armor")


func gain_mining_experience(amount: int) -> int:
	return _gain_level_exp(amount, "mining")


func gain_blacksmith_experience(amount: int) -> int:
	return _gain_level_exp(amount, "blacksmith")


func _track_level(track: String) -> int:
	if track == "sword":
		return mastery_level
	if track == "armor":
		return armor_level
	if track == "mining":
		return mining_level
	if track == "blacksmith":
		return blacksmith_level
	return level


func _track_exp(track: String) -> int:
	if track == "sword":
		return mastery_experience
	if track == "armor":
		return armor_experience
	if track == "mining":
		return mining_experience
	if track == "blacksmith":
		return blacksmith_experience
	return experience


func _set_track_level(track: String, value: int) -> void:
	if track == "sword":
		mastery_level = value
	elif track == "armor":
		armor_level = value
	elif track == "mining":
		mining_level = value
	elif track == "blacksmith":
		blacksmith_level = value
	else:
		level = value


func _set_track_exp(track: String, value: int) -> void:
	if track == "sword":
		mastery_experience = value
	elif track == "armor":
		armor_experience = value
	elif track == "mining":
		mining_experience = value
	elif track == "blacksmith":
		blacksmith_experience = value
	else:
		experience = value


func _gain_level_exp(amount: int, track: String) -> int:
	if amount <= 0:
		return 0
	if _track_level(track) >= MAX_LEVEL:
		return 0
	_set_track_exp(track, _track_exp(track) + amount)
	var gained := 0
	while true:
		var current_level := _track_level(track)
		if current_level >= MAX_LEVEL:
			break
		var need := exp_for_level(current_level)
		if _track_exp(track) < need:
			break
		_set_track_exp(track, _track_exp(track) - need)
		_set_track_level(track, current_level + 1)
		if track == "player":
			strength += 2
			speed += 2
			vitality += 2
			if level % 5 == 0:
				luck += 1
		gained += 1
	if _track_level(track) >= MAX_LEVEL:
		_set_track_exp(track, 0)
	if track == "player" and gained > 0:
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


func _snap_camera() -> void:
	camera.offset = global_position.round() - global_position


func _process(_delta: float) -> void:
	_snap_camera()


func _update_camera_floor() -> void:
	if global_position.y < 700.0:
		camera.limit_bottom = 896
	else:
		camera.limit_bottom = int(MAP_SIZE.y)


func _physics_process(_delta: float) -> void:
	_update_camera_floor()
	_snap_camera()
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

	var before := global_position
	velocity = direction * move_speed()
	move_and_slide()
	var screen_width := get_viewport().get_visible_rect().size.x / camera.zoom.x
	note_travel(before.distance_to(global_position), screen_width)


func refresh_look() -> void:
	var look := get_node_or_null("Look")
	if look != null and look.has_method("refresh"):
		look.refresh()