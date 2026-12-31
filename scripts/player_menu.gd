extends CanvasLayer

const Items = preload("res://scripts/items.gd")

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
var title_label: Label
var level_label: Label
var debt_label: Label
var exp_label: Label
var exp_bar: ProgressBar
var magic_label: Label
var magic_bar: ProgressBar
var energy_label: Label
var energy_bar: ProgressBar
var hunger_label: Label
var hunger_bar: ProgressBar
var strike_detail: Label
var mastery_level_label: Label
var mastery_detail: Label
var mastery_bar: ProgressBar
var armor_level_label: Label
var armor_detail: Label
var armor_bar: ProgressBar
var mining_level_label: Label
var mining_detail: Label
var mining_bar: ProgressBar
var blacksmith_level_label: Label
var blacksmith_detail: Label
var blacksmith_bar: ProgressBar
var character_page: VBoxContainer
var character_scroll: ScrollContainer
var character_margin: MarginContainer
var active_skills_toggle: Button
var passive_skills_toggle: Button
var active_skills_list: VBoxContainer
var passive_skills_list: VBoxContainer
var active_skills_open := true
var passive_skills_open := true
var equipment_page: VBoxContainer
var bag_page: VBoxContainer
var bag_list: VBoxContainer
var bag_status: Label
var defence_label: Label
var heal_label: Label
var character_tab: Button
var equipment_tab: Button
var bag_tab: Button
var slot_labels := {}
var slot_panels := {}
var unequip_buttons := {}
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

	if _combat_active() or _game_menu_open() or _any_menu_open():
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


func _game_menu_open() -> bool:
	var game_menu := get_parent().get_node_or_null("GameMenu")
	return game_menu != null and game_menu.open


func _any_menu_open() -> bool:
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
	var smith := get_parent().get_node_or_null("Blacksmith")
	if smith != null and smith.choosing:
		return true
	var hospital := get_parent().get_node_or_null("GuildHospital")
	if hospital != null and hospital.choosing:
		return true
	for rescuer_name in ["Rescuer_mira", "Rescuer_bram", "Rescuer_jax"]:
		var rescuer := get_parent().get_node_or_null(rescuer_name)
		if rescuer != null and rescuer.choosing:
			return true
	return false


func _set_open(show_menu: bool) -> void:
	is_open = show_menu
	dim.visible = show_menu
	get_tree().paused = show_menu
	if show_menu:
		_refresh()


