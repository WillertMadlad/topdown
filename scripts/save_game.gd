extends RefCounted

const SLOT_COUNT := 5
static var load_on_start := false
static var pending_slot := 1
static var active_slot := 0
static var pending_player_name := ""


static func slot_path(slot: int) -> String:
	return "user://save_slot_%d.json" % slot


static func has_slot(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))


static func delete_slot(slot: int) -> bool:
	if not has_slot(slot):
		return false
	var folder := DirAccess.open("user://")
	if folder == null:
		return false
	return folder.remove("save_slot_%d.json" % slot) == OK


static func summary(slot: int) -> String:
	if not has_slot(slot):
		return "Slot %d    Empty" % slot
	var data = _read_slot(slot)
	if data.is_empty():
		return "Slot %d    Empty" % slot
	var minute := int(data.get("minute_of_day", 8 * 60))
	var hour := int(minute / 60)
	var mins := minute % 60
	var hero := str(data.get("player_name", ""))
	if hero == "":
		hero = "Hero"
	return "Slot %d   %s   Lv %d   Day %d  %02d:%02d" % [
		slot,
		hero,
		int(data.get("level", 1)),
		int(data.get("day", 1)),
		hour,
		mins,
	]


static func save_player(player: Node, slot: int) -> bool:
	var data := {
		"position": [player.global_position.x, player.global_position.y],
		"strength": player.strength,
		"speed": player.speed,
		"vitality": player.vitality,
		"luck": player.luck,
		"player_name": player.player_name,
		"level": player.level,
		"experience": player.experience,
		"magic": player.magic,
		"health": player.health,
		"mastery_level": player.mastery_level,
		"mastery_experience": player.mastery_experience,
		"armor_level": player.armor_level,
		"armor_experience": player.armor_experience,
		"mining_level": player.mining_level,
		"mining_experience": player.mining_experience,
		"blacksmith_level": player.blacksmith_level,
		"blacksmith_experience": player.blacksmith_experience,
		"two_handed": player.two_handed,
		"day": player.day,
		"minute_of_day": player.minute_of_day,
		"coins": player.coins,
		"debt": player.debt,
		"rescuer": player.rescuer,
		"inn_rooms": player.inn_room_until,
		"house_until": player.house_until,
		"guild_rank": player.guild_rank,
		"rank_quests": player.rank_quests,
		"hunt_turnins": player.hunt_turnins,
		"relic_turnins": player.relic_turnins,
		"quests": player.quests,
		"chest_opened": player.chest_opened,
		"heal_effects": player.heal_effects,
		"hunger": player.hunger,
		"energy": player.energy,
		"bag": player.bag,
		"equipped": player.equipped,
		"enemies": _enemy_states(player),
		"ore_rocks": _ore_rock_states(player),
	}
	var file := FileAccess.open(slot_path(slot), FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	active_slot = slot
	return true


static func apply_slot(player: Node, slot: int) -> bool:
	var data := _read_slot(slot)
	if data.is_empty():
		return false
	player.strength = int(data.get("strength", player.strength))
	player.speed = int(data.get("speed", player.speed))
	player.vitality = int(data.get("vitality", player.vitality))
	player.luck = int(data.get("luck", player.luck))
	player.player_name = str(data.get("player_name", ""))
	player.level = int(data.get("level", player.level))
	player.experience = int(data.get("experience", player.experience))
	player.mastery_level = int(data.get("mastery_level", player.mastery_level))
	player.mastery_experience = int(data.get("mastery_experience", player.mastery_experience))
	player.armor_level = int(data.get("armor_level", player.armor_level))
	player.armor_experience = int(data.get("armor_experience", player.armor_experience))
	player.mining_level = int(data.get("mining_level", 1))
	player.mining_experience = int(data.get("mining_experience", 0))
	player.blacksmith_level = int(data.get("blacksmith_level", 1))
	player.blacksmith_experience = int(data.get("blacksmith_experience", 0))
	player.day = int(data.get("day", 1))
	player.minute_of_day = int(data.get("minute_of_day", 8 * 60))
	player.coins = int(data.get("coins", 0))
	player.debt = int(data.get("debt", 0))
	player.rescuer = str(data.get("rescuer", ""))
	player.guild_rank = int(data.get("guild_rank", 0))
	player.rank_quests = int(data.get("rank_quests", 0))
	player.hunt_turnins = int(data.get("hunt_turnins", 0))
	player.relic_turnins = int(data.get("relic_turnins", 0))
	player.quests = {"relic": "none"}
	var saved_quests = data.get("quests", {})
	if typeof(saved_quests) == TYPE_DICTIONARY:
		for quest_name in player.quests.keys():
			player.quests[quest_name] = str(saved_quests.get(quest_name, "none"))
	player.chest_opened = bool(data.get("chest_opened", false))
	player.heal_effects = {}
	var saved_heals = data.get("heal_effects", {})
	if typeof(saved_heals) == TYPE_DICTIONARY:
		player.heal_effects = saved_heals
	player.tick_heals()
	player.hunger = clampf(float(data.get("hunger", float(player.HUNGER_MAX))), 0.0, float(player.HUNGER_MAX))
	player.energy = clampf(float(data.get("energy", float(player.ENERGY_MAX))), 0.0, float(player.ENERGY_MAX))
	player.inn_room_until = [0, 0, 0]
	var saved_rooms = data.get("inn_rooms", [])
	if typeof(saved_rooms) == TYPE_ARRAY:
		for room_index in range(mini(3, saved_rooms.size())):
			player.inn_room_until[room_index] = int(saved_rooms[room_index])
	player.house_until = int(data.get("house_until", 0))
	player.bag.clear()
	for item_id in data.get("bag", []):
		player.bag.append(str(item_id))
	if data.has("equipped"):
		var gear = data.get("equipped", {})
		for gear_slot in player.equipped.keys():
			player.equipped[gear_slot] = str(gear.get(gear_slot, ""))
		player.sync_weapon_grip()
	else:
		player.set_two_handed(bool(data.get("two_handed", false)))
	player.health = mini(int(data.get("health", player.max_health())), player.max_health())
	player.magic = int(data.get("magic", player.max_magic()))
	if player.has_method("refresh_look"):
		player.refresh_look()
	var pos = data.get("position", [player.global_position.x, player.global_position.y])
	player.global_position = Vector2(float(pos[0]), float(pos[1]))
	active_slot = slot
	return true


static func apply_enemies(world: Node, slot: int) -> void:
	var states = _read_slot(slot).get("enemies", {})
	if typeof(states) != TYPE_DICTIONARY:
		return
	for child in world.get_children():
		if not states.has(str(child.name)) or not child.has_method("apply_respawn_state"):
			continue
		child.apply_respawn_state(states[str(child.name)])


static func apply_ore_rocks(world: Node, slot: int) -> void:
	var states = _read_slot(slot).get("ore_rocks", {})
	if typeof(states) != TYPE_DICTIONARY:
		return
	for child in world.get_children():
		if not states.has(str(child.name)) or not child.has_method("apply_respawn_state"):
			continue
		child.apply_respawn_state(states[str(child.name)])


static func _enemy_states(player: Node) -> Dictionary:
	var states := {}
	var world := player.get_parent()
	if world == null:
		return states
	for child in world.get_children():
		if not child.has_method("respawn_state") or int(child.respawn_hours) <= 0:
			continue
		states[str(child.name)] = child.respawn_state()
	return states


static func _ore_rock_states(player: Node) -> Dictionary:
	var states := {}
	var world := player.get_parent()
	if world == null:
		return states
	for child in world.get_children():
		if not child.has_method("respawn_state") or child.get_script().resource_path != "res://scripts/ore_rock.gd":
			continue
		states[str(child.name)] = child.respawn_state()
	return states


static func _read_slot(slot: int) -> Dictionary:
	if not has_slot(slot):
		return {}
	var file := FileAccess.open(slot_path(slot), FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed