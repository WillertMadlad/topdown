extends RefCounted
## World time: day, time of day, sky tint and travel time. Moved out of
## player.gd because the clock belongs to the world, not to the player.
##
## State: day, minute_of_day, walk_minutes. Owner handle `_p` is the Player node.
## Passing time calls back into the player's needs:
##   _p.needs.on_minutes_passed(amount)   drain hunger/energy and tick heals

const WALK_SCREEN_MINUTES := 10.0
const DAY_MINUTES := 24 * 60
const MORNING_MINUTES := 6 * 60

var _p
var day := 1
var minute_of_day := 8 * 60
var walk_minutes := 0.0


func _init(player) -> void:
	_p = player


func world_minutes() -> int:
	return (day - 1) * 24 * 60 + minute_of_day


func clock_text() -> String:
	var hour := int(minute_of_day / 60)
	var mins := minute_of_day % 60
	return "Day %d   %02d:%02d" % [day, hour, mins]


func sky_tint() -> Color:
	var hour := float(minute_of_day) / 60.0
	var dark := 0.0
	if hour >= 7.0 and hour < 17.0:
		dark = 0.0
	elif hour >= 17.0 and hour < 20.0:
		dark = (hour - 17.0) / 3.0 * 0.62
	elif hour >= 5.0 and hour < 7.0:
		dark = (7.0 - hour) / 2.0 * 0.62
	else:
		dark = 0.62
	return Color(0.04, 0.06, 0.14, dark)


func advance_minutes(amount: int) -> void:
	minute_of_day += amount
	while minute_of_day >= DAY_MINUTES:
		minute_of_day -= DAY_MINUTES
		day += 1
	_p.needs.on_minutes_passed(amount)


func minutes_to_morning() -> int:
	if minute_of_day <= MORNING_MINUTES:
		return MORNING_MINUTES - minute_of_day
	return (DAY_MINUTES - minute_of_day) + MORNING_MINUTES


func note_travel(distance: float, screen_width: float) -> void:
	if distance <= 0.0 or screen_width <= 0.0:
		return
	walk_minutes += distance / screen_width * WALK_SCREEN_MINUTES
	var whole := int(walk_minutes)
	if whole <= 0:
		return
	advance_minutes(whole)
	walk_minutes -= float(whole)
