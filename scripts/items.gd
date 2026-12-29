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
		"heal": 25,
		"heal_slot": "bandage",
		"heal_minutes": 60,
		"bonuses": {},
		"blurb": "Restores 25 health over 1 hour. One at a time.",
	},
	"bread": {
		"name": "Bread",
		"slot": "",
		"hands": 0,
		"price": 8,
		"heal": 20,
		"heal_slot": "food",
		"heal_minutes": 720,
		"bonuses": {},
		"blurb": "Restores 20 health over 12 hours.",
	},
	"stew": {
		"name": "Stew",
		"slot": "",
		"hands": 0,
		"price": 18,
		"heal": 45,
		"heal_slot": "meal",
		"heal_minutes": 720,
		"bonuses": {},
		"blurb": "Inn meal. Restores 45 health over 12 hours.",
	},
	"ale": {
		"name": "Ale",
		"slot": "",
		"hands": 0,
		"price": 7,
		"magic": 15,
		"heal_slot": "drink",
		"heal_minutes": 720,
		"bonuses": {},
		"blurb": "Restores 15 magic over 12 hours.",
	},
	"cider": {
		"name": "Cider",
		"slot": "",
		"hands": 0,
		"price": 12,
		"magic": 30,
		"heal_slot": "drink",
		"heal_minutes": 720,
		"bonuses": {},
		"blurb": "Restores 30 magic over 12 hours.",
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


static func get_item(item_id: String) -> Dictionary:
	if not CATALOG.has(item_id):
		return {}
	var item: Dictionary = CATALOG[item_id].duplicate()
	item["id"] = item_id
	return item


static func display_name(item_id: String) -> String:
	var item := get_item(item_id)
	if item.is_empty():
		return "Unknown"
	return str(item.get("name", item_id))


static func sell_price(item_id: String) -> int:
	return maxi(1, int(get_item(item_id).get("price", 2)) / 2)


static func random_drop() -> String:
	return DROP_IDS[randi() % DROP_IDS.size()]


static func stack_bag(bag: Array) -> Array:
	var counts := {}
	var order: Array[String] = []
	for raw_id in bag:
		var item_id := str(raw_id)
		if not counts.has(item_id):
			order.append(item_id)
		counts[item_id] = int(counts.get(item_id, 0)) + 1
	var rows: Array = []
	for item_id in order:
		rows.append({"id": item_id, "count": int(counts[item_id])})
	return rows
