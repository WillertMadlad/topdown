extends CanvasLayer

const STATS: Array[Dictionary] = [
	{"key": "strength", "name": "Strength", "color": Color(0.91, 0.46, 0.32)},
	{"key": "speed", "name": "Speed", "color": Color(0.42, 0.76, 0.95)},
	{"key": "vitality", "name": "Vitality", "color": Color(0.42, 0.82, 0.48)},
	{"key": "luck", "name": "Luck", "color": Color(0.93, 0.78, 0.35)},
]

var player: CharacterBody2D
var dim: ColorRect
var value_labels := {}
var detail_labels := {}
var is_open := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	player = get_parent().get_node("Player")
	_build_menu()
	_set_open(false)


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return

	if _combat_active():
		return

	if key.keycode == KEY_TAB:
		_set_open(not is_open)
		get_viewport().set_input_as_handled()
	elif is_open and key.keycode == KEY_ESCAPE:
		_set_open(false)
		get_viewport().set_input_as_handled()


func _combat_active() -> bool:
	var combat := get_parent().get_node_or_null("Combat")
	return combat != null and combat.fighting


func _set_open(show_menu: bool) -> void:
	is_open = show_menu
	dim.visible = show_menu
	get_tree().paused = show_menu
	if show_menu:
		_refresh()


func _refresh() -> void:
	value_labels["strength"].text = str(player.strength)
	value_labels["speed"].text = str(player.speed)
	value_labels["vitality"].text = str(player.vitality)
	value_labels["luck"].text = str(player.luck)
	detail_labels["strength"].text = "Adds to attack damage."
	detail_labels["speed"].text = "Movement %d. Higher acts first." % int(player.move_speed())
	detail_labels["vitality"].text = "Health %d / %d." % [player.health, player.max_health()]
	detail_labels["luck"].text = "Critical hits, dodges, and escape."


func _build_menu() -> void:
	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -230.0
	panel.offset_top = -268.0
	panel.offset_right = 230.0
	panel.offset_bottom = 268.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.11, 0.14, 0.98)
	style.border_color = Color(0.85, 0.72, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", style)
	dim.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 28.0
	box.offset_top = 22.0
	box.offset_right = -28.0
	box.offset_bottom = -20.0
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Player"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Attributes"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	box.add_child(subtitle)

	var rule := ColorRect.new()
	rule.color = Color(0.85, 0.72, 0.38, 0.55)
	rule.custom_minimum_size = Vector2(0, 2)
	box.add_child(rule)

	for stat in STATS:
		box.add_child(_stat_block(stat))

	var footer := Label.new()
	footer.text = "Tab or Esc to close"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
	box.add_child(footer)


func _stat_block(stat: Dictionary) -> Control:
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 3)

	var row := HBoxContainer.new()
	var name := Label.new()
	name.text = stat["name"]
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.add_theme_font_size_override("font_size", 22)
	name.add_theme_color_override("font_color", stat["color"])
	row.add_child(name)

	var value := Label.new()
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.custom_minimum_size = Vector2(64, 0)
	value.add_theme_font_size_override("font_size", 26)
	value.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	row.add_child(value)
	value_labels[stat["key"]] = value
	block.add_child(row)

	var detail := Label.new()
	detail.add_theme_font_size_override("font_size", 15)
	detail.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	detail_labels[stat["key"]] = detail
	block.add_child(detail)

	var bar := ColorRect.new()
	bar.color = stat["color"]
	bar.custom_minimum_size = Vector2(0, 3)
	block.add_child(bar)
	return block
