extends CanvasLayer

const CRIT_PER_LUCK := 0.02
const DODGE_PER_LUCK := 0.015
const FLEE_BASE := 0.35
const FLEE_PER_SPEED := 0.05
const FLEE_PER_LUCK := 0.02
const DAMAGE_SPREAD := 3
const CRIT_MULTIPLIER := 1.5
const GUARD_MULTIPLIER := 0.5
const SPEED_FOLLOW_UP_MARGIN := 2.0
const SPEED_FOLLOW_UP_PER_POINT := 0.05
const SPEED_FOLLOW_UP_MAX_CHANCE := 0.95
const SPEED_FOLLOW_UP_POWER := 0.5
const Items = preload("res://scripts/items.gd")

signal action_chosen(action: String)

var player: CharacterBody2D
var enemy: Area2D
var fighting := false
var waiting_for_player := false
var outcome_ready := false
var lines: Array[String] = []
var return_position := Vector2.ZERO

var screen: ColorRect
var status_label: Label
var log_label: RichTextLabel
var command_row: HBoxContainer
var continue_button: Button
var player_hp_label: Label
var enemy_hp_label: Label
var player_bar: ProgressBar
var enemy_bar: ProgressBar
var player_stats_label: Label
var enemy_stats_label: Label
var enemy_name_label: Label
var player_guard_label: Label
var enemy_guard_label: Label
var player_magic_label: Label
var player_magic_bar: ProgressBar
var heavy_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	player = get_parent().get_node("Player")
	_build()
	screen.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not waiting_for_player or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return

	if outcome_ready:
		if key.keycode == KEY_ENTER or key.keycode == KEY_SPACE or key.keycode == KEY_ESCAPE:
			_on_action("continue")
			get_viewport().set_input_as_handled()
		return

	match key.keycode:
		KEY_1, KEY_ENTER, KEY_SPACE:
			_on_action("attack")
		KEY_2:
			_on_action("heavy")
		KEY_3:
			_on_action("defend")
		KEY_4:
			_on_action("flee")
		_:
			return
	get_viewport().set_input_as_handled()


func begin(bandit: Area2D) -> void:
	if fighting or bandit.defeated:
		return
	enemy = bandit
	return_position = player.global_position
	player.defending = false
	enemy.defending = false
	player.in_combat = true
	player.advance_minutes(10)
	player.drain_from_combat()
	fighting = true
	outcome_ready = false
	waiting_for_player = false
	lines.clear()
	if player.is_exhausted():
		_log("You are exhausted. Strength and Speed are lowered.")
	screen.visible = true
	_show_commands()
	_refresh()
	_run()


func roll_hit(attacker: Node, defender: Node, power: float = 1.0, bonus: int = 0) -> Dictionary:
	var dodge_chance := clampf(float(_power(defender, "luck")) * DODGE_PER_LUCK, 0.0, 0.35)
	if randf() < dodge_chance:
		return {"dodged": true, "crit": false, "blocked": false, "damage": 0}

	var damage := int(round(float(_power(attacker, "strength") + randi_range(0, DAMAGE_SPREAD) + bonus) * power))
	var crit := randf() < clampf(float(_power(attacker, "luck")) * CRIT_PER_LUCK, 0.0, 0.5)
	if crit:
		damage = int(round(float(damage) * CRIT_MULTIPLIER))
	damage = _apply_defence(defender, damage)

	var blocked := bool(defender.defending)
	if blocked:
		damage = maxi(1, int(round(float(damage) * GUARD_MULTIPLIER)))
	return {"dodged": false, "crit": crit, "blocked": blocked, "damage": damage}


func _apply_defence(defender: Node, damage: int) -> int:
	var defence := 0
	if defender.has_method("gear_bonus"):
		defence = int(defender.gear_bonus("defence"))
	else:
		defence = int(defender.get("defence"))
	var reduction := defence
	if defender.has_method("mitigation_for"):
		reduction = int(defender.mitigation_for(defence))
	elif defence > 10:
		var past := defence - 10
		reduction = defence - int(round(float(past * past) / 100.0))
	return maxi(1, damage - maxi(reduction, 0))


func _run() -> void:
	var players_turn := _player_goes_first()
	if players_turn:
		_log("Your Speed %d acts before %s's Speed %s." % [_power(player, "speed"), enemy.display_name, _speed_text(enemy.speed)])
	else:
		_log("%s's Speed %s acts before your Speed %d." % [enemy.display_name, _speed_text(enemy.speed), _power(player, "speed")])

	while fighting and player.health > 0 and enemy.health > 0:
		if players_turn:
			var action: String = await _choose_player_action()
			if action == "flee":
				if _try_flee():
					await _finish("flee")
					return
			elif action == "attack":
				_strike(player, enemy, true, false)
				_try_speed_follow_up()
				_add_mastery_exp()
			elif action == "heavy":
				player.magic -= player.HEAVY_STRIKE_COST
				_log("Heavy Sword Strike spends %d Magic." % player.HEAVY_STRIKE_COST)
				_strike(player, enemy, true, true)
			elif action == "defend":
				player.defending = true
				_log("You guard. The next hit is halved.")
				_refresh()
		else:
			_set_commands_enabled(false)
			status_label.text = "%s's turn" % enemy.display_name
			await _pause(0.45)
			if enemy.health > 0 and player.health > 0:
				_enemy_act()
			await _pause(0.55)
		players_turn = not players_turn

	if not fighting:
		return
	if player.health <= 0:
		await _finish("lose")
	elif enemy.health <= 0:
		await _finish("win")


func _player_goes_first() -> bool:
	if _power(player, "speed") != enemy.speed:
		return _power(player, "speed") > enemy.speed
	return _power(player, "luck") >= enemy.luck


func _power(fighter: Node, stat_name: String) -> int:
	var method := "combat_" + stat_name
	if fighter.has_method(method):
		return int(fighter.call(method))
	return int(fighter.get(stat_name))


func _speed_text(value: float) -> String:
	if is_equal_approx(value, round(value)):
		return str(int(round(value)))
	return "%.1f" % value


func _choose_player_action() -> String:
	_show_commands()
	_set_commands_enabled(true)
	status_label.text = "Your turn    1 Attack    2 Heavy    3 Defend    4 Flee"
	waiting_for_player = true
	var action: String = await action_chosen
	return action


func _on_action(action: String) -> void:
	if not waiting_for_player:
		return
	if action == "heavy" and int(player.magic) < player.HEAVY_STRIKE_COST:
		_log("Not enough Magic. Heavy Sword Strike costs %d." % player.HEAVY_STRIKE_COST)
		_set_commands_enabled(true)
		return
	waiting_for_player = false
	_set_commands_enabled(false)
	action_chosen.emit(action)


func _enemy_act() -> void:
	var badly_hurt := int(enemy.health) * 2 < int(enemy.max_health())
	if badly_hurt and not enemy.defending and randf() < 0.4:
		enemy.defending = true
		_log("%s guards." % enemy.display_name)
		_refresh()
		return
	_strike(enemy, player, false)


func _try_flee() -> bool:
	var chance := FLEE_BASE + float(_power(player, "speed") - enemy.speed) * FLEE_PER_SPEED + float(_power(player, "luck")) * FLEE_PER_LUCK
	chance = clampf(chance, 0.1, 0.9)
	if randf() < chance:
		_log("You escape. Speed %d and Luck %d carry you out." % [_power(player, "speed"), _power(player, "luck")])
		return true
	_log("You fail to escape.")
	return false


func _add_mastery_exp() -> void:
	var gained: int = player.gain_mastery_experience(1)
	if gained > 0:
		_log("Sword Mastery reaches level %d. Sword damage +%d." % [player.mastery_level, player.mastery_level])
	_refresh()


