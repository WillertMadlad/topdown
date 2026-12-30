extends RefCounted

const CATALOG := {
	"wooden_sword": {
		"name": "Wooden Sword",
		"slot": "weapon",
		"hands": 1,
		"price": 15,
		"bonuses": {"strength": 1},
		"blurb": "One-hand. +1 Strength",
	},
	"iron_sword": {
		"name": "Iron Sword",
		"slot": "weapon",
		"hands": 1,
		"price": 45,
		"bonuses": {"strength": 3},
		"blurb": "One-hand. +3 Strength",
	},
	"greatsword": {
		"name": "Greatsword",
		"slot": "weapon",
		"hands": 2,
		"price": 80,
		"bonuses": {"strength": 5},
		"blurb": "Two-hand. +5 Strength",
	},
	"round_shield": {
		"name": "Round Shield",
		"slot": "shield",
		"hands": 0,
		"price": 25,
		"bonuses": {"defence": 2},
		"blurb": "+2 Defence",
	},
	"iron_shield": {
		"name": "Iron Shield",
		"slot": "shield",
		"hands": 0,
		"price": 55,
		"bonuses": {"defence": 4},
		"blurb": "+4 Defence",
	},
	"leather_helm": {
		"name": "Leather Helm",
		"slot": "helm",
		"hands": 0,
		"price": 20,
		"bonuses": {"defence": 1},
		"blurb": "+1 Defence",
	},
	"leather_body": {
		"name": "Leather Vest",
		"slot": "body",
		"hands": 0,
		"price": 35,
		"bonuses": {"defence": 3},
		"blurb": "+3 Defence",
	},
	"leather_legs": {
		"name": "Leather Legs",
		"slot": "legs",
		"hands": 0,
		"price": 20,
		"bonuses": {"defence": 2},
		"blurb": "+2 Defence",
	},
	"leather_gloves": {
		"name": "Leather Gloves",
		"slot": "gloves",
		"hands": 0,
		"price": 18,
		"bonuses": {"defence": 1},
		"blurb": "+1 Defence",
	},
	"leather_boots": {
		"name": "Leather Boots",
		"slot": "boots",
		"hands": 0,
		"price": 18,
		"bonuses": {"defence": 1},
		"blurb": "+1 Defence",
	},
	"bone_helm": {
		"name": "Bone Helm",
		"slot": "helm",
		"hands": 0,
		"price": 0,
		"bonuses": {"defence": 3},
		"blurb": "+3 Defence",
	},
	"bone_shield": {
		"name": "Bone Shield",
		"slot": "shield",
		"hands": 0,
		"price": 0,
		"bonuses": {"defence": 5},
		"blurb": "+5 Defence",
	},
	"goblin_boots": {
		"name": "Goblin Boots",
		"slot": "boots",
		"hands": 0,
		"price": 0,
		"bonuses": {"defence": 2},
		"blurb": "+2 Defence",
	},
	"bone_sword": {
		"name": "Bone Sword",
		"slot": "weapon",
		"hands": 1,
		"price": 0,
		"bonuses": {"strength": 6},
		"blurb": "One-hand. +6 Strength",
	},
	"bone_greatsword": {
		"name": "Bone Greatsword",
		"slot": "weapon",
		"hands": 2,
		"price": 0,
		"bonuses": {"strength": 8},
		"blurb": "Two-hand. +8 Strength",
	},
	"iron_helm": {
		"name": "Iron Helm",
		"slot": "helm",
		"hands": 0,
		"price": 0,
		"bonuses": {"defence": 6},
		"blurb": "+6 Defence",
	},
	"iron_tower_shield": {
		"name": "Iron Tower Shield",
		"slot": "shield",
		"hands": 0,
		"price": 0,
		"bonuses": {"defence": 8},
		"blurb": "+8 Defence",
	},
	"iron_boots": {
		"name": "Iron Boots",
		"slot": "boots",
		"hands": 0,
		"price": 0,
		"bonuses": {"defence": 4},
		"blurb": "+4 Defence",
	},
	"iron_longsword": {
		"name": "Iron Longsword",
		"slot": "weapon",
		"hands": 1,
		"price": 0,
		"bonuses": {"strength": 9},
		"blurb": "One-hand. +9 Strength",
	},
	"iron_greatsword": {
		"name": "Iron Greatsword",
		"slot": "weapon",
		"hands": 2,
		"price": 0,
		"bonuses": {"strength": 12},
		"blurb": "Two-hand. +12 Strength",
	},
	"bandit_knife": {
		"name": "Bandit Knife",
		"slot": "weapon",
		"hands": 1,
		"price": 12,
		"bonuses": {"strength": 1},
		"blurb": "One-hand. +1 Strength",
	},
	"torn_cloak": {
		"name": "Torn Cloak",
		"slot": "body",
		"hands": 0,
		"price": 10,
		"bonuses": {"defence": 1},
		"blurb": "+1 Defence",
	},
	"chiefs_vest": {
		"name": "Chief's Vest",
		"slot": "body",
		"hands": 0,
		"price": 60,
		"bonuses": {"defence": 5},
		"blurb": "+5 Defence",
	},
	"goblin_ear": {
		"name": "Goblin Ear",
		"slot": "",
		"hands": 0,
		"price": 16,
		"bonuses": {},
		"blurb": "Turn in 3 at the Goblin Hunt.",
	},
	"bone": {
		"name": "Bone",
		"slot": "",
		"hands": 0,
		"price": 8,
		"bonuses": {},
		"blurb": "A bone left by a skeleton.",
	},
	"iron_ore": {
		"name": "Iron Ore",
		"slot": "",
		"hands": 0,
		"price": 12,
		"bonuses": {},
		"blurb": "Raw iron from the dungeon.",
	},
	"coal_ore": {
		"name": "Coal Ore",
		"slot": "",
		"hands": 0,
		"price": 14,
		"bonuses": {},
		"blurb": "Raw coal from the dungeon.",
	},
	"mythril_ore": {
		"name": "Mythril Ore",
		"slot": "",
		"hands": 0,
		"price": 20,
		"bonuses": {},
		"blurb": "Raw mythril from the dungeon.",
	},
	"adamant_ore": {
		"name": "Adamant Ore",
		"slot": "",
		"hands": 0,
		"price": 26,
		"bonuses": {},
		"blurb": "Raw adamant from the dungeon.",
	},
	"ebony_ore": {
		"name": "Ebony Ore",
		"slot": "",
		"hands": 0,
		"price": 34,
		"bonuses": {},
		"blurb": "Raw ebony from the dungeon.",
	},
	"starfall_ore": {
		"name": "Starfall Ore",
		"slot": "",
		"hands": 0,
		"price": 44,
		"bonuses": {},
		"blurb": "Raw starfall from the dungeon.",
	},
	"relic": {
		"name": "Sealed Relic",
		"slot": "",
		"hands": 0,
		"price": 0,
		"bonuses": {},
		"blurb": "A quest item. Bring it to the Guild.",
	},
	"dungeon_exit": {
		"name": "Dungeon Exit",
		"slot": "",
		"hands": 0,
		"price": 35,
		"use": "dungeon_exit",
		"bonuses": {},
		"blurb": "One use. Teleports you out of the dungeon.",
	},
	"bandage": {
		"name": "Bandage",
		"slot": "",
		"hands": 0,
		"price": 10,
		"heal": 0,
		"heal_percent": 10,
		"heal_slot": "bandage",
		"heal_minutes": 60,
		"bonuses": {},
		"blurb": "Restores 10% health over 1 hour. One at a time.",
	},
	"bread": {
		"name": "Bread",
		"slot": "",
		"hands": 0,
		"price": 8,
		"heal": 0,
		"heal_percent": 20,
		"heal_slot": "food",
		"heal_minutes": 720,
		"hunger": 35,
		"bonuses": {},
		"blurb": "Restores 20% health over 12 hours and 35 hunger.",
	},
	"stew": {
		"name": "Stew",
		"slot": "",
		"hands": 0,
		"price": 18,
		"heal": 0,
		"heal_percent": 30,
		"heal_slot": "meal",
		"heal_minutes": 720,
		"hunger": 65,
		"bonuses": {},
		"blurb": "Inn meal. Restores 30% health over 12 hours and 65 hunger.",
	},
	"ale": {
		"name": "Ale",
		"slot": "",
		"hands": 0,
		"price": 7,
		"magic": 15,
		"heal_slot": "drink",
		"heal_minutes": 720,
		"hunger": 10,
		"bonuses": {},
		"blurb": "Restores 15 magic over 12 hours and 10 hunger.",
	},
	"cider": {
		"name": "Cider",
		"slot": "",
		"hands": 0,
		"price": 12,
		"magic": 30,
		"heal_slot": "drink",
		"heal_minutes": 720,
		"hunger": 15,
		"bonuses": {},
		"blurb": "Restores 30 magic over 12 hours and 15 hunger.",
	},
	"dried_meat": {
		"name": "Dried Meat",
		"slot": "",
		"hands": 0,
		"price": 6,
		"hunger": 25,
		"bonuses": {},
		"blurb": "Chewy goblin meat. Restores 25 hunger.",
	},
}

const INN_IDS := ["bread", "ale", "cider"]
const INN_MEAL_IDS := ["stew"]

const DUNGEON_IDS := ["dungeon_exit", "bandage", "bread"]

const SHOP_IDS := [
	"wooden_sword",
	"iron_sword",
	"greatsword",
	"round_shield",
	"iron_shield",
	"leather_helm",
	"leather_body",
	"leather_legs",
	"leather_gloves",
	"leather_boots",
]

const DROP_IDS := ["bandage", "bandage", "bandit_knife", "torn_cloak"]

const RECIPES := {
	"bone_helm": {
		"category": "bone",
		"base_item": "leather_helm",
		"result": "bone_helm",
		"cost": 15,
		"materials": {"bone": 3},
		"stat": "defence",
		"base_value": 3,
	},
	"bone_shield": {
		"category": "bone",
		"base_item": "round_shield",
		"result": "bone_shield",
		"cost": 25,
		"materials": {"bone": 5},
		"stat": "defence",
		"base_value": 5,
	},
	"goblin_boots": {
		"category": "bone",
		"base_item": "leather_boots",
		"result": "goblin_boots",
		"cost": 10,
		"materials": {"goblin_ear": 3},
		"stat": "defence",
		"base_value": 2,
	},
	"bone_sword": {
		"category": "bone",
		"base_item": "iron_sword",
		"result": "bone_sword",
		"cost": 40,
		"materials": {"bone": 5},
		"stat": "strength",
		"base_value": 6,
	},
	"bone_greatsword": {
		"category": "bone",
		"base_item": "greatsword",
		"result": "bone_greatsword",
		"cost": 60,
		"materials": {"bone": 5},
		"stat": "strength",
		"base_value": 8,
	},
	"iron_helm": {
		"category": "iron",
		"base_item": "bone_helm",
		"result": "iron_helm",
		"cost": 40,
		"materials": {"iron_ore": 3},
		"stat": "defence",
		"base_value": 6,
	},
	"iron_tower_shield": {
		"category": "iron",
		"base_item": "bone_shield",
		"result": "iron_tower_shield",
		"cost": 60,
		"materials": {"iron_ore": 5},
		"stat": "defence",
		"base_value": 8,
	},
	"iron_boots": {
		"category": "iron",
		"base_item": "goblin_boots",
		"result": "iron_boots",
		"cost": 25,
		"materials": {"iron_ore": 2},
		"stat": "defence",
		"base_value": 4,
	},
	"iron_longsword": {
		"category": "iron",
		"base_item": "bone_sword",
		"result": "iron_longsword",
		"cost": 70,
		"materials": {"iron_ore": 3},
		"stat": "strength",
		"base_value": 9,
	},
	"iron_greatsword": {
		"category": "iron",
		"base_item": "bone_greatsword",
		"result": "iron_greatsword",
		"cost": 90,
		"materials": {"iron_ore": 5},
		"stat": "strength",
		"base_value": 12,
	},
}

