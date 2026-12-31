extends Area2D

var player_near := false
var choosing := false
var player: Node
var prompt: CanvasLayer
var hint: Label
var rank_label: Label
var note_label: Label
var debt_label: Label
var pay_button: Button
var quest_box: VBoxContainer
var board_box: VBoxContainer
var hunt_label: Label
var hunt_button: Button
var quest_label: Label
var quest_button: Button
var status_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = get_parent().get_node("Player")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if choosing and key.keycode == KEY_ESCAPE:
		_set_choosing(false)
		get_viewport().set_input_as_handled()
		return
	if player_near and not choosing and key.keycode == KEY_E:
		if _blocked():
			return
		_set_choosing(true)
		get_viewport().set_input_as_handled()


func _on_body_entered(body: Node) -> void:
	if body == player:
		player_near = true
		hint.visible = not choosing


func _on_body_exited(body: Node) -> void:
	if body == player:
		player_near = false
		hint.visible = false
		if choosing:
			_set_choosing(false)


func _blocked() -> bool:
	var combat := get_parent().get_node_or_null("Combat")
	if combat != null and combat.fighting:
		return true
	var menu := get_parent().get_node_or_null("GameMenu")
	if menu != null and menu.open:
		return true
	var stats := get_parent().get_node_or_null("PlayerMenu")
	if stats != null and stats.is_open:
		return true
	for other_name in ["Bed", "Shop", "Inn", "DungeonVendor", "QuestGiver"]:
		var other := get_parent().get_node_or_null(other_name)
		if other != null and other.choosing:
			return true
	return false


func _set_choosing(show_choices: bool) -> void:
	choosing = show_choices
	prompt.visible = show_choices
	hint.visible = player_near and not show_choices
	player.in_combat = show_choices
	get_tree().paused = show_choices
	if show_choices:
		rank_label.text = "Rank: %s    Level %d" % [player.guild_rank_name(), int(player.level)]
		note_label.text = _rank_note()
		status_label.text = ""
		_set_tab(true)
		_refresh_hunt()
		_refresh_quest()
		_refresh_debt()


func _set_tab(show_quests: bool) -> void:
	quest_box.visible = show_quests
	board_box.visible = not show_quests


func _rank_note() -> String:
	if int(player.guild_rank) >= 7:
		return "You hold the highest guild rank, SS."
	if int(player.guild_rank) == 0:
		var note := "Complete 5 rank F quests to rise. Rank F quests: %d / 5." % int(player.rank_quests)
		if int(player.debt) > 0:
			note += " Guild debt blocks promotion until it is paid."
		return note
	return "Rank %s. Complete 5 quests of this rank to rise. No quests of this rank are posted yet." % player.guild_rank_name()


func _refresh_debt() -> void:
	var debt := int(player.debt)
	if debt <= 0:
		debt_label.text = "Guild debt: 0 coins"
		pay_button.text = "No debt to pay"
		pay_button.disabled = true
	else:
		debt_label.text = "Guild debt: %d coins" % debt
		var payable := mini(int(player.coins), debt)
		pay_button.text = "Pay %d coins" % payable
		pay_button.disabled = payable <= 0


func _pay_debt() -> void:
	status_label.text = str(player.pay_debt())
	rank_label.text = "Rank: %s    Level %d" % [player.guild_rank_name(), int(player.level)]
	note_label.text = _rank_note()
	_refresh_debt()


func _refresh_hunt() -> void:
	var ears := int(player.item_count("goblin_ear"))
	hunt_label.text = "Goblin Hunt    Rank F\nTurn in 3 ears for 80 coins.\nGoblin ears: %d" % ears
	if int(player.hunt_turnins) > 0:
		hunt_button.text = "Complete again"
	else:
		hunt_button.text = "Complete"


func _claim_hunt() -> void:
	status_label.text = str(player.claim_hunt())
	rank_label.text = "Rank: %s    Level %d" % [player.guild_rank_name(), int(player.level)]
	note_label.text = _rank_note()
	_refresh_hunt()
	_refresh_quest()
	_refresh_debt()


func _refresh_quest() -> void:
	var state := str(player.quest_state("relic"))
	var relic := int(player.item_count("relic"))
	if state == "none":
		quest_label.text = "Relic Recovery  (one-time quest)\nNot accepted yet.\nSeraphine by the guild counter can offer it."
		quest_button.text = "Not accepted"
		quest_button.disabled = true
	elif state == "accepted":
		quest_label.text = "Relic Recovery  (one-time quest)\nThe Sealed Relic sleeps in a dungeon chest.\nBring it back for 120 coins.\nRelic: %d" % relic
		if relic >= 1:
			quest_button.text = "Turn in"
			quest_button.disabled = false
		else:
			quest_button.text = "Need relic"
			quest_button.disabled = true
	else:
		quest_box.visible = false
		quest_label.text = ""
		quest_button.visible = false


