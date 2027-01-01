extends RefCounted
## Quests and guild standing: the relic quest, the goblin hunt and the guild
## rank ladder.
##
## State: quests (relic quest state), chest_opened (the relic chest),
## hunt_turnins, relic_turnins, guild_rank, rank_quests. Owner handle `_p` is
## the Player node. Rewards pay out through `_p.coins` and shave the guild debt
## through `_p.finances`; items come from `_p.bag` / `_p.item_count()`.

const Items = preload("res://scripts/items.gd")

const RANK_QUESTS_FOR_PROMOTION := 5
const MAX_RANK := 7
const RANK_NAMES := ["F", "E", "D", "C", "B", "A", "S", "SS"]
const HUNT_EARS_NEEDED := 3
const HUNT_REWARD := 80
const RELIC_REWARD := 120

var _p
var quests := {"relic": "none"}
var chest_opened := false
var hunt_turnins := 0
var relic_turnins := 0
var guild_rank := 0
var rank_quests := 0


func _init(player) -> void:
	_p = player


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
	if _p.item_count("relic") < 1:
		return "You need the Sealed Relic. You have none."
	Items.take_from_bag(_p.bag, "relic")
	var debt_paid: int = _p.finances.debt_share_from(RELIC_REWARD)
	_p.coins += RELIC_REWARD - debt_paid
	relic_turnins += 1
	quests["relic"] = "turned_in"
	var text := "Returned the Sealed Relic for 120 coins.%s" % _p.finances.debt_share_text(debt_paid)
	if guild_rank == 0:
		text += complete_rank_quest()
	return text


func claim_hunt() -> String:
	if _p.item_count("goblin_ear") < HUNT_EARS_NEEDED:
		return "You need 3 goblin ears. You have %d." % _p.item_count("goblin_ear")
	for _ear in range(HUNT_EARS_NEEDED):
		Items.take_from_bag(_p.bag, "goblin_ear")
	var debt_paid: int = _p.finances.debt_share_from(HUNT_REWARD)
	_p.coins += HUNT_REWARD - debt_paid
	hunt_turnins += 1
	var text := "Turned in 3 goblin ears for 80 coins.%s" % _p.finances.debt_share_text(debt_paid)
	if guild_rank == 0:
		text += complete_rank_quest()
	return text


func complete_rank_quest() -> String:
	if guild_rank >= MAX_RANK:
		return ""
	if rank_quests < RANK_QUESTS_FOR_PROMOTION:
		rank_quests += 1
	if rank_quests >= RANK_QUESTS_FOR_PROMOTION and _p.debt > 0:
		return " Rank %s quests: %d / %d. Your guild debt blocks promotion." % [guild_rank_name(), rank_quests, RANK_QUESTS_FOR_PROMOTION]
	var promoted := promote_if_ready()
	if promoted != "":
		return promoted
	return " Rank %s quests: %d / %d." % [guild_rank_name(), rank_quests, RANK_QUESTS_FOR_PROMOTION]


func promote_if_ready() -> String:
	if guild_rank >= MAX_RANK:
		return ""
	if rank_quests >= RANK_QUESTS_FOR_PROMOTION:
		guild_rank += 1
		rank_quests = 0
		return " Guild rank is now %s." % guild_rank_name()
	return ""


func guild_rank_name() -> String:
	return RANK_NAMES[clampi(guild_rank, 0, RANK_NAMES.size() - 1)]
