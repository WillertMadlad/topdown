extends CharacterBody2D
## The player node. Keeps movement, camera, appearance and the combined combat
## stats. Everything else lives in small system objects owned by this node:
##
##   clock        scripts/world_clock.gd   day, time of day, sky tint, travel time
##   needs        scripts/needs.gd         hunger, energy, exhaustion, sleep, timed heals
##   progression  scripts/progression.gd   level, mastery, armor, mining, blacksmithing
##   inventory    scripts/inventory.gd     bag, equipment, buying, selling, using items
##   finances     scripts/finances.gd      coins, guild debt, inn and house rent
##   quest_log    scripts/quests.gd        relic quest, hunt turn-ins, guild rank
##
## The systems do not reach into each other's state: they call back through this
## node (`_p.coins`, `_p.max_health()`, `_p.needs.start_heal(...)`, ...). The
## Facade section at the bottom keeps the old player.* API working, so the rest
## of the game keeps talking to the player as `player.coins`,
## `player.advance_minutes(30)`, `player.try_buy(...)` and so on. Add new
## player-facing API there, next to the system it belongs to.

const MAP_SIZE := Vector2(2816, 5600)
const HEAVY_STRIKE_COST := 10

const Needs = preload("res://scripts/needs.gd")
const Progression = preload("res://scripts/progression.gd")
const Inventory = preload("res://scripts/inventory.gd")
const Finances = preload("res://scripts/finances.gd")
const Quests = preload("res://scripts/quests.gd")
const WorldClock = preload("res://scripts/world_clock.gd")
const Items = preload("res://scripts/items.gd")

# Constants owned by a system, re-exported for callers that read player.X.
const HUNGER_MAX := Needs.HUNGER_MAX
const ENERGY_MAX := Needs.ENERGY_MAX
const HOUSE_RENT_PRICE := Finances.HOUSE_RENT_PRICE
const HOUSE_RENT_DAYS := Finances.HOUSE_RENT_DAYS

@export var strength := 8
@export var speed := 10
@export var vitality := 12
@export var luck := 6

# Core player state: identity, vitals, combat flags.
var player_name := ""
var health := 0
var magic := 0
var defending := false
var in_combat := false
var two_handed := false
var rescuer := ""

# System objects, each owning its slice of state.
var clock: WorldClock
var needs: Needs
var progression: Progression
var inventory: Inventory
var finances: Finances
var quest_log: Quests

@onready var camera: Camera2D = $Camera2D


func _init() -> void:
	clock = WorldClock.new(self)
	needs = Needs.new(self)
	progression = Progression.new(self)
	inventory = Inventory.new(self)
	finances = Finances.new(self)
	quest_log = Quests.new(self)


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	health = max_health()
	magic = max_magic()
	camera.limit_left = -1216
	camera.limit_top = -256
	camera.limit_right = int(MAP_SIZE.x)
	_update_camera_floor()


# --- Appearance and combat flags ---

func set_two_handed(enabled: bool) -> void:
	two_handed = enabled


func shield_allowed() -> bool:
	return not two_handed


func hero_name() -> String:
	return player_name if player_name != "" else "Player"


func refresh_look() -> void:
	var look := get_node_or_null("Look")
	if look != null and look.has_method("refresh"):
		look.refresh()


# --- Combined combat stats (base stats + gear + skill + exhaustion) ---

func combat_strength() -> int:
	var total := strength + gear_bonus("strength")
	if is_exhausted():
		total -= Needs.EXHAUSTED_STRENGTH_PENALTY
	return total


func combat_speed() -> int:
	var total := speed + gear_bonus("speed")
	if is_exhausted():
		total -= Needs.EXHAUSTED_SPEED_PENALTY
	return total


func combat_luck() -> int:
	return luck + gear_bonus("luck")


func defence_value() -> int:
	return gear_bonus("defence") + progression.armor_track.level


func defence_reduction() -> int:
	return mitigation_for(defence_value())


func mitigation_for(defence: int) -> int:
	if defence <= 0:
		return 0
	var past := maxi(defence - 10, 0)
	return defence - int(round(float(past * past) / 100.0))