func _refresh() -> void:
	title_label.text = str(player.hero_name())
	value_labels["strength"].text = _stat_text(player.strength, player.gear_bonus("strength"))
	value_labels["speed"].text = _stat_text(player.speed, player.gear_bonus("speed"))
	value_labels["vitality"].text = _stat_text(player.vitality, player.gear_bonus("vitality"))
	value_labels["luck"].text = _stat_text(player.luck, player.gear_bonus("luck"))
	detail_labels["strength"].text = "Adds to attack damage."
	detail_labels["speed"].text = "Movement %d. Higher acts first." % int(player.move_speed())
	detail_labels["vitality"].text = "Health %d / %d." % [player.health, player.max_health()]
	detail_labels["luck"].text = "Critical hits, dodges, and escape."
	defence_label.text = "Defence %d." % player.defence_value()
	heal_label.text = str(player.heal_status_text())
	heal_label.visible = heal_label.text != ""
	level_label.text = "Level %d     %d coins" % [player.level, player.coins]
	debt_label.text = "Guild debt: %d coins" % int(player.debt)
	exp_label.text = "Experience  %s" % player.experience_text()
	_set_bar(exp_bar, player.experience, player.exp_for_level(player.level))
	magic_label.text = "Magic  %d / %d" % [player.magic, player.max_magic()]
	_set_bar(magic_bar, player.magic, player.max_magic())
	energy_label.text = "Energy  %d / %d%s" % [int(round(player.energy)), int(player.ENERGY_MAX), "  (Exhausted)" if player.is_exhausted() else ""]
	_set_bar(energy_bar, int(round(player.energy)), int(player.ENERGY_MAX))
	hunger_label.text = "Hunger  %d / %d" % [int(round(player.hunger)), int(player.HUNGER_MAX)]
	_set_bar(hunger_bar, int(round(player.hunger)), int(player.HUNGER_MAX))
	strike_detail.text = "Active. Costs %d Magic. A heavy blow that hits twice as hard." % player.HEAVY_STRIKE_COST
	mastery_level_label.text = "Level %d" % player.mastery_level
	mastery_detail.text = "Passive. +%d sword damage. A normal attack grants 1 exp." % player.mastery_level
	mastery_detail.text += "  %s" % player.mastery_text()
	_set_bar(mastery_bar, player.mastery_experience, player.exp_for_level(player.mastery_level))
	armor_level_label.text = "Level %d" % player.armor_level
	armor_detail.text = "Passive. +%d Defence. A hit you take grants 1 exp." % player.armor_level
	armor_detail.text += "  %s" % player.armor_text()
	_set_bar(armor_bar, player.armor_experience, player.exp_for_level(player.armor_level))
	mining_level_label.text = "Level %d" % player.mining_level
	mining_detail.text = "Passive. Mining minigame target zone widens. Mining grants exp."
	mining_detail.text += "  %s" % player.mining_text()
	_set_bar(mining_bar, player.mining_experience, player.exp_for_level(player.mining_level))
	blacksmith_level_label.text = "Level %d" % player.blacksmith_level
	blacksmith_detail.text = "Passive. Smithing minigame timing window widens. Smithing grants exp."
	blacksmith_detail.text += "  %s" % player.blacksmith_text()
	_set_bar(blacksmith_bar, player.blacksmith_experience, player.exp_for_level(player.blacksmith_level))
	_refresh_equipment()
	_refresh_bag()


func _build_menu() -> void:
	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -340.0
	panel.offset_top = -500.0
	panel.offset_right = 340.0
	panel.offset_bottom = 500.0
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

	title_label = Label.new()
	title_label.text = "Player"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title_label)

	level_label = _centered_label("", 22, Color(0.96, 0.95, 0.92))
	box.add_child(level_label)
	debt_label = _centered_label("", 16, Color(0.93, 0.74, 0.42))
	box.add_child(debt_label)
	var exp_meter := _meter(Color(0.86, 0.72, 0.32))
	exp_label = exp_meter.label
	exp_bar = exp_meter.bar
	box.add_child(exp_meter.block)
	var magic_meter := _meter(Color(0.45, 0.55, 0.95))
	magic_label = magic_meter.label
	magic_bar = magic_meter.bar
	box.add_child(magic_meter.block)
	var energy_meter := _meter(Color(0.45, 0.78, 0.92))
	energy_label = energy_meter.label
	energy_bar = energy_meter.bar
	_small_meter(energy_meter)
	box.add_child(energy_meter.block)
	var hunger_meter := _meter(Color(0.90, 0.62, 0.30))
	hunger_label = hunger_meter.label
	hunger_bar = hunger_meter.bar
	_small_meter(hunger_meter)
	box.add_child(hunger_meter.block)

	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 12)
	character_tab = _tab_button("Character")
	equipment_tab = _tab_button("Equipment")
	bag_tab = _tab_button("Bag")
	character_tab.custom_minimum_size = Vector2(150, 40)
	equipment_tab.custom_minimum_size = Vector2(150, 40)
	bag_tab.custom_minimum_size = Vector2(150, 40)
	character_tab.pressed.connect(func() -> void: _show_page("character"))
	equipment_tab.pressed.connect(func() -> void: _show_page("equipment"))
	bag_tab.pressed.connect(func() -> void: _show_page("bag"))
	tabs.add_child(character_tab)
	tabs.add_child(equipment_tab)
	tabs.add_child(bag_tab)
	box.add_child(tabs)

	character_scroll = ScrollContainer.new()
	character_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	character_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	character_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	box.add_child(character_scroll)
	character_margin = MarginContainer.new()
	character_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	character_scroll.add_child(character_margin)
	character_page = VBoxContainer.new()
	character_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	character_page.add_theme_constant_override("separation", 14)
	character_page.add_child(_section_label("Attributes"))
	for stat in STATS:
		character_page.add_child(_stat_block(stat))
	defence_label = Label.new()
	defence_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	defence_label.add_theme_font_size_override("font_size", 16)
	defence_label.add_theme_color_override("font_color", Color(0.72, 0.78, 0.86))
	character_page.add_child(defence_label)
	heal_label = Label.new()
	heal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heal_label.add_theme_font_size_override("font_size", 16)
	heal_label.add_theme_color_override("font_color", Color(0.62, 0.82, 0.62))
	character_page.add_child(heal_label)
	character_page.add_child(_section_label("Skills"))
	active_skills_toggle = _skill_group_header("Active Skills", active_skills_open)
	active_skills_toggle.pressed.connect(func() -> void: _toggle_skill_group("active"))
	character_page.add_child(active_skills_toggle)
	active_skills_list = VBoxContainer.new()
	active_skills_list.add_theme_constant_override("separation", 10)
	active_skills_list.visible = active_skills_open
	active_skills_list.add_child(_skill_block(
		"Heavy Sword Strike",
		Color(0.91, 0.46, 0.32),
		true
	))
	character_page.add_child(active_skills_list)
	passive_skills_toggle = _skill_group_header("Passive Skills", passive_skills_open)
	passive_skills_toggle.pressed.connect(func() -> void: _toggle_skill_group("passive"))
	character_page.add_child(passive_skills_toggle)
	passive_skills_list = VBoxContainer.new()
	passive_skills_list.add_theme_constant_override("separation", 10)
	passive_skills_list.visible = passive_skills_open
	passive_skills_list.add_child(_skill_block(
		"Sword Mastery",
		Color(0.55, 0.78, 0.95),
		false
	))
	passive_skills_list.add_child(_skill_block(
		"Armor Mastery",
		Color(0.62, 0.74, 0.86),
		false,
		"armor"
	))
	passive_skills_list.add_child(_skill_block(
		"Mining",
		Color(0.93, 0.78, 0.35),
		false,
		"mining"
	))
	passive_skills_list.add_child(_skill_block(
		"Blacksmithing",
		Color(0.85, 0.45, 0.25),
		false,
		"blacksmith"
	))
	character_page.add_child(passive_skills_list)
	character_margin.add_child(character_page)
	_update_character_scroll()

	equipment_page = VBoxContainer.new()
	equipment_page.add_theme_constant_override("separation", 8)
	equipment_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	equipment_page.add_child(_section_label("Equipment"))
	for gear_slot in [["weapon", "Weapon"], ["shield", "Shield"], ["helm", "Helm"], ["body", "Body"], ["legs", "Legs"], ["gloves", "Gloves"], ["boots", "Boots"]]:
		equipment_page.add_child(_equipment_slot(str(gear_slot[0]), str(gear_slot[1])).slot)
	box.add_child(equipment_page)

	bag_page = VBoxContainer.new()
	bag_page.add_theme_constant_override("separation", 8)
	bag_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bag_page.visible = false
	bag_page.add_child(_section_label("Bag"))
	var bag_scroll := ScrollContainer.new()
	bag_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bag_scroll.custom_minimum_size = Vector2(0, 460)
	bag_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bag_page.add_child(bag_scroll)
	bag_list = VBoxContainer.new()
	bag_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bag_list.add_theme_constant_override("separation", 8)
	bag_scroll.add_child(bag_list)
	bag_status = Label.new()
	bag_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_status.add_theme_font_size_override("font_size", 15)
	bag_status.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	bag_page.add_child(bag_status)
	box.add_child(bag_page)
	_show_page("character")

	var footer := Label.new()
	footer.text = "Tab or Esc to close"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
	box.add_child(footer)


func _show_page(page: String) -> void:
	character_scroll.visible = page == "character"
	equipment_page.visible = page == "equipment"
	bag_page.visible = page == "bag"
	_style_tab(character_tab, page == "character")
	_style_tab(equipment_tab, page == "equipment")
	_style_tab(bag_tab, page == "bag")


func _stat_text(base: int, bonus: int) -> String:
	if bonus == 0:
		return str(base)
	return "%d + %d" % [base, bonus]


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


func _refresh_equipment() -> void:
	if slot_labels.is_empty():
		return
	for slot_name in slot_labels.keys():
		var item_id := str(player.equipped.get(slot_name, ""))
		var shield_free: bool = bool(player.shield_allowed())
		var blocked: bool = slot_name == "shield" and item_id == "" and not shield_free
		var value: Label = slot_labels[slot_name]
		var button: Button = unequip_buttons[slot_name]
		if blocked:
			value.text = "Blocked"
			value.add_theme_color_override("font_color", Color(0.75, 0.42, 0.38))
			button.visible = false
			_style_slot(slot_panels[slot_name], true)
		elif item_id == "":
			value.text = "Empty"
			value.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
			button.visible = false
			_style_slot(slot_panels[slot_name], false)
		else:
			value.text = Items.display_name(item_id)
			value.add_theme_color_override("font_color", Color(0.93, 0.9, 0.8))
			button.visible = true
			_style_slot(slot_panels[slot_name], false)


func _refresh_bag() -> void:
	if bag_list == null:
		return
	for child in bag_list.get_children():
		child.free()
	var rows: Array = Items.stack_bag(player.bag)
	if rows.is_empty():
		var empty := Label.new()
		empty.text = "Your bag is empty."
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_theme_font_size_override("font_size", 16)
		empty.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
		bag_list.add_child(empty)
		return
	for row in rows:
		bag_list.add_child(_bag_row(str(row.item), int(row.count)))


func _bag_row(item_string: String, count: int) -> Panel:
	var item := Items.get_item(item_string)
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 62)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14.0
	row.offset_top = 6.0
	row.offset_right = -14.0
	row.offset_bottom = -6.0
	slot.add_child(row)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name := Label.new()
	name.text = "%s  x%d" % [Items.display_name(item_string), count]
	name.add_theme_font_size_override("font_size", 18)
	name.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	words.add_child(name)
	var detail := Label.new()
	detail.text = str(item.get("blurb", ""))
	detail.add_theme_font_size_override("font_size", 14)
	detail.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	words.add_child(detail)
	row.add_child(words)
	var action := "Equip"
	if int(item.get("heal", 0)) > 0 or int(item.get("heal_percent", 0)) > 0 or int(item.get("magic", 0)) > 0 or int(item.get("hunger", 0)) > 0 or str(item.get("use", "")) != "":
		action = "Use"
	elif str(item.get("slot", "")) == "":
		action = ""
	if action != "":
		var button := _tab_button(action)
		button.custom_minimum_size = Vector2(96, 36)
		var chosen := item_string
		var chosen_action := action
		button.pressed.connect(func() -> void:
			if chosen_action == "Use":
				bag_status.text = player.use_from_bag(chosen)
			else:
				bag_status.text = player.equip_from_bag(chosen)
			_refresh()
		)
		row.add_child(button)
	return slot


func _style_slot(slot: Panel, blocked: bool) -> void:
	var style := StyleBoxFlat.new()
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	if blocked:
		style.bg_color = Color(0.16, 0.12, 0.12)
		style.border_color = Color(0.55, 0.32, 0.28)
	else:
		style.bg_color = Color(0.14, 0.15, 0.18)
		style.border_color = Color(0.45, 0.4, 0.28)
	slot.add_theme_stylebox_override("panel", style)


func _equipment_slot(slot_key: String, slot_name: String) -> Dictionary:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 58)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 16.0
	row.offset_top = 8.0
	row.offset_right = -16.0
	row.offset_bottom = -8.0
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

	var unequip := _tab_button("Unequip")
	unequip.custom_minimum_size = Vector2(110, 36)
	unequip.visible = false
	var chosen := slot_key
	unequip.pressed.connect(func() -> void:
		bag_status.text = player.unequip_slot(chosen)
		_show_page("equipment")
		_refresh()
	)
	row.add_child(unequip)
	slot_labels[slot_key] = empty
	slot_panels[slot_key] = slot
	unequip_buttons[slot_key] = unequip
	return {"slot": slot, "value": empty}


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


func _skill_group_text(title: String, open: bool) -> String:
	return "%s  %s" % ["[-]" if open else "[+]", title]


func _skill_group_header(title: String, open: bool) -> Button:
	var header := Button.new()
	header.text = _skill_group_text(title, open)
	header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	header.focus_mode = Control.FOCUS_NONE
	header.custom_minimum_size = Vector2(0, 30)
	header.add_theme_font_size_override("font_size", 16)
	header.add_theme_color_override("font_color", Color(0.88, 0.82, 0.62))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.16, 0.20)
	style.border_color = Color(0.42, 0.38, 0.30)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	header.add_theme_stylebox_override("normal", style)
	header.add_theme_stylebox_override("hover", style)
	header.add_theme_stylebox_override("pressed", style)
	return header


func _toggle_skill_group(group_name: String) -> void:
	if group_name == "active":
		active_skills_open = not active_skills_open
		active_skills_list.visible = active_skills_open
		active_skills_toggle.text = _skill_group_text("Active Skills", active_skills_open)
	else:
		passive_skills_open = not passive_skills_open
		passive_skills_list.visible = passive_skills_open
		passive_skills_toggle.text = _skill_group_text("Passive Skills", passive_skills_open)
		_update_character_scroll()


func _update_character_scroll() -> void:
	var show_scroll := passive_skills_open
	character_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS if show_scroll else ScrollContainer.SCROLL_MODE_DISABLED
	character_margin.add_theme_constant_override("margin_right", 0 if show_scroll else 8)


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


func _small_meter(meter: Dictionary) -> void:
	meter.block.add_theme_constant_override("separation", 1)
	meter.label.add_theme_font_size_override("font_size", 11)
	meter.bar.custom_minimum_size = Vector2(300, 7)
	meter.bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func _skill_block(skill_name: String, color: Color, active: bool, slot: String = "") -> Control:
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
		var level_label := Label.new()
		level_label.add_theme_font_size_override("font_size", 16)
		level_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.94))
		block.add_child(level_label)
		var meter := _meter(color)
		var skill_bar: ProgressBar = meter.bar
		meter.bar.get_parent().remove_child(meter.bar)
		block.add_child(skill_bar)
		if slot == "armor":
			armor_level_label = level_label
			armor_bar = skill_bar
		elif slot == "mining":
			mining_level_label = level_label
			mining_bar = skill_bar
		elif slot == "blacksmith":
			blacksmith_level_label = level_label
			blacksmith_bar = skill_bar
		else:
			mastery_level_label = level_label
			mastery_bar = skill_bar
	var detail := Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 14)
	detail.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	block.add_child(detail)
	if active:
		strike_detail = detail
	elif slot == "armor":
		armor_detail = detail
	elif slot == "mining":
		mining_detail = detail
	elif slot == "blacksmith":
		blacksmith_detail = detail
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
	var value_pad := Control.new()
	value_pad.custom_minimum_size = Vector2(18, 0)
	row.add_child(value_pad)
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