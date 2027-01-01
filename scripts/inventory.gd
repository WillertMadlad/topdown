extends RefCounted
## Player inventory: bag, equipment, buying, selling and using items.
##
## State: bag (item strings), equipped (slot -> item string).
## Owner handle `_p` is the Player node (coins, health, magic, hunger,
## in_dungeon(), refresh_look(), max_health(), max_magic(), HUNGER_MAX).

const Items = preload("res://scripts/items.gd")

var _p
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


func _init(player) -> void:
	_p = player


func try_buy(item_id: String) -> String:
	var item := Items.get_item(item_id)
	if item.is_empty():
		return "That item is not for sale."
	var price := int(item.get("price", 0))
	if _p.coins < price:
		return "You need %d coins." % price
	_p.coins -= price
	bag.append(Items.make_item_string(item_id, 50))
	return "Bought %s." % item.get("name", item_id)


func try_buy_inn_meal() -> String:
	var item := Items.get_item("stew")
	if item.is_empty():
		return "That meal is not for sale."
	var price := int(item.get("price", 0))
	var left: int = _p.meal_minutes_left()
	if left > 11 * 60:
		return "You can buy another meal when the timer is 11 hours or less."
	var hunger_gain := int(item.get("hunger", 0))
	if _p.health >= _p.max_health() and (hunger_gain <= 0 or _p.hunger >= _p.HUNGER_MAX):
		return "Your health is already full."
	if _p.coins < price:
		return "You need %d coins." % price
	_p.coins -= price
	if hunger_gain > 0:
		_p.hunger = minf(_p.HUNGER_MAX, _p.hunger + float(hunger_gain))
	var minutes := int(item.get("heal_minutes", 720))
	var heal_amount := int(item.get("heal", 0))
	var heal_percent := int(item.get("heal_percent", 0))
	if heal_percent > 0:
		heal_amount = int(round(float(_p.max_health()) * float(heal_percent) / 100.0))
	_p.needs.start_heal("meal", "stew", heal_amount, int(item.get("magic", 0)), minutes)
	return "You ate Stew. It will restore over %s." % _p.needs.duration_text(minutes)


func try_sell(item_id: String) -> String:
	if not Items.take_from_bag(bag, item_id):
		return "That is not in your bag."
	var price := Items.sell_price(item_id)
	var debt_paid: int = _p.finances.debt_share_from(price)
	_p.coins += price - debt_paid
	return "Sold %s for %d coins.%s" % [Items.display_name(item_id), price, _p.finances.debt_share_text(debt_paid)]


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
	_p.health = mini(_p.health, _p.max_health())
	_p.refresh_look()
	return "Equipped %s." % Items.display_name(item_id)


func unequip_slot(slot: String) -> String:
	var current := str(equipped.get(slot, ""))
	if current == "":
		return ""
	bag.append(current)
	equipped[slot] = ""
	sync_weapon_grip()
	_p.health = mini(_p.health, _p.max_health())
	_p.refresh_look()
	return "Put %s in your bag." % Items.display_name(current)


func item_count(wanted: String) -> int:
	return Items.item_count(bag, wanted)


func bandage_count() -> int:
	return item_count("bandage")


func use_from_bag(item_id: String) -> String:
	var parsed := Items.parse_item_string(item_id)
	var item := Items.get_item(parsed.id)
	if str(item.get("use", "")) == "dungeon_exit":
		if not _p.in_dungeon():
			return "The dungeon exit only works inside the dungeon."
		if not Items.take_from_bag(bag, item_id):
			return "That is not in your bag."
		_p.global_position = Vector2(-900, 560)
		return "The dungeon exit takes you outside."
	var heal := int(item.get("heal", 0))
	var heal_percent := int(item.get("heal_percent", 0))
	if heal_percent > 0:
		heal = int(round(float(_p.max_health()) * float(heal_percent) / 100.0))
	var magic_gain := int(item.get("magic", 0))
	var hunger_gain := int(item.get("hunger", 0))
	var slot := str(item.get("heal_slot", ""))
	if heal <= 0 and magic_gain <= 0 and hunger_gain <= 0:
		return "That cannot be used."
	var useful := false
	if heal > 0 and _p.health < _p.max_health():
		useful = true
	if magic_gain > 0 and _p.magic < _p.max_magic():
		useful = true
	if hunger_gain > 0 and _p.hunger < _p.HUNGER_MAX:
		useful = true
	if not useful:
		if heal > 0 and magic_gain <= 0 and hunger_gain <= 0:
			return "Your health is already full."
		if magic_gain > 0 and heal <= 0 and hunger_gain <= 0:
			return "Your magic is already full."
		if hunger_gain > 0 and heal <= 0 and magic_gain <= 0:
			return "You are not hungry."
		return "You don't need that right now."
	if slot != "" and _p.needs.heal_active(slot):
		return _p.needs.heal_busy_text(slot)
	if not Items.take_from_bag(bag, item_id):
		return "That is not in your bag."
	if hunger_gain > 0:
		_p.hunger = minf(_p.HUNGER_MAX, _p.hunger + float(hunger_gain))
	var minutes := int(item.get("heal_minutes", 0))
	if slot == "" or minutes <= 0:
		if heal > 0:
			_p.health = mini(_p.max_health(), _p.health + heal)
		if magic_gain > 0:
			_p.magic = mini(_p.max_magic(), _p.magic + magic_gain)
		return "Restored."
	_p.needs.start_heal(slot, item_id, heal, magic_gain, minutes)
	return "%s will restore over %s." % [item.get("name", parsed.id), _p.needs.duration_text(minutes)]


func weapon_hands() -> int:
	var item_str := str(equipped.get("weapon", ""))
	if item_str == "":
		return 1
	var item := Items.get_item(Items.base_id(item_str))
	if item.is_empty():
		return 1
	return int(item.get("hands", 1))


func sync_weapon_grip() -> void:
	var item_str := str(equipped.get("weapon", ""))
	if item_str == "":
		_p.two_handed = false
		return
	var item := Items.get_item(Items.base_id(item_str))
	_p.two_handed = not item.is_empty() and int(item.get("hands", 1)) == 2


func collect_spoils() -> Dictionary:
	var amount := 10 + randi() % 11
	_p.coins += amount
	var item_id := ""
	if randf() < 0.4:
		item_id = Items.random_drop()
		bag.append(item_id)
	return {"coins": amount, "item": item_id}
