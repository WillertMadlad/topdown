extends SceneTree
## Regression harness for the player: drives the Player node through a long
## scripted session using only the public player.* API (the same calls the rest
## of the game makes) and dumps the resulting state, messages, save JSON and a
## load round-trip. Used to prove a refactor of player.gd / needs.gd /
## progression.gd / inventory.gd / finances.gd / quests.gd / world_clock.gd did
## not change behaviour:
##
##   GODOT="C:/Users/Erik/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe"
##   HARNESS_OUT=before.txt "$GODOT" --headless --path . --script res://tools/player_harness.gd
##   ...make your change...
##   HARNESS_OUT=after.txt  "$GODOT" --headless --path . --script res://tools/player_harness.gd
##   diff before.txt after.txt      # must be empty
##
## Deterministic (fixed RNG seeds). Writes and then deletes save slot 97, which
## is outside the normal 1..5 slots. Write the dumps outside the repo.

const Items = preload("res://scripts/items.gd")
const SAVE = preload("res://scripts/save_game.gd")
const SAVE_SLOT := 97

var _frames := 0
var _inst: Node
var _out := PackedStringArray()

func _initialize() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	_inst = scene.instantiate()
	root.add_child(_inst)

func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 4:
		return false
	var player := _inst.get_node("Player")
	_run(player)
	var f := FileAccess.open(OS.get_environment("HARNESS_OUT"), FileAccess.WRITE)
	f.store_string("\n".join(_out) + "\n")
	f.close()
	print("harness lines: ", _out.size())
	return true

func say(s: String) -> void:
	_out.append(s)

func first_item(player: Node, base: String) -> String:
	for raw in player.bag:
		if Items.base_id(str(raw)) == base:
			return str(raw)
	return ""

func dump(player: Node, label: String) -> void:
	say("== " + label)
	say("time day=%d minute=%d world_minutes=%d clock='%s' sky=%s" % [player.day, player.minute_of_day, player.world_minutes(), player.clock_text(), str(player.sky_tint())])
	say("pos=(%.3f,%.3f) in_dungeon=%s hero='%s'" % [player.global_position.x, player.global_position.y, str(player.in_dungeon()), player.hero_name()])
	say("base str=%d spd=%d vit=%d luck=%d | combat str=%d spd=%d luck=%d | def=%d red=%d | gear str=%d def=%d vit=%d luck=%d | move=%.4f" % [
		player.strength, player.speed, player.vitality, player.luck,
		player.combat_strength(), player.combat_speed(), player.combat_luck(),
		player.defence_value(), player.defence_reduction(),
		player.gear_bonus("strength"), player.gear_bonus("defence"), player.gear_bonus("vitality"), player.gear_bonus("luck"),
		player.move_speed()])
	say("vitals hp=%d/%d mp=%d/%d hunger=%.4f energy=%.4f exhausted=%s in_combat=%s defending=%s two_handed=%s shield_ok=%s" % [
		player.health, player.max_health(), player.magic, player.max_magic(), player.hunger, player.energy,
		str(player.is_exhausted()), str(player.in_combat), str(player.defending), str(player.two_handed), str(player.shield_allowed())])
	say("xp lvl=%d exp=%d text='%s' | mastery %d/%d '%s' | armor %d/%d '%s' | mining %d/%d '%s' | smith %d/%d '%s'" % [
		player.level, player.experience, player.experience_text(),
		player.mastery_level, player.mastery_experience, player.mastery_text(),
		player.armor_level, player.armor_experience, player.armor_text(),
		player.mining_level, player.mining_experience, player.mining_text(),
		player.blacksmith_level, player.blacksmith_experience, player.blacksmith_text()])
	say("money coins=%d debt=%d rescuer='%s'" % [player.coins, player.debt, player.rescuer])
	say("rent inn=%s house_until=%d house_rented=%s house_days=%d house_mins=%d room0=%s room0_h=%d" % [
		str(player.inn_room_until), player.house_until, str(player.house_is_rented()), player.house_days_left(), player.house_minutes_left(),
		str(player.room_is_rented(0)), player.room_hours_left(0)])
	say("quests=%s relic_state='%s' guild_rank=%d (%s) rank_quests=%d hunt=%d relic_turnins=%d chest=%s" % [
		str(player.quests), player.quest_state("relic"), player.guild_rank, player.guild_rank_name(), player.rank_quests, player.hunt_turnins, player.relic_turnins, str(player.chest_opened)])
	say("bag=%s" % str(player.bag))
	say("equipped=%s" % str(player.equipped))
	say("heals=%s meal_left=%d status='%s' bandages=%d ears=%d" % [str(player.heal_effects), player.meal_minutes_left(), player.heal_status_text(), player.bandage_count(), player.item_count("goblin_ear")])

func _run(player: Node) -> void:
	seed(1001)
	dump(player, "initial")
	say("consts HUNGER_MAX=%s ENERGY_MAX=%s HOUSE_RENT_PRICE=%s HOUSE_RENT_DAYS=%s HEAVY_STRIKE_COST=%s" % [str(player.HUNGER_MAX), str(player.ENERGY_MAX), str(player.HOUSE_RENT_PRICE), str(player.HOUSE_RENT_DAYS), str(player.HEAVY_STRIKE_COST)])
	player.advance_minutes(90)
	player.advance_minutes(11 * 60)
	dump(player, "advanced 750 min")
	player.drain_from_combat()
	dump(player, "after combat drain")
	player.advance_minutes(300)
	dump(player, "advanced 300 more")
	player.sleep_hours(6)
	dump(player, "sleep_hours(6)")
	player.sleep_until_morning()
	dump(player, "sleep_until_morning")
	player.advance_minutes(1500)
	player.drain_from_combat()
	player.drain_from_combat()
	dump(player, "long advance + combat drains (exhaustion)")

	say("buy with no coins: " + player.try_buy("bread"))
	player.coins = 500
	for id in ["bread", "bandage", "ale", "wooden_sword", "round_shield", "greatsword", "leather_helm", "leather_body", "bread"]:
		say("buy %s: %s" % [id, player.try_buy(id)])
	say("buy unknown: " + player.try_buy("no_such_item"))
	dump(player, "after buying")
	say("use bread: " + player.use_from_bag(first_item(player, "bread")))
	say("use bread again: " + player.use_from_bag(first_item(player, "bread")))
	say("use ale: " + player.use_from_bag(first_item(player, "ale")))
	say("meal: " + player.try_buy_inn_meal())
	say("meal again: " + player.try_buy_inn_meal())
	player.advance_minutes(120)
	dump(player, "120 min into heals")
	say("use bandage: " + player.use_from_bag(first_item(player, "bandage")))
	say("use bandage again: " + player.use_from_bag(first_item(player, "bandage")))
	player.advance_minutes(60)
	dump(player, "60 min later, bandage done")
	player.health = player.max_health()
	say("use bread at full hp/hunger: " + player.use_from_bag(first_item(player, "bread")))
	player.magic = player.max_magic()
	say("use ale at full: " + player.use_from_bag(first_item(player, "ale")))
	say("use unknown: " + player.use_from_bag("nope#50"))
	say("sell bread: " + player.try_sell("bread"))
	say("sell missing: " + player.try_sell("bread"))
	dump(player, "after consumables")

	say("equip sword: " + player.equip_from_bag(first_item(player, "wooden_sword")))
	dump(player, "equipped sword")
	say("equip shield: " + player.equip_from_bag(first_item(player, "round_shield")))
	dump(player, "equipped shield")
	say("equip greatsword: " + player.equip_from_bag(first_item(player, "greatsword")))
	dump(player, "equipped 2h greatsword (shield popped)")
	say("equip shield while 2h: " + player.equip_from_bag(first_item(player, "round_shield")))
	say("equip non-equippable: " + player.equip_from_bag(first_item(player, "bandage")))
	say("equip missing: " + player.equip_from_bag("nope#50"))
	say("unequip weapon: " + player.unequip_slot("weapon"))
	dump(player, "unequipped weapon")
	say("unequip empty slot: '" + player.unequip_slot("weapon") + "'")
	say("equip helm: " + player.equip_from_bag(first_item(player, "leather_helm")))
	say("equip body: " + player.equip_from_bag(first_item(player, "leather_body")))
	player.set_two_handed(true)
	say("set_two_handed(true) shield_allowed=%s" % str(player.shield_allowed()))
	dump(player, "after 2h flag")
	player.sync_weapon_grip()
	dump(player, "after sync_weapon_grip")
	player.health = player.max_health()
	say("unequip helm: " + player.unequip_slot("helm"))
	dump(player, "after unequip helm (health clamped)")

	say("monster_exp 1/5/30: %d %d %d" % [player.monster_experience(1), player.monster_experience(5), player.monster_experience(30)])
	say("gain_experience(150): %d" % player.gain_experience(150))
	dump(player, "after 150 xp")
	var g: int = player.gain_experience(40000)
	say("gain_experience(40000) -> %d levels; text: %s" % [g, player.level_up_text(g)])
	say("gain_mastery 500: %d, gain_armor 700: %d, gain_mining 900: %d, gain_blacksmith 1200: %d" % [player.gain_mastery_experience(500), player.gain_armor_experience(700), player.gain_mining_experience(900), player.gain_blacksmith_experience(1200)])
	say("gain_blacksmith huge: %d" % player.gain_blacksmith_experience(10000000))
	say("gain_experience huge: %d" % player.gain_experience(10000000))
	say("gain_experience more at max: %d" % player.gain_experience(100))
	say("exp_for_level 1,2,5,99,100: %d %d %d %d %d" % [player.exp_for_level(1), player.exp_for_level(2), player.exp_for_level(5), player.exp_for_level(99), player.exp_for_level(100)])
	say("neg gain: %d" % player.gain_experience(-50))
	player.gain_armor_experience(5)
	player.gain_mastery_experience(1)
	player.gain_mining_experience(1)
	player.gain_blacksmith_experience(1)
	dump(player, "after progression")

	say("claim_relic (none): " + player.claim_relic())
	say("accept relic: " + player.accept_relic_quest())
	say("accept relic again: " + player.accept_relic_quest())
	say("claim_relic (no item): " + player.claim_relic())
	player.bag.append("relic#50")
	say("claim_relic: " + player.claim_relic())
	say("claim_relic again: " + player.claim_relic())
	say("claim_hunt (no ears): " + player.claim_hunt())
	for i in 7:
		player.bag.append("goblin_ear#50")
	say("claim_hunt 1: " + player.claim_hunt())
	say("claim_hunt 2: " + player.claim_hunt())
	dump(player, "after hunt turn-ins")
	player.debt = 400
	player.rank_quests = 4
	player.guild_rank = 0
	say("complete_rank_quest (debt blocks): " + player.complete_rank_quest())
	say("pay_debt: " + player.pay_debt())
	player.rank_quests = 4
	say("complete_rank_quest (promotes): " + player.complete_rank_quest())
	for i in 6:
		say("complete_rank_quest loop: " + player.complete_rank_quest())
	dump(player, "after rank quests")

	player.coins = 0
	say("rent inn room no coins: " + player.rent_inn_room(0))
	player.coins = 1500
	say("rent inn room: " + player.rent_inn_room(0))
	say("rent inn room again: " + player.rent_inn_room(0))
	say("rent inn room out of range: " + player.rent_inn_room(7))
	say("rent house: " + player.rent_house())
	say("rent house again: " + player.rent_house())
	dump(player, "after rents")
	player.advance_minutes(60 * 25)
	dump(player, "25h later (inn room expired, house still)")
	player.advance_minutes(1440 * 7)
	dump(player, "8 days later (house expired)")
	player.debt = 0
	say("pay_debt none: " + player.pay_debt())
	player.coins = 0
	player.debt = 300
	say("pay_debt no coins: " + player.pay_debt())
	player.coins = 100
	say("pay_debt partial: " + player.pay_debt())
	player.coins = 500
	say("pay_debt rest: " + player.pay_debt())
	dump(player, "after debt")

	seed(4242)
	for i in 4:
		say("spoils: " + str(player.collect_spoils()))
	dump(player, "after spoils")

	player.bag.append("dungeon_exit#50")
	say("use exit outside: " + player.use_from_bag("dungeon_exit#50"))
	player.global_position = Vector2(-500, 100)
	say("in_dungeon=%s" % str(player.in_dungeon()))
	say("use exit inside: " + player.use_from_bag("dungeon_exit#50"))
	dump(player, "after dungeon exit")

	SAVE.delete_slot(SAVE_SLOT)
	say("save ok=%s" % str(SAVE.save_player(player, SAVE_SLOT)))
	var f := FileAccess.open(SAVE.slot_path(SAVE_SLOT), FileAccess.READ)
	say("save json: " + f.get_as_text())
	dump(player, "before load")
	player.coins = 1
	player.debt = 1
	player.level = 3
	player.hunger = 1.0
	player.energy = 1.0
	player.quests = {"relic": "none"}
	player.heal_effects = {}
	player.inn_room_until = [0, 0, 0]
	player.house_until = 0
	player.bag.clear()
	player.equipped["weapon"] = ""
	player.set_two_handed(false)
	player.player_name = "Other"
	say("apply ok=%s" % str(SAVE.apply_slot(player, SAVE_SLOT)))
	dump(player, "after load")
	SAVE.delete_slot(SAVE_SLOT)
