extends CanvasLayer

const GAME_SCENE := "res://scenes/main.tscn"

var in_game := false
var open := false
var screen: ColorRect
var status_label: Label
var resume_button: Button
var action_box: VBoxContainer
var slot_box: VBoxContainer
var slot_buttons: Array[Button] = []
var slot_mode := "load"
var pending_delete := 0
var name_box: VBoxContainer
var name_edit: LineEdit


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	in_game = get_parent() != null and get_parent().has_node("Player")
	_build()
	_set_open(not in_game)


func _unhandled_input(event: InputEvent) -> void:
	if not in_game or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo or key.keycode != KEY_ESCAPE:
		return
	if _combat_active() or _stats_open() or _bed_open():
		return
	_set_open(not open)
	get_viewport().set_input_as_handled()


func _combat_active() -> bool:
	var combat := get_parent().get_node_or_null("Combat")
	return combat != null and combat.fighting


func _stats_open() -> bool:
	var stats := get_parent().get_node_or_null("PlayerMenu")
	return stats != null and stats.is_open


func _bed_open() -> bool:
	var bed := get_parent().get_node_or_null("Bed")
	if bed != null and bed.choosing:
		return true
	var shop := get_parent().get_node_or_null("Shop")
	if shop != null and shop.choosing:
		return true
	var inn := get_parent().get_node_or_null("Inn")
	if inn != null and inn.choosing:
		return true
	var guild := get_parent().get_node_or_null("Guild")
	if guild != null and guild.choosing:
		return true
	var hospital := get_parent().get_node_or_null("GuildHospital")
	return hospital != null and hospital.choosing


func _set_open(show_menu: bool) -> void:
	open = show_menu
	screen.visible = show_menu
	if in_game:
		get_tree().paused = show_menu
	if show_menu:
		_show_actions()
	_refresh_buttons()


func _start_new_game() -> void:
	action_box.visible = false
	slot_box.visible = false
	name_box.visible = true
	name_edit.text = ""
	status_label.text = "Pick a Player name."
	if name_edit.is_inside_tree():
		name_edit.grab_focus()


func _confirm_new_game() -> void:
	var Save = preload("res://scripts/save_game.gd")
	var chosen := name_edit.text.strip_edges()
	if chosen == "":
		chosen = "Hero"
	Save.pending_player_name = chosen
	Save.load_on_start = false
	Save.active_slot = 0
	get_tree().paused = false
	get_tree().change_scene_to_file(GAME_SCENE)


func _save_game() -> void:
	if not in_game:
		status_label.text = "Start a game before saving."
		return
	_show_slots("save")


func _load_game() -> void:
	_show_slots("load")


func _delete_game() -> void:
	_show_slots("delete")


func _show_actions() -> void:
	action_box.visible = true
	slot_box.visible = false
	name_box.visible = false
	pending_delete = 0


func _show_slots(mode: String) -> void:
	slot_mode = mode
	pending_delete = 0
	action_box.visible = false
	slot_box.visible = true
	name_box.visible = false
	var Save = preload("res://scripts/save_game.gd")
	for slot in range(1, Save.SLOT_COUNT + 1):
		slot_buttons[slot - 1].text = Save.summary(slot)
	if mode == "save":
		status_label.text = "Choose a slot to save."
	elif mode == "delete":
		status_label.text = "Choose a slot to delete."
	else:
		status_label.text = "Choose a slot to load."


func _pick_slot(slot: int) -> void:
	var Save = preload("res://scripts/save_game.gd")
	if slot_mode == "save":
		pending_delete = 0
		if not in_game:
			status_label.text = "Start a game before saving."
			return
		var player := get_parent().get_node("Player")
		if Save.save_player(player, slot):
			slot_buttons[slot - 1].text = Save.summary(slot)
			status_label.text = "Saved to slot %d." % slot
		else:
			status_label.text = "Could not save."
		return
	if slot_mode == "delete":
		if not Save.has_slot(slot):
			pending_delete = 0
			status_label.text = "Slot %d is already empty." % slot
			return
		if pending_delete != slot:
			pending_delete = slot
			status_label.text = "Click slot %d again to delete it." % slot
			return
		pending_delete = 0
		if Save.delete_slot(slot):
			slot_buttons[slot - 1].text = Save.summary(slot)
			status_label.text = "Deleted slot %d." % slot
		else:
			status_label.text = "Could not delete slot %d." % slot
		return
	pending_delete = 0
	if not Save.has_slot(slot):
		status_label.text = "Slot %d is empty." % slot
		return
	Save.pending_slot = slot
	Save.load_on_start = true
	get_tree().paused = false
	get_tree().change_scene_to_file(GAME_SCENE)