const ORE_SKILL_PER_LEVEL := {
	"iron_ore": 5.0,
	"coal_ore": 4.5,
	"mythril_ore": 4.0,
	"adamant_ore": 3.5,
	"ebony_ore": 3.0,
	"starfall_ore": 2.5,
}

const QUALITY_BONUS_TABLE := {
	"tier_0_name": "Broken",
	"tier_1_name": "Common",
	"tier_2_name": "Uncommon",
	"tier_3_name": "Rare",
	"tier_4_name": "Epic",
	"tier_5_name": "Legendary",
	"threshold_1": 20,
	"threshold_2": 40,
	"threshold_3": 65,
	"threshold_4": 85,
	"threshold_5": 95,
	"bonus_0": -2,
	"bonus_1": 0,
	"bonus_2": 1,
	"bonus_3": 2,
	"bonus_4": 3,
	"bonus_5": 4,
}


static func get_item(item_id: String) -> Dictionary:
	var resolved := base_id(item_id)
	if not CATALOG.has(resolved):
		return {}
	var item: Dictionary = CATALOG[resolved].duplicate()
	item["id"] = resolved
	return item


static func is_crafted_item(item_id: String) -> bool:
	var target := base_id(item_id)
	for recipe_id in RECIPES.keys():
		var recipe: Dictionary = RECIPES[recipe_id]
		if str(recipe.result) == target:
			return true
	return false


static func display_name(item_id: String) -> String:
	var item := get_item(item_id)
	if item.is_empty():
		return "Unknown"
	var item_name := str(item.get("name", item_id))
	if is_crafted_item(item_id):
		return "%s %s" % [quality_tier_name(quality(item_id)), item_name]
	return item_name


static func sell_price(item_id: String) -> int:
	return maxi(1, int(get_item(item_id).get("price", 2)) / 2)


