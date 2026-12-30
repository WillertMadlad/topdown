extends Area2D

@export var requires_house_rent := false

var player_near := false
var choosing := false
var player: Node
var prompt: CanvasLayer
var hint: Label
var rest_label: Label
var sleep_hours_button: Button
var sleep_morning_button: Button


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
		hint.position = global_position + Vector2(-28, -46)
		hint.text = "E  Sleep"
		if requires_house_rent and not player.house_is_rented():
			hint.text = "E  House (locked)"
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
	var shop := get_parent().get_node_or_null("Shop")
	if shop != null and shop.choosing:
		return true
	var inn := get_parent().get_node_or_null("Inn")
	if inn != null and inn.choosing:
		return true
	var vendor := get_parent().get_node_or_null("DungeonVendor")
	if vendor != null and vendor.choosing:
		return true
	var guild := get_parent().get_node_or_null("Guild")
	return guild != null and guild.choosing


func _sleep_hours() -> void:
	if requires_house_rent and not player.house_is_rented():
		_set_choosing(false)
		return
	player.sleep_hours(8)
	_set_choosing(false)


func _sleep_until_morning() -> void:
	if requires_house_rent and not player.house_is_rented():
		_set_choosing(false)
		return
	player.sleep_until_morning()
	_set_choosing(false)


func _set_choosing(show_choices: bool) -> void:
	choosing = show_choices
	prompt.visible = show_choices
	hint.visible = player_near and not show_choices
	player.in_combat = show_choices
	get_tree().paused = show_choices
	if show_choices:
		_refresh()


func _refresh() -> void:
	var locked: bool = requires_house_rent and not player.house_is_rented()
	if locked:
		rest_label.text = "The house is locked. Rent it from the Inn: %d coins for %d days." % [int(player.HOUSE_RENT_PRICE), int(player.HOUSE_RENT_DAYS)]
	else:
		rest_label.text = "Restores 100 health and 100 magic."
	sleep_hours_button.disabled = locked
	sleep_morning_button.disabled = locked


func _build_prompt() -> void:
	hint = Label.new()
	hint.text = "E  Sleep"
	hint.position = Vector2(560, 48)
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
	panel.offset_left = -180.0
	panel.offset_top = -150.0
	panel.offset_right = 180.0
	panel.offset_bottom = 150.0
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
	box.offset_top = 16.0
	box.offset_right = -24.0
	box.offset_bottom = -16.0
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Bed"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	rest_label = Label.new()
	rest_label.text = "Restores 100 health and 100 magic."
	rest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rest_label.add_theme_font_size_override("font_size", 14)
	rest_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(rest_label)

	sleep_hours_button = _choice("Sleep 8 hours")
	sleep_hours_button.pressed.connect(_sleep_hours)
	box.add_child(sleep_hours_button)
	sleep_morning_button = _choice("Sleep until 6 AM")
	sleep_morning_button.pressed.connect(_sleep_until_morning)
	box.add_child(sleep_morning_button)
	var cancel := _choice("Cancel")
	cancel.pressed.connect(func() -> void: _set_choosing(false))
	box.add_child(cancel)


func _choice(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0, 42)
	button.add_theme_font_size_override("font_size", 18)
	return button
