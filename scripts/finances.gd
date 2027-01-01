extends RefCounted
## Player money: coins, guild debt, and rent (inn rooms and the house).
##
## State: coins, debt, inn_room_until, house_until. Owner handle `_p` is the
## Player node. Part of every coin reward goes to the guild debt
## (`debt_share_from`), and clearing the debt lets quests promote the rank
## (`_p.quest_log.promote_if_ready()`). Time checks use `_p.clock`.

const DeathRules = preload("res://scripts/death_rules.gd")

const HOUSE_RENT_PRICE := 1000
const HOUSE_RENT_DAYS := 7
const INN_ROOM_PRICE := 20
const INN_ROOM_HOURS := 24

var _p
var coins := 0
var debt := 0
var inn_room_until: Array = [0, 0, 0]
var house_until := 0


func _init(player) -> void:
	_p = player


func debt_share_from(amount: int) -> int:
	if debt <= 0 or amount <= 0:
		return 0
	var share := int(floor(float(amount) * float(DeathRules.REWARD_DEBT_SHARE)))
	var paid := mini(debt, share)
	debt -= paid
	return paid


func debt_share_text(debt_paid: int) -> String:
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
		text += _p.quest_log.promote_if_ready()
	return text


func room_is_rented(room_index: int) -> bool:
	if room_index < 0 or room_index >= inn_room_until.size():
		return false
	return int(inn_room_until[room_index]) > _p.clock.world_minutes()


func room_hours_left(room_index: int) -> int:
	if not room_is_rented(room_index):
		return 0
	var left: int = int(inn_room_until[room_index]) - _p.clock.world_minutes()
	return int(ceil(float(left) / 60.0))


func rent_inn_room(room_index: int) -> String:
	if room_index < 0 or room_index >= inn_room_until.size():
		return "That room is not here."
	if room_is_rented(room_index):
		return "Room %d is already yours for %d more hours." % [room_index + 1, room_hours_left(room_index)]
	if coins < INN_ROOM_PRICE:
		return "A room costs %d coins." % INN_ROOM_PRICE
	coins -= INN_ROOM_PRICE
	inn_room_until[room_index] = _p.clock.world_minutes() + INN_ROOM_HOURS * 60
	return "You rented room %d for 24 hours." % (room_index + 1)


func house_is_rented() -> bool:
	return int(house_until) > _p.clock.world_minutes()


func house_minutes_left() -> int:
	if not house_is_rented():
		return 0
	return int(house_until) - _p.clock.world_minutes()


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
	house_until = _p.clock.world_minutes() + HOUSE_RENT_DAYS * 24 * 60
	return "You rented the house for %d days." % HOUSE_RENT_DAYS
