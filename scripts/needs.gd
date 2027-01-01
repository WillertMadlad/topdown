extends RefCounted
## Player needs: hunger, energy, exhaustion, sleep and timed healing effects.
##
## State: hunger, energy, heal_effects. Owner handle `_p` is the Player node
## (for health, magic, max_health(), max_magic() and the world clock).
## Timed heals restore health/magic gradually as world time passes; sleep
## advances the clock and restores both.

const Items = preload("res://scripts/items.gd")

const HUNGER_MAX := 100.0
const ENERGY_MAX := 100.0
const HUNGER_DRAIN_HOURS := 48.0
const ENERGY_DRAIN_HOURS := 24.0
const EXHAUSTED_STRENGTH_PENALTY := 4
const EXHAUSTED_SPEED_PENALTY := 8
const EXHAUSTED_MOVE_MULTIPLIER := 0.2
const COMBAT_ENERGY_DRAIN := 4.0
const COMBAT_HUNGER_DRAIN := 2.0
const SLEEP_RESTORE := 100

var _p
var hunger := 100.0
var energy := 100.0
var heal_effects := {}


func _init(player) -> void:
	_p = player


func is_exhausted() -> bool:
	return energy <= 0.0


func meal_minutes_left() -> int:
	tick_heals()
	if not heal_active("meal"):
		return 0
	return maxi(0, int(heal_effects["meal"].get("ends", 0)) - _p.clock.world_minutes())


func on_minutes_passed(minutes: int) -> void:
	drain(minutes)
	tick_heals()


func drain(minutes: int) -> void:
	if minutes <= 0:
		return
	energy = maxf(0.0, energy - float(minutes) * ENERGY_MAX / (ENERGY_DRAIN_HOURS * 60.0))
	hunger = maxf(0.0, hunger - float(minutes) * HUNGER_MAX / (HUNGER_DRAIN_HOURS * 60.0))


func drain_from_combat() -> void:
	energy = maxf(0.0, energy - COMBAT_ENERGY_DRAIN)
	hunger = maxf(0.0, hunger - COMBAT_HUNGER_DRAIN)


func sleep_hours(hours: int) -> void:
	_p.clock.advance_minutes(hours * 60)
	energy = ENERGY_MAX
	_restore_from_sleep()


func sleep_until_morning() -> void:
	_p.clock.advance_minutes(_p.clock.minutes_to_morning())
	energy = ENERGY_MAX
	_restore_from_sleep()


func _restore_from_sleep() -> void:
	_p.health = mini(_p.max_health(), _p.health + SLEEP_RESTORE)
	_p.magic = mini(_p.max_magic(), _p.magic + SLEEP_RESTORE)


func heal_active(slot: String) -> bool:
	if not heal_effects.has(slot):
		return false
	return _p.clock.world_minutes() < int(heal_effects[slot].get("ends", 0))


func start_heal(slot: String, item_string: String, health_amount: int, magic_amount: int, minutes: int) -> void:
	## Begins a timed heal in `slot` that restores over `minutes` of world time.
	heal_effects[slot] = {
		"item": item_string,
		"health": health_amount,
		"magic": magic_amount,
		"duration": minutes,
		"ends": _p.clock.world_minutes() + minutes,
		"restored_health": 0,
		"restored_magic": 0,
	}


func tick_heals() -> void:
	var now: int = _p.clock.world_minutes()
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
			_p.health = mini(_p.max_health(), _p.health + health_gain)
		if magic_gain > 0:
			_p.magic = mini(_p.max_magic(), _p.magic + magic_gain)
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
		var left: int = int(effect.get("ends", 0)) - _p.clock.world_minutes()
		var name := Items.display_name(str(effect.get("item", "")))
		parts.append("%s, %s left" % [name, duration_text(left)])
	if parts.is_empty():
		return ""
	return "Healing: " + ", ".join(parts)


func heal_busy_text(slot: String) -> String:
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


func duration_text(minutes: int) -> String:
	if minutes >= 60 and minutes % 60 == 0:
		var hours := int(minutes / 60)
		return "%d hour" % hours if hours == 1 else "%d hours" % hours
	if minutes >= 60:
		return "%d hours %d min" % [int(minutes / 60), minutes % 60]
	return "%d min" % minutes