func _refresh_buttons() -> void:
	if resume_button:
		resume_button.visible = in_game and open


func _build() -> void:
	screen = ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.color = Color(0.05, 0.12, 0.08, 0.94)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(screen)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280.0
	panel.offset_top = -320.0
	panel.offset_right = 280.0
	panel.offset_bottom = 320.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.11, 0.14, 0.98)
	style.border_color = Color(0.85, 0.72, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", style)
	screen.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 36.0
	box.offset_top = 28.0
	box.offset_right = -36.0
	box.offset_bottom = -24.0
	box.add_theme_constant_override("separation", 16)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(box)

	var title := Label.new()
	title.text = "Topdown"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Main Menu" if not in_game else "Paused"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	box.add_child(subtitle)

	action_box = VBoxContainer.new()
	action_box.add_theme_constant_override("separation", 16)
	box.add_child(action_box)

	resume_button = _menu_button("Resume")
	resume_button.pressed.connect(func() -> void: _set_open(false))
	action_box.add_child(resume_button)

	var new_game := _menu_button("Start New Game")
	new_game.pressed.connect(_start_new_game)
	action_box.add_child(new_game)

	var save_game := _menu_button("Save Game")
	save_game.pressed.connect(_save_game)
	action_box.add_child(save_game)

	var load_game := _menu_button("Load Game")
	load_game.pressed.connect(_load_game)
	action_box.add_child(load_game)

	var delete_game := _menu_button("Delete Saved Game")
	delete_game.pressed.connect(_delete_game)
	action_box.add_child(delete_game)

	slot_box = VBoxContainer.new()
	slot_box.visible = false
	slot_box.add_theme_constant_override("separation", 8)
	box.add_child(slot_box)
	var Save = preload("res://scripts/save_game.gd")
	for slot in range(1, Save.SLOT_COUNT + 1):
		var slot_button := _menu_button(Save.summary(slot))
		slot_button.custom_minimum_size = Vector2(360, 44)
		var chosen := slot
		slot_button.pressed.connect(func() -> void: _pick_slot(chosen))
		slot_buttons.append(slot_button)
		slot_box.add_child(slot_button)
	var back := _menu_button("Back")
	back.custom_minimum_size = Vector2(360, 44)
	back.pressed.connect(_show_actions)
	slot_box.add_child(back)

	name_box = VBoxContainer.new()
	name_box.visible = false
	name_box.add_theme_constant_override("separation", 12)
	box.add_child(name_box)
	var name_title := Label.new()
	name_title.text = "Pick a Player Name"
	name_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_title.add_theme_font_size_override("font_size", 20)
	name_title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	name_box.add_child(name_title)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Enter name"
	name_edit.max_length = 16
	name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_edit.custom_minimum_size = Vector2(360, 46)
	name_edit.add_theme_font_size_override("font_size", 20)
	name_edit.text_submitted.connect(func(_text: String) -> void: _confirm_new_game())
	name_box.add_child(name_edit)
	var start_button := _menu_button("Start")
	start_button.custom_minimum_size = Vector2(360, 44)
	start_button.pressed.connect(_confirm_new_game)
	name_box.add_child(start_button)
	var name_back := _menu_button("Back")
	name_back.custom_minimum_size = Vector2(360, 44)
	name_back.pressed.connect(_show_actions)
	name_box.add_child(name_back)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(status_label)
	_refresh_buttons()


func _menu_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(280, 52)
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.18, 0.16, 0.12)
	normal.border_color = Color(0.85, 0.72, 0.38)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.28, 0.23, 0.14)
	hover.border_color = Color(0.85, 0.72, 0.38)
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	return button