func gear_bonus(stat_name: String) -> int:
	var total := 0
	for slot in inventory.equipped.keys():
		var item_str := str(inventory.equipped[slot])
		if item_str == "":
			continue
		var item := Items.get_item(Items.base_id(item_str))
		if item.is_empty():
			continue
		var bonuses := Items.item_bonuses(item_str)
		total += int(bonuses.get(stat_name, 0))
	return total


func max_health() -> int:
	return (vitality + gear_bonus("vitality")) * 10


func max_magic() -> int:
	return 25 + progression.level_track.level * 5


func move_speed() -> float:
	var value := 100.0 + float(combat_speed()) * 14.0
	if is_exhausted():
		value *= Needs.EXHAUSTED_MOVE_MULTIPLIER
	return value


# --- Movement and camera ---

func in_dungeon() -> bool:
	var at := global_position
	if at.x > -960.0 and at.x < -390.0 and at.y > 0.0 and at.y < 540.0:
		return true
	return at.x > -1000.0 and at.x < 200.0 and at.y > 3000.0 and at.y < 5100.0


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
	clock.note_travel(before.distance_to(global_position), screen_width)


# --- Facade: state owned by the system objects, still reachable as player.X ---
# External scripts read and write these directly (save_game.gd, player_menu.gd,
# combat.gd, shop.gd, ...), and they mutate bags/dicts in place, so every
# getter returns the system's own container.

var day: int:
	get:
		return clock.day
	set(value):
		clock.day = value

var minute_of_day: int:
	get:
		return clock.minute_of_day
	set(value):
		clock.minute_of_day = value

var hunger: float:
	get:
		return needs.hunger
	set(value):
		needs.hunger = value

var energy: float:
	get:
		return needs.energy
	set(value):
		needs.energy = value

var heal_effects: Dictionary:
	get:
		return needs.heal_effects
	set(value):
		needs.heal_effects = value

var level: int:
	get:
		return progression.level_track.level
	set(value):
		progression.level_track.level = value

var experience: int:
	get:
		return progression.level_track.experience
	set(value):
		progression.level_track.experience = value

var mastery_level: int:
	get:
		return progression.mastery_track.level
	set(value):
		progression.mastery_track.level = value

var mastery_experience: int:
	get:
		return progression.mastery_track.experience
	set(value):
		progression.mastery_track.experience = value

var armor_level: int:
	get:
		return progression.armor_track.level
	set(value):
		progression.armor_track.level = value

var armor_experience: int:
	get:
		return progression.armor_track.experience
	set(value):
		progression.armor_track.experience = value

var mining_level: int:
	get:
		return progression.mining_track.level
	set(value):
		progression.mining_track.level = value

var mining_experience: int:
	get:
		return progression.mining_track.experience
	set(value):
		progression.mining_track.experience = value

var blacksmith_level: int:
	get:
		return progression.blacksmith_track.level
	set(value):
		progression.blacksmith_track.level = value

var blacksmith_experience: int:
	get:
		return progression.blacksmith_track.experience
	set(value):
		progression.blacksmith_track.experience = value

var bag: Array:
	get:
		return inventory.bag
	set(value):
		inventory.bag = value

var equipped: Dictionary:
	get:
		return inventory.equipped
	set(value):
		inventory.equipped = value

var coins: int:
	get:
		return finances.coins
	set(value):
		finances.coins = value

var debt: int:
	get:
		return finances.debt
	set(value):
		finances.debt = value

var inn_room_until: Array:
	get:
		return finances.inn_room_until
	set(value):
		finances.inn_room_until = value

var house_until: int:
	get:
		return finances.house_until
	set(value):
		finances.house_until = value

var quests: Dictionary:
	get:
		return quest_log.quests
	set(value):
		quest_log.quests = value

var chest_opened: bool:
	get:
		return quest_log.chest_opened
	set(value):
		quest_log.chest_opened = value

var hunt_turnins: int:
	get:
		return quest_log.hunt_turnins
	set(value):
		quest_log.hunt_turnins = value

var relic_turnins: int:
	get:
		return quest_log.relic_turnins
	set(value):
		quest_log.relic_turnins = value

