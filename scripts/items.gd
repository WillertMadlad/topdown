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
		"bonuses": {"vitality": 1},
		"blurb": "+1 Vitality",
	},
	"iron_shield": {
		"name": "Iron Shield",
		"slot": "shield",
		"hands": 0,
		"price": 55,
		"bonuses": {"vitality": 2},
		"blurb": "+2 Vitality",
	},
	"leather_helm": {
		"name": "Leather Helm",
		"slot": "helm",
		"hands": 0,
		"price": 20,
		"bonuses": {"vitality": 1},
		"blurb": "+1 Vitality",
	},
	"leather_body": {
		"name": "Leather Vest",
		"slot": "body",
		"hands": 0,
		"price": 35,
		"bonuses": {"vitality": 2},
		"blurb": "+2 Vitality",
	},
	"leather_legs": {
		"name": "Leather Legs",
		"slot": "legs",
		"hands": 0,
		"price": 20,
		"bonuses": {"vitality": 1},
		"blurb": "+1 Vitality",
	},
	"leather_gloves": {
		"name": "Leather Gloves",
		"slot": "gloves",
		"hands": 0,
		"price": 18,
		"bonuses": {"strength": 1},
		"blurb": "+1 Strength",
	},
	"leather_boots": {
		"name": "Leather Boots",
		"slot": "boots",
		"hands": 0,
		"price": 18,
		"bonuses": {"speed": 1},
		"blurb": "+1 Speed",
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
		"bonuses": {"vitality": 1},
		"blurb": "+1 Vitality",
	},
	"bandage": {
		"name": "Bandage",
		"slot": "",
		"hands": 0,
		"price": 10,
		"heal": 25,
		"bonuses": {},
		"blurb": "Restores 25 health",
	},
}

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