static func random_drop() -> String:
	return DROP_IDS[randi() % DROP_IDS.size()]


const ITEM_ALIASES := {
	"reinforced_sword": "bone_sword",
	"forged_greatsword": "bone_greatsword",
}


static func base_id(item_string: String) -> String:
	var parts := item_string.split("#")
	var id := str(item_string)
	if parts.size() > 1:
		id = str(parts[0])
	if ITEM_ALIASES.has(id):
		return str(ITEM_ALIASES[id])
	return id


static func quality(item_string: String) -> int:
	var parts := item_string.split("#")
	if parts.size() > 1:
		return int(parts[1])
	return 50


static func make_item_string(base_id: String, quality: int) -> String:
	if quality < 0:
		quality = 0
	if quality > 100:
		quality = 100
	return "%s#%d" % [base_id, quality]


static func parse_item_string(item_string: String) -> Dictionary:
	return {"id": base_id(item_string), "quality": quality(item_string)}


static func stack_bag(bag: Array) -> Array:
	var counts := {}
	var order: Array[String] = []
	for raw_id in bag:
		var item_id := base_id(str(raw_id))
		var key := item_id
		if is_crafted_item(item_id):
			key = make_item_string(item_id, quality(str(raw_id)))
		if not counts.has(key):
			order.append(key)
		counts[key] = int(counts.get(key, 0)) + 1
	var rows: Array = []
	for key in order:
		rows.append({"id": base_id(key), "item": key, "count": int(counts[key])})
	return rows


static func take_oldest_from_bag(bag: Array, item_id: String, count: int = 1) -> Array:
	var taken: Array = []
	var target := base_id(item_id)
	var i := 0
	while i < bag.size() and taken.size() < count:
		if base_id(str(bag[i])) == target:
			var removed = bag[i]
			bag.remove_at(i)
			taken.append(removed)
		else:
			i += 1
	return taken


static func is_equipped(player: Object, item_string: String) -> bool:
	var target_base := base_id(str(item_string))
	for slot in player.equipped.keys():
		if base_id(str(player.equipped.get(slot, ""))) == target_base:
			return true
	return false


static func has_item(bag: Array, item_id: String) -> bool:
	for raw_id in bag:
		if base_id(str(raw_id)) == item_id:
			return true
	return false


static func item_count(bag: Array, item_id: String) -> int:
	var count := 0
	for raw_id in bag:
		if base_id(str(raw_id)) == item_id:
			count += 1
	return count


static func take_from_bag(bag: Array, item_id: String, count: int = 1) -> bool:
	var taken := 0
	var target := base_id(item_id)
	var exact_quality := item_id.contains("#")
	var want_quality := quality(item_id)
	var i := 0
	while i < bag.size() and taken < count:
		var raw := str(bag[i])
		var matches := base_id(raw) == target
		if matches and exact_quality:
			matches = quality(raw) == want_quality
		if matches:
			bag.remove_at(i)
			taken += 1
		else:
			i += 1
	return taken >= count


static func item_bonuses(item_string: String) -> Dictionary:
	var parsed := parse_item_string(str(item_string))
	var item := get_item(parsed.id)
	if item.is_empty():
		return {}
	var bonuses: Dictionary = item.get("bonuses", {}).duplicate()
	var stat := str(item.get("slot", ""))
	if stat == "weapon":
		stat = "strength"
	elif stat in ["shield", "helm", "body", "legs", "gloves", "boots"]:
		stat = "defence"
	if stat != "" and bonuses.has(stat):
		var quality_bonus := quality_bonus_for(parsed.quality)
		bonuses[stat] = int(bonuses[stat]) + quality_bonus
	return bonuses


static func ore_skill_per_level(ore_id: String) -> float:
	return float(ORE_SKILL_PER_LEVEL.get(base_id(ore_id), 5.0))


static func quality_tier_name(quality: int) -> String:
	var q := QUALITY_BONUS_TABLE
	if quality < q.threshold_1:
		return str(q.tier_0_name)
	if quality < q.threshold_2:
		return str(q.tier_1_name)
	if quality < q.threshold_3:
		return str(q.tier_2_name)
	if quality < q.threshold_4:
		return str(q.tier_3_name)
	if quality < q.threshold_5:
		return str(q.tier_4_name)
	return str(q.tier_5_name)


static func quality_bonus_for(quality: int) -> int:
	var q := QUALITY_BONUS_TABLE
	if quality < q.threshold_1:
		return q.bonus_0
	if quality < q.threshold_2:
		return q.bonus_1
	if quality < q.threshold_3:
		return q.bonus_2
	if quality < q.threshold_4:
		return q.bonus_3
	if quality < q.threshold_5:
		return q.bonus_4
	return q.bonus_5