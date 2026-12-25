extends Area2D

var player_near := false
var choosing := false
var player: Node
var prompt: CanvasLayer
var hint: Label
var rank_label: Label
var note_label: Label
var hunt_label: Label
var hunt_button: Button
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
	for other_name in ["Bed", "Shop", "Inn", "DungeonVendor"]:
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
		_refresh_hunt()


func _rank_note() -> String:
	if int(player.guild_rank) >= 7:
		return "You hold the highest guild rank, SS."
	if int(player.guild_rank) == 0:
		return "Complete 5 rank F quests to rise. Rank F quests: %d / 5." % int(player.rank_quests)
	return "Rank %s. Complete 5 quests of this rank to rise. No quests of this rank are posted yet." % player.guild_rank_name()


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
	panel.offset_left = -260.0
	panel.offset_top = -280.0
	panel.offset_right = 260.0
	panel.offset_bottom = 280.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.11, 0.14, 0.98)
	style.border_color = Color(0.85, 0.72, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	dim.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 24.0
	box.offset_top = 18.0
	box.offset_right = -24.0
	box.offset_bottom = -18.0
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Guild"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	rank_label = Label.new()
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_label.add_theme_font_size_override("font_size", 18)
	rank_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.35))
	box.add_child(rank_label)

	note_label = Label.new()
	note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_label.add_theme_font_size_override("font_size", 16)
	note_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(note_label)

	hunt_label = Label.new()
	hunt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hunt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hunt_label.add_theme_font_size_override("font_size", 16)
	hunt_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(hunt_label)

	hunt_button = Button.new()
	hunt_button.focus_mode = Control.FOCUS_NONE
	hunt_button.custom_minimum_size = Vector2(0, 42)
	hunt_button.add_theme_font_size_override("font_size", 18)
	hunt_button.pressed.connect(_claim_hunt)
	box.add_child(hunt_button)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(status_label)

	var close := Button.new()
	close.text = "Close"
	close.focus_mode = Control.FOCUS_NONE
	close.custom_minimum_size = Vector2(0, 42)
	close.add_theme_font_size_override("font_size", 18)
	close.pressed.connect(func() -> void: _set_choosing(false))
	box.add_child(close)