func _claim_relic() -> void:
	status_label.text = str(player.claim_relic())
	rank_label.text = "Rank: %s    Level %d" % [player.guild_rank_name(), int(player.level)]
	note_label.text = _rank_note()
	_refresh_hunt()
	_refresh_quest()
	_refresh_debt()


func _build_prompt() -> void:
	hint = Label.new()
	hint.text = "E  Guild"
	hint.position = Vector2(880, 494)
	hint.visible = false
	hint.z_index = 20
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color.WHITE)
	get_parent().add_child(hint)

	prompt = CanvasLayer.new()
	prompt.layer = 25
	prompt.process_mode = Node.PROCESS_MODE_ALWAYS
	prompt.visible = false
	add_child(prompt)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.35)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	prompt.add_child(dim)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -215.0
	panel.offset_top = -215.0
	panel.offset_right = 215.0
	panel.offset_bottom = 215.0
	panel.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.11, 0.14, 0.98)
	style.border_color = Color(0.85, 0.72, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	dim.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 16.0
	box.offset_top = 10.0
	box.offset_right = -16.0
	box.offset_bottom = -10.0
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Guild"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	rank_label = Label.new()
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_label.add_theme_font_size_override("font_size", 15)
	rank_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.35))
	box.add_child(rank_label)

	note_label = Label.new()
	note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_label.add_theme_font_size_override("font_size", 13)
	note_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(note_label)

	debt_label = Label.new()
	debt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	debt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	debt_label.add_theme_font_size_override("font_size", 13)
	debt_label.add_theme_color_override("font_color", Color(0.93, 0.74, 0.42))
	box.add_child(debt_label)

	pay_button = Button.new()
	pay_button.focus_mode = Control.FOCUS_NONE
	pay_button.custom_minimum_size = Vector2(0, 30)
	pay_button.add_theme_font_size_override("font_size", 14)
	pay_button.pressed.connect(_pay_debt)
	box.add_child(pay_button)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	box.add_child(tabs)

	var quests_tab := Button.new()
	quests_tab.text = "Quests"
	quests_tab.focus_mode = Control.FOCUS_NONE
	quests_tab.custom_minimum_size = Vector2(0, 30)
	quests_tab.add_theme_font_size_override("font_size", 15)
	quests_tab.pressed.connect(func() -> void: _set_tab(true))
	tabs.add_child(quests_tab)

	var board_tab := Button.new()
	board_tab.text = "Board"
	board_tab.focus_mode = Control.FOCUS_NONE
	board_tab.custom_minimum_size = Vector2(0, 30)
	board_tab.add_theme_font_size_override("font_size", 15)
	board_tab.pressed.connect(func() -> void: _set_tab(false))
	tabs.add_child(board_tab)

	quest_box = VBoxContainer.new()
	quest_box.add_theme_constant_override("separation", 7)
	box.add_child(quest_box)

	quest_label = Label.new()
	quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_label.add_theme_font_size_override("font_size", 13)
	quest_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	quest_box.add_child(quest_label)

	quest_button = Button.new()
	quest_button.focus_mode = Control.FOCUS_NONE
	quest_button.custom_minimum_size = Vector2(0, 32)
	quest_button.add_theme_font_size_override("font_size", 15)
	quest_button.pressed.connect(_claim_relic)
	quest_box.add_child(quest_button)

	board_box = VBoxContainer.new()
	board_box.add_theme_constant_override("separation", 7)
	box.add_child(board_box)

	hunt_label = Label.new()
	hunt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hunt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hunt_label.add_theme_font_size_override("font_size", 13)
	hunt_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	board_box.add_child(hunt_label)

	hunt_button = Button.new()
	hunt_button.focus_mode = Control.FOCUS_NONE
	hunt_button.custom_minimum_size = Vector2(0, 32)
	hunt_button.add_theme_font_size_override("font_size", 15)
	hunt_button.pressed.connect(_claim_hunt)
	board_box.add_child(hunt_button)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(status_label)

	var close := Button.new()
	close.text = "Close"
	close.focus_mode = Control.FOCUS_NONE
	close.custom_minimum_size = Vector2(0, 32)
	close.add_theme_font_size_override("font_size", 15)
	close.pressed.connect(func() -> void: _set_choosing(false))
	box.add_child(close)