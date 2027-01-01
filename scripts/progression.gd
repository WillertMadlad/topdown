extends RefCounted
## Character progression: five levelling tracks and what a level-up does.
##
##   level_track       character level (raises strength/speed/vitality, +luck
##                     every 5th level, refills health and magic)
##   mastery_track     sword mastery
##   armor_track       armor skill
##   mining_track      mining skill
##   blacksmith_track  blacksmithing skill
##
## Each track is a small SkillTrack holding its own level and experience with
## the shared EXP curve. State lives in the tracks; owner handle `_p` is the
## Player node (base stats, health, magic, max_health(), max_magic()).

const LEVEL_STAT_GAIN := 2
const LUCK_EVERY := 5


class SkillTrack:
	extends RefCounted
	## One levelling track: level + experience with the shared EXP curve.

	const MAX_LEVEL := 100
	const BASE_EXP := 100
	const EXP_GROWTH := 1.5

	var level := 1
	var experience := 0

	func exp_for_level(current_level: int) -> int:
		if current_level >= MAX_LEVEL:
			return 0
		return int(round(float(BASE_EXP) * pow(EXP_GROWTH, current_level - 1)))

	func text() -> String:
		if level >= MAX_LEVEL:
			return "Max level"
		return "%d / %d" % [experience, exp_for_level(level)]

	func gain(amount: int) -> int:
		## Adds experience and levels up as far as it can; returns levels gained.
		if amount <= 0 or level >= MAX_LEVEL:
			return 0
		experience += amount
		var gained := 0
		while level < MAX_LEVEL:
			var need := exp_for_level(level)
			if experience < need:
				break
			experience -= need
			level += 1
			gained += 1
		if level >= MAX_LEVEL:
			experience = 0
		return gained


var _p
var level_track := SkillTrack.new()
var mastery_track := SkillTrack.new()
var armor_track := SkillTrack.new()
var mining_track := SkillTrack.new()
var blacksmith_track := SkillTrack.new()


func _init(player) -> void:
	_p = player


func exp_for_level(current_level: int) -> int:
	return level_track.exp_for_level(current_level)


func monster_experience(monster_level: int) -> int:
	var fight_level := maxi(monster_level, 1)
	var base := 40 + fight_level * 10
	var gap := level_track.level - fight_level
	var gained := base
	if gap > 0:
		gained = int(round(float(base) * (1.0 - 0.02 * float(gap))))
	return maxi(1, gained)


func gain_experience(amount: int) -> int:
	var before := level_track.level
	var gained := level_track.gain(amount)
	for reached in range(before + 1, level_track.level + 1):
		_p.strength += LEVEL_STAT_GAIN
		_p.speed += LEVEL_STAT_GAIN
		_p.vitality += LEVEL_STAT_GAIN
		if reached % LUCK_EVERY == 0:
			_p.luck += 1
	if gained > 0:
		_p.magic = _p.max_magic()
		_p.health = _p.max_health()
	return gained


func gain_mastery_experience(amount: int) -> int:
	return mastery_track.gain(amount)


func gain_armor_experience(amount: int) -> int:
	return armor_track.gain(amount)


func gain_mining_experience(amount: int) -> int:
	return mining_track.gain(amount)


func gain_blacksmith_experience(amount: int) -> int:
	return blacksmith_track.gain(amount)


func level_up_text(levels_gained: int) -> String:
	var luck_gain := 0
	var first_new_level := level_track.level - levels_gained + 1
	for reached in range(first_new_level, level_track.level + 1):
		if reached % LUCK_EVERY == 0:
			luck_gain += 1
	var text := "Level %d. Strength, Speed, and Vitality +%d. Magic is now %d." % [level_track.level, levels_gained * LEVEL_STAT_GAIN, _p.max_magic()]
	if luck_gain > 0:
		text += " Luck +%d." % luck_gain
	return text