var guild_rank: int:
	get:
		return quest_log.guild_rank
	set(value):
		quest_log.guild_rank = value

var rank_quests: int:
	get:
		return quest_log.rank_quests
	set(value):
		quest_log.rank_quests = value


# --- Facade: methods forwarding to the system objects ---

# clock
func world_minutes() -> int:
	return clock.world_minutes()

func clock_text() -> String:
	return clock.clock_text()

func sky_tint() -> Color:
	return clock.sky_tint()

func advance_minutes(amount: int) -> void:
	clock.advance_minutes(amount)

# needs
func is_exhausted() -> bool:
	return needs.is_exhausted()

func tick_heals() -> void:
	needs.tick_heals()

func meal_minutes_left() -> int:
	return needs.meal_minutes_left()

func heal_status_text() -> String:
	return needs.heal_status_text()

func drain_from_combat() -> void:
	needs.drain_from_combat()

func sleep_hours(hours: int) -> void:
	needs.sleep_hours(hours)

func sleep_until_morning() -> void:
	needs.sleep_until_morning()

# progression
func exp_for_level(current_level: int) -> int:
	return progression.exp_for_level(current_level)

func experience_text() -> String:
	return progression.level_track.text()

func mastery_text() -> String:
	return progression.mastery_track.text()

func armor_text() -> String:
	return progression.armor_track.text()

func mining_text() -> String:
	return progression.mining_track.text()

func blacksmith_text() -> String:
	return progression.blacksmith_track.text()

func monster_experience(monster_level: int) -> int:
	return progression.monster_experience(monster_level)

func gain_experience(amount: int) -> int:
	return progression.gain_experience(amount)

func gain_mastery_experience(amount: int) -> int:
	return progression.gain_mastery_experience(amount)

func gain_armor_experience(amount: int) -> int:
	return progression.gain_armor_experience(amount)

func gain_mining_experience(amount: int) -> int:
	return progression.gain_mining_experience(amount)

func gain_blacksmith_experience(amount: int) -> int:
	return progression.gain_blacksmith_experience(amount)

func level_up_text(levels_gained: int) -> String:
	return progression.level_up_text(levels_gained)

# inventory
func try_buy(item_id: String) -> String:
	return inventory.try_buy(item_id)

func try_sell(item_id: String) -> String:
	return inventory.try_sell(item_id)

func try_buy_inn_meal() -> String:
	return inventory.try_buy_inn_meal()

func use_from_bag(item_id: String) -> String:
	return inventory.use_from_bag(item_id)

func equip_from_bag(item_id: String) -> String:
	return inventory.equip_from_bag(item_id)

func unequip_slot(slot: String) -> String:
	return inventory.unequip_slot(slot)

func item_count(wanted: String) -> int:
	return inventory.item_count(wanted)

func bandage_count() -> int:
	return inventory.bandage_count()

func collect_spoils() -> Dictionary:
	return inventory.collect_spoils()

func sync_weapon_grip() -> void:
	inventory.sync_weapon_grip()

# finances
func pay_debt() -> String:
	return finances.pay_debt()

func room_is_rented(room_index: int) -> bool:
	return finances.room_is_rented(room_index)

func room_hours_left(room_index: int) -> int:
	return finances.room_hours_left(room_index)

func rent_inn_room(room_index: int) -> String:
	return finances.rent_inn_room(room_index)

func house_is_rented() -> bool:
	return finances.house_is_rented()

func house_minutes_left() -> int:
	return finances.house_minutes_left()

func house_days_left() -> int:
	return finances.house_days_left()

func rent_house() -> String:
	return finances.rent_house()

# quests and guild rank
func quest_state(quest_name: String) -> String:
	return quest_log.quest_state(quest_name)

func accept_relic_quest() -> String:
	return quest_log.accept_relic_quest()

func claim_relic() -> String:
	return quest_log.claim_relic()

func claim_hunt() -> String:
	return quest_log.claim_hunt()

func complete_rank_quest() -> String:
	return quest_log.complete_rank_quest()

func guild_rank_name() -> String:
	return quest_log.guild_rank_name()