func _add_armor_exp() -> void:
	var gained: int = player.gain_armor_experience(1)
	if gained > 0:
		_log("Armor Mastery reaches level %d. Defence +%d." % [player.armor_level, player.armor_level])
	_refresh()


func _speed_follow_up_chance() -> float:
	var diff := float(_power(player, "speed")) - float(enemy.speed)
	if diff <= SPEED_FOLLOW_UP_MARGIN:
		return 0.0
	return clampf((diff - SPEED_FOLLOW_UP_MARGIN) * SPEED_FOLLOW_UP_PER_POINT, 0.0, SPEED_FOLLOW_UP_MAX_CHANCE)


func _try_speed_follow_up() -> void:
	if enemy == null or int(enemy.health) <= 0:
		return
	var chance := _speed_follow_up_chance()
	if chance <= 0.0 or randf() >= chance:
		return
	_log("Your Speed gives you a follow-up strike!")
	_strike(player, enemy, true, false, SPEED_FOLLOW_UP_POWER)


func _strike(attacker: Node, defender: Node, player_attacking: bool, heavy: bool = false, power_scale: float = 1.0) -> void:
	var bonus := 0
	var power := power_scale
	if player_attacking:
		bonus = int(player.mastery_level)
		if heavy:
			power = 2.0
	var hit := roll_hit(attacker, defender, power, bonus)
	defender.defending = false
	if hit.dodged:
		if player_attacking and heavy:
			_log("%s dodges Heavy Sword Strike. Luck %d." % [enemy.display_name, _power(defender, "luck")])
		elif player_attacking:
			_log("%s dodges. Luck %d." % [enemy.display_name, _power(defender, "luck")])
		else:
			_log("You dodge. Luck %d." % _power(defender, "luck"))
		_refresh()
		return

	defender.health = maxi(0, int(defender.health) - int(hit.damage))
	if not player_attacking:
		_add_armor_exp()
	if player_attacking and heavy:
		if hit.crit and hit.blocked:
			_log("Heavy Sword Strike critically hits for %d, and %s was guarding." % [hit.damage, enemy.display_name])
		elif hit.crit:
			_log("Heavy Sword Strike critically hits for %d." % hit.damage)
		elif hit.blocked:
			_log("Heavy Sword Strike hits %s for %d through a guard." % [enemy.display_name, hit.damage])
		else:
			_log("Heavy Sword Strike hits %s for %d." % [enemy.display_name, hit.damage])
	elif player_attacking:
		if hit.crit and hit.blocked:
			_log("Critical hit for %d, and %s was guarding. Luck %d." % [hit.damage, enemy.display_name, attacker.luck])
		elif hit.crit:
			_log("Critical hit for %d. Luck %d." % [hit.damage, attacker.luck])
		elif hit.blocked:
			_log("You hit %s for %d through a guard." % [enemy.display_name, hit.damage])
		else:
			_log("You hit %s for %d." % [enemy.display_name, hit.damage])
	else:
		if hit.crit and hit.blocked:
			_log("%s critically hits you for %d, and your guard holds. Luck %d." % [enemy.display_name, hit.damage, attacker.luck])
		elif hit.crit:
			_log("%s critically hits you for %d. Luck %d." % [enemy.display_name, hit.damage, attacker.luck])
		elif hit.blocked:
			_log("%s hits you for %d. Your guard holds." % [enemy.display_name, hit.damage])
		else:
			_log("%s hits you for %d." % [enemy.display_name, hit.damage])
	_refresh()


func _finish(result: String) -> void:
	outcome_ready = true
	_set_commands_enabled(false)
	command_row.visible = false
	continue_button.visible = true
	match result:
		"win":
			_log("%s falls." % enemy.display_name)
			var gained_exp: int = player.monster_experience(int(enemy.level))
			var levels_gained: int = player.gain_experience(gained_exp)
			_log("You gain %d experience. %s" % [gained_exp, player.experience_text()])
			if levels_gained > 0:
				_log(player.level_up_text(levels_gained))
			var spoils: Dictionary = player.collect_spoils()
			_log("You find %d coins. You now have %d." % [int(spoils.coins), int(player.coins)])
			if str(spoils.item) != "":
				_log("%s goes into your bag." % Items.display_name(str(spoils.item)))
			var drop_id := str(enemy.get("drop_id"))
			if drop_id != "":
				player.bag.append(drop_id)
				_log("%s drops %s." % [enemy.display_name, Items.display_name(drop_id)])
			var bonus_drop := str(enemy.get("bonus_drop_id"))
			if bonus_drop != "" and randf() < float(enemy.get("bonus_drop_chance")):
				player.bag.append(bonus_drop)
				_log("%s also drops %s." % [enemy.display_name, Items.display_name(bonus_drop)])
			status_label.text = "Victory"
			continue_button.text = "Continue"
			if int(enemy.respawn_hours) > 0:
				enemy.schedule_respawn(player)
				_log("%s will return in %d hours." % [enemy.display_name, int(enemy.respawn_hours)])
			else:
				enemy.health = enemy.max_health()
				enemy.defending = false
		"lose":
			_log("You fall.")
			status_label.text = "Defeated"
			continue_button.text = "Wake up"
		"flee":
			status_label.text = "Escaped"
			continue_button.text = "Continue"
	_refresh()
	await _wait_for_continue()
	if result == "lose":
		_handle_death()
		return
	_shutdown()


func _handle_death() -> void:
	var enemy_name := ""
	if enemy != null:
		enemy_name = str(enemy.display_name)
		enemy.health = enemy.max_health()
		enemy.defending = false
		enemy.defeated = false
		enemy.respawn_at = -1
		enemy.global_position = enemy.home
		enemy.visible = true
		enemy.rearm()
	fighting = false
	outcome_ready = false
	waiting_for_player = false
	player.in_combat = false
	player.defending = false
	enemy = null
	screen.visible = false
	lines.clear()
	var hospital := get_parent().get_node_or_null("GuildHospital")
	if hospital != null and hospital.has_method("wake_from_death"):
		hospital.wake_from_death(enemy_name)


func _wait_for_continue() -> void:
	waiting_for_player = true
	while true:
		var action: String = await action_chosen
		if action == "continue":
			return
		waiting_for_player = true


func _shutdown() -> void:
	fighting = false
	outcome_ready = false
	waiting_for_player = false
	player.in_combat = false
	player.defending = false
	player.global_position = return_position
	if enemy:
		if not enemy.defeated:
			enemy.defending = false
			enemy.rearm()
	screen.visible = false
	lines.clear()


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _log(text: String) -> void:
	lines.append(text)
	while lines.size() > 40:
		lines.remove_at(0)
	log_label.text = "\n".join(lines)
	call_deferred("_follow_log")


func _follow_log() -> void:
	if log_label == null:
		return
	log_label.scroll_to_line(maxi(log_label.get_line_count() - 1, 0))


