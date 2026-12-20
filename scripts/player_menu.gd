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
var level_label: Label
var exp_label: Label
var exp_bar: ProgressBar
var magic_label: Label
var magic_bar: ProgressBar
var strike_detail: Label
var mastery_level_label: Label
var mastery_detail: Label
var mastery_bar: ProgressBar
var character_page: VBoxContainer
var equipment_page: VBoxContainer
var character_tab: Button
var equipment_tab: Button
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
	detail_labels["strength"].text = "Adds to attack damage. +2 each level."
	detail_labels["speed"].text = "Movement %d. Higher acts first. +2 each level." % int(player.move_speed())
	detail_labels["vitality"].text = "Health %d / %d. +2 each level." % [player.health, player.max_health()]
	detail_labels["luck"].text = "Critical hits, dodges, and escape. +1 every 5 levels."
	level_label.text = "Level %d" % player.level
	exp_label.text = "Experience  %s" % player.experience_text()
	_set_bar(exp_bar, player.experience, player.exp_for_level(player.level))
	magic_label.text = "Magic  %d / %d" % [player.magic, player.max_magic()]
	_set_bar(magic_bar, player.magic, player.max_magic())
	strike_detail.text = "Active. Costs %d Magic. A heavy blow that hits twice as hard." % player.HEAVY_STRIKE_COST
	mastery_level_label.text = "Level %d" % player.mastery_level
	mastery_detail.text = "Passive. +%d sword damage. A normal attack grants 1 exp." % player.mastery_level
	mastery_detail.text += "  %s" % player.mastery_text()
	_set_bar(mastery_bar, player.mastery_experience, player.exp_for_level(player.mastery_level))


func _build_menu() -> void:
	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -340.0
	panel.offset_top = -470.0
	panel.offset_right = 340.0
	panel.offset_bottom = 470.0
	panel.clip_contents = true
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

	level_label = _centered_label("", 22, Color(0.96, 0.95, 0.92))
	box.add_child(level_label)
	var exp_meter := _meter(Color(0.86, 0.72, 0.32))
	exp_label = exp_meter.label
	exp_bar = exp_meter.bar
	box.add_child(exp_meter.block)
	var magic_meter := _meter(Color(0.45, 0.55, 0.95))
	magic_label = magic_meter.label
	magic_bar = magic_meter.bar
	box.add_child(magic_meter.block)

	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 12)
	character_tab = _tab_button("Character")
	equipment_tab = _tab_button("Equipment")
	character_tab.pressed.connect(func() -> void: _show_page(false))
	equipment_tab.pressed.connect(func() -> void: _show_page(true))
	tabs.add_child(character_tab)
	tabs.add_child(equipment_tab)
	box.add_child(tabs)

	character_page = VBoxContainer.new()
	character_page.add_theme_constant_override("separation", 14)
	character_page.add_child(_section_label("Attributes"))
	for stat in STATS:
		character_page.add_child(_stat_block(stat))
	character_page.add_child(_section_label("Skills"))
	character_page.add_child(_skill_block(
		"Heavy Sword Strike",
		Color(0.91, 0.46, 0.32),
		true
	))
	character_page.add_child(_skill_block(
		"Sword Mastery",
		Color(0.55, 0.78, 0.95),
		false
	))
	box.add_child(character_page)

	equipment_page = VBoxContainer.new()
	equipment_page.add_theme_constant_override("separation", 12)
	equipment_page.add_child(_section_label("Equipment"))
	for slot_name in ["Weapon", "Armor", "Accessory"]:
		equipment_page.add_child(_equipment_slot(slot_name))
	box.add_child(equipment_page)
	_show_page(false)

	var footer := Label.new()
	footer.text = "Tab or Esc to close"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
	box.add_child(footer)


func _show_page(equipment: bool) -> void:
	character_page.visible = not equipment
	equipment_page.visible = equipment
	_style_tab(character_tab, not equipment)
	_style_tab(equipment_tab, equipment)


func _tab_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(170, 40)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	return button


func _style_tab(button: Button, selected: bool) -> void:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(8)
	style.set_border_width_all(2)
	if selected:
		style.bg_color = Color(0.24, 0.19, 0.1)
		style.border_color = Color(0.85, 0.72, 0.38)
	else:
		style.bg_color = Color(0.14, 0.14, 0.17)
		style.border_color = Color(0.38, 0.38, 0.42)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)


func _equipment_slot(slot_name: String) -> Control:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 72)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 16.0
	row.offset_top = 12.0
	row.offset_right = -16.0
	row.offset_bottom = -12.0
	slot.add_child(row)

	var name := Label.new()
	name.text = slot_name
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name.add_theme_font_size_override("font_size", 20)
	name.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	row.add_child(name)

	var empty := Label.new()
	empty.text = "Empty"
	empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	empty.add_theme_font_size_override("font_size", 16)
	empty.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
	row.add_child(empty)
	return slot


func _centered_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _section_label(text: String) -> Label:
	var label := _centered_label(text, 15, Color(0.72, 0.72, 0.76))
	return label


func _set_bar(bar: ProgressBar, current: int, maximum: int) -> void:
	bar.max_value = maxi(maximum, 1)
	bar.value = current if maximum > 0 else bar.max_value


func _meter(fill_color: Color) -> Dictionary:
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 4)
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.92))
	block.add_child(label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 14)
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.08, 0.08, 0.1)
	background.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	block.add_child(bar)
	return {"block": block, "label": label, "bar": bar}


func _skill_block(skill_name: String, color: Color, active: bool) -> Control:
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 3)
	var row := HBoxContainer.new()
	var name := Label.new()
	name.text = skill_name
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.add_theme_font_size_override("font_size", 20)
	name.add_theme_color_override("font_color", color)
	row.add_child(name)
	var kind := Label.new()
	kind.text = "Active" if active else "Passive"
	kind.add_theme_font_size_override("font_size", 14)
	kind.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	row.add_child(kind)
	block.add_child(row)
	if not active:
		mastery_level_label = Label.new()
		mastery_level_label.add_theme_font_size_override("font_size", 16)
		mastery_level_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.94))
		block.add_child(mastery_level_label)
		var meter := _meter(color)
		mastery_bar = meter.bar
		meter.bar.get_parent().remove_child(meter.bar)
		block.add_child(meter.bar)
		meter.block.free()
	var detail := Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 14)
	detail.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	block.add_child(detail)
	if active:
		strike_detail = detail
	else:
		mastery_detail = detail
	return block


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