func _refresh() -> void:
	if enemy == null:
		return
	player_hp_label.text = "%d / %d" % [player.health, player.max_health()]
	enemy_hp_label.text = "%d / %d" % [enemy.health, enemy.max_health()]
	player_bar.max_value = player.max_health()
	player_bar.value = player.health
	enemy_bar.max_value = enemy.max_health()
	enemy_bar.value = enemy.health
	_tint_bar(player_bar, float(player.health) / float(maxi(player.max_health(), 1)))
	_tint_bar(enemy_bar, float(enemy.health) / float(maxi(enemy.max_health(), 1)))
	player_stats_label.text = "Level %d\nStrength %d    Speed %d\nVitality %d    Luck %d    Defence %d\n%d coins" % [player.level, _power(player, "strength"), _power(player, "speed"), player.vitality + player.gear_bonus("vitality"), _power(player, "luck"), player.defence_value(), player.coins]
	if player_magic_label:
		player_magic_label.text = "Magic  %d / %d" % [player.magic, player.max_magic()]
		player_magic_bar.max_value = player.max_magic()
		player_magic_bar.value = player.magic
	var enemy_title := str(enemy.display_name)
	if int(enemy.level) > 0:
		enemy_title += "   Lv %d" % int(enemy.level)
	enemy_name_label.text = enemy_title
	enemy_stats_label.text = "Strength %d    Speed %s\nVitality %d    Luck %d\nDefence %d" % [enemy.strength, _speed_text(enemy.speed), enemy.vitality, enemy.luck, int(enemy.defence)]
	player_guard_label.text = "Guarding" if player.defending else ""
	enemy_guard_label.text = "Guarding" if enemy.defending else ""


func _tint_bar(bar: ProgressBar, ratio: float) -> void:
	var fill := bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill == null:
		return
	if ratio > 0.5:
		fill.bg_color = Color(0.42, 0.78, 0.46)
	elif ratio > 0.25:
		fill.bg_color = Color(0.86, 0.72, 0.32)
	else:
		fill.bg_color = Color(0.82, 0.32, 0.28)


func _show_commands() -> void:
	command_row.visible = true
	continue_button.visible = false


func _set_commands_enabled(enabled: bool) -> void:
	for child in command_row.get_children():
		if child is Button:
			if child == heavy_button:
				child.disabled = (not enabled) or int(player.magic) < player.HEAVY_STRIKE_COST
			else:
				child.disabled = not enabled


func _build() -> void:
	screen = ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.color = Color(0, 0, 0, 0.62)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(screen)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -560.0
	panel.offset_top = -360.0
	panel.offset_right = 560.0
	panel.offset_bottom = 360.0
	panel.clip_contents = true
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.11, 0.14, 0.98), Color(0.85, 0.72, 0.38)))
	screen.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 28.0
	box.offset_top = 18.0
	box.offset_right = -28.0
	box.offset_bottom = -18.0
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Fight"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(status_label)

	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 18)
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(cards)

	var player_card := _fighter_card(str(player.hero_name()), Color(0.95, 0.82, 0.25), true)
	var enemy_card := _fighter_card("Bandit", Color(0.86, 0.28, 0.22), false)
	cards.add_child(player_card.panel)
	cards.add_child(enemy_card.panel)
	player_hp_label = player_card.hp
	enemy_hp_label = enemy_card.hp
	player_bar = player_card.bar
	enemy_bar = enemy_card.bar
	player_stats_label = player_card.stats
	enemy_stats_label = enemy_card.stats
	enemy_name_label = enemy_card.name_label
	player_guard_label = player_card.guard
	enemy_guard_label = enemy_card.guard
	player_magic_label = player_card.magic_label
	player_magic_bar = player_card.magic_bar

	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = false
	log_label.scroll_active = true
	log_label.scroll_following = true
	log_label.fit_content = false
	log_label.selection_enabled = false
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.clip_contents = true
	log_label.custom_minimum_size = Vector2(0, 180)
	log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_label.add_theme_font_size_override("normal_font_size", 18)
	log_label.add_theme_color_override("default_color", Color(0.9, 0.9, 0.92))
	var log_style := _panel_style(Color(0.07, 0.08, 0.1, 1), Color(0.28, 0.3, 0.34))
	log_style.content_margin_left = 14
	log_style.content_margin_right = 14
	log_style.content_margin_top = 10
	log_style.content_margin_bottom = 10
	log_label.add_theme_stylebox_override("normal", log_style)
	box.add_child(log_label)

	command_row = HBoxContainer.new()
	command_row.alignment = BoxContainer.ALIGNMENT_CENTER
	command_row.add_theme_constant_override("separation", 16)
	box.add_child(command_row)

	var attack := _command_button("Attack  [1]", Color(0.75, 0.36, 0.26))
	heavy_button = _command_button("Heavy Strike  [2]", Color(0.62, 0.36, 0.82))
	var defend := _command_button("Defend  [3]", Color(0.28, 0.48, 0.72))
	var flee := _command_button("Flee  [4]", Color(0.36, 0.38, 0.44))
	attack.pressed.connect(func() -> void: _on_action("attack"))
	heavy_button.pressed.connect(func() -> void: _on_action("heavy"))
	defend.pressed.connect(func() -> void: _on_action("defend"))
	flee.pressed.connect(func() -> void: _on_action("flee"))
	command_row.add_child(attack)
	command_row.add_child(heavy_button)
	command_row.add_child(defend)
	command_row.add_child(flee)

	continue_button = _command_button("Continue", Color(0.75, 0.62, 0.28))
	continue_button.visible = false
	continue_button.pressed.connect(func() -> void: _on_action("continue"))
	box.add_child(continue_button)


func _fighter_card(card_name: String, accent: Color, show_magic: bool) -> Dictionary:
	var panel := Panel.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(380, 252 if show_magic else 168)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.14, 0.15, 0.18, 1), accent))

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 16.0
	box.offset_top = 12.0
	box.offset_right = -16.0
	box.offset_bottom = -12.0
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var name_label := Label.new()
	name_label.text = card_name
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", accent)
	box.add_child(name_label)

	var hp := Label.new()
	hp.add_theme_font_size_override("font_size", 16)
	hp.add_theme_color_override("font_color", Color(0.92, 0.92, 0.94))
	box.add_child(hp)

	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 16)
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.08, 0.08, 0.1)
	background.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.42, 0.78, 0.46)
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)

	var magic_label: Label = null
	var magic_bar: ProgressBar = null
	if show_magic:
		magic_label = Label.new()
		magic_label.add_theme_font_size_override("font_size", 16)
		magic_label.add_theme_color_override("font_color", Color(0.78, 0.8, 0.98))
		box.add_child(magic_label)
		magic_bar = ProgressBar.new()
		magic_bar.custom_minimum_size = Vector2(0, 16)
		magic_bar.show_percentage = false
		var magic_background := StyleBoxFlat.new()
		magic_background.bg_color = Color(0.08, 0.08, 0.1)
		magic_background.set_corner_radius_all(4)
		var magic_fill := StyleBoxFlat.new()
		magic_fill.bg_color = Color(0.45, 0.55, 0.95)
		magic_fill.set_corner_radius_all(4)
		magic_bar.add_theme_stylebox_override("background", magic_background)
		magic_bar.add_theme_stylebox_override("fill", magic_fill)
		box.add_child(magic_bar)

	var stats := Label.new()
	stats.add_theme_font_size_override("font_size", 15)
	stats.add_theme_color_override("font_color", Color(0.8, 0.8, 0.84))
	box.add_child(stats)

	var guard := Label.new()
	guard.add_theme_font_size_override("font_size", 14)
	guard.add_theme_color_override("font_color", Color(0.55, 0.78, 0.95))
	box.add_child(guard)

	return {
		"panel": panel,
		"name_label": name_label,
		"hp": hp,
		"bar": bar,
		"stats": stats,
		"guard": guard,
		"magic_label": magic_label,
		"magic_bar": magic_bar,
	}


func _command_button(text: String, color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(168, 46)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96))
	button.add_theme_color_override("font_disabled_color", Color(0.55, 0.55, 0.58))
	button.add_theme_stylebox_override("normal", _button_style(color))
	button.add_theme_stylebox_override("hover", _button_style(color.lightened(0.12)))
	button.add_theme_stylebox_override("pressed", _button_style(color.darkened(0.08)))
	button.add_theme_stylebox_override("disabled", _button_style(Color(0.22, 0.22, 0.25)))
	return button


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(8)
	return style


func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	return style
