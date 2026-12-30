extends Area2D

const Items = preload("res://scripts/items.gd")

var player_near := false
var choosing := false
var inn_page := "bar"
var player: Node
var prompt: CanvasLayer
var hint: Label
var coins_label: Label
var status_label: Label
var list_box: VBoxContainer
var bar_tab: Button
var meal_tab: Button
var room_tab: Button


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
	for other_name in ["Bed", "Shop", "Guild", "DungeonVendor"]:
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
		inn_page = "bar"
		status_label.text = ""
		_refresh()


func _show_page(page: String) -> void:
	inn_page = page
	_refresh()


func _refresh() -> void:
	coins_label.text = "%d coins" % int(player.coins)
	_style_tab(bar_tab, inn_page == "bar")
	_style_tab(meal_tab, inn_page == "meal")
	_style_tab(room_tab, inn_page == "room")
	for child in list_box.get_children():
		child.free()
	if inn_page == "meal":
		list_box.add_child(_note("A meal is eaten here and restores health over 12 hours."))
		list_box.add_child(_note("You can buy another when 11 hours or less remain."))
		var left := int(player.meal_minutes_left())
		if left > 0:
			list_box.add_child(_note("Current meal: %s left." % _duration_text(left)))
		for item_id in Items.INN_MEAL_IDS:
			var meal := Items.get_item(item_id)
			var meal_title := "%s    %d coins" % [meal.name, int(meal.price)]
			list_box.add_child(_meal_row(meal_title, str(meal.blurb), left > 11 * 60))
		return
	if inn_page == "room":
		list_box.add_child(_note("A room costs 20 coins for 24 hours."))
		list_box.add_child(_note("Rented rooms are upstairs. The bed is inside."))
		for room_index in range(3):
			var title := "Room %d" % (room_index + 1)
			var detail := "Locked. Rent to get the key."
			var action := "Rent"
			if player.room_is_rented(room_index):
				detail = "Open for %d more hours." % int(player.room_hours_left(room_index))
				action = "Rented"
			list_box.add_child(_room_row(title, detail, action, room_index))
		var house_detail := "A house on the road. %d coins for %d days." % [int(player.HOUSE_RENT_PRICE), int(player.HOUSE_RENT_DAYS)]
		var house_action := "Rent"
		if player.house_is_rented():
			var days := int(player.house_days_left())
			house_detail = "Yours for %d more %s." % [days, "day" if days == 1 else "days"]
			house_action = "Rented"
		list_box.add_child(_house_row("House", house_detail, house_action))
		return
	for item_id in Items.INN_IDS:
		var item := Items.get_item(item_id)
		var title := "%s    %d coins" % [item.name, int(item.price)]
		list_box.add_child(_goods_row(title, str(item.blurb), item_id))


func _buy(item_id: String) -> void:
	status_label.text = str(player.try_buy(item_id))
	_refresh()


func _buy_meal() -> void:
	status_label.text = str(player.try_buy_inn_meal())
	_refresh()


func _rent(room_index: int) -> void:
	status_label.text = str(player.rent_inn_room(room_index))
	_refresh()


func _rent_house() -> void:
	status_label.text = str(player.rent_house())
	_refresh()


func _build_prompt() -> void:
	hint = Label.new()
	hint.text = "E  Inn"
	hint.position = Vector2(430, 498)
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
	panel.offset_left = -280.0
	panel.offset_top = -300.0
	panel.offset_right = 280.0
	panel.offset_bottom = 300.0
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
	box.offset_left = 22.0
	box.offset_top = 16.0
	box.offset_right = -22.0
	box.offset_bottom = -16.0
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Inn"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	coins_label = Label.new()
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_font_size_override("font_size", 18)
	coins_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.35))
	box.add_child(coins_label)

	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 10)
	bar_tab = _tab("Bar")
	meal_tab = _tab("Meal")
	room_tab = _tab("Room")
	bar_tab.pressed.connect(func() -> void: _show_page("bar"))
	meal_tab.pressed.connect(func() -> void: _show_page("meal"))
	room_tab.pressed.connect(func() -> void: _show_page("room"))
	tabs.add_child(bar_tab)
	tabs.add_child(meal_tab)
	tabs.add_child(room_tab)
	box.add_child(tabs)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 340)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)

	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(list_box)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(status_label)

	var close := _tab("Close")
	close.pressed.connect(func() -> void: _set_choosing(false))
	box.add_child(close)


func _goods_row(title: String, detail: String, item_id: String) -> Panel:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 64)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12.0
	row.offset_top = 6.0
	row.offset_right = -12.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 10)
	slot.add_child(row)

	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name := Label.new()
	name.text = title
	name.add_theme_font_size_override("font_size", 16)
	name.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	words.add_child(name)
	var blurb := Label.new()
	blurb.text = detail
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.add_theme_font_size_override("font_size", 13)
	blurb.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	words.add_child(blurb)
	row.add_child(words)

	var button := _tab("Buy")
	button.custom_minimum_size = Vector2(84, 36)
	var chosen := item_id
	button.pressed.connect(func() -> void: _buy(chosen))
	row.add_child(button)
	return slot


func _meal_row(title: String, detail: String, blocked: bool) -> Panel:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 64)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12.0
	row.offset_top = 6.0
	row.offset_right = -12.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 10)
	slot.add_child(row)

	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name := Label.new()
	name.text = title
	name.add_theme_font_size_override("font_size", 16)
	name.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	words.add_child(name)
	var blurb := Label.new()
	blurb.text = detail
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.add_theme_font_size_override("font_size", 13)
	blurb.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	words.add_child(blurb)
	row.add_child(words)

	var button := _tab("Buy")
	button.custom_minimum_size = Vector2(84, 36)
	button.disabled = blocked
	button.pressed.connect(func() -> void: _buy_meal())
	row.add_child(button)
	return slot


func _duration_text(minutes: int) -> String:
	if minutes >= 60 and minutes % 60 == 0:
		var hours := int(minutes / 60)
		return "%d hour" % hours if hours == 1 else "%d hours" % hours
	if minutes >= 60:
		return "%d hours %d min" % [int(minutes / 60), minutes % 60]
	return "%d min" % minutes


func _room_row(title: String, detail: String, action_name: String, room_index: int) -> Panel:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 64)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12.0
	row.offset_top = 6.0
	row.offset_right = -12.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 10)
	slot.add_child(row)

	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name := Label.new()
	name.text = title
	name.add_theme_font_size_override("font_size", 16)
	name.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	words.add_child(name)
	var blurb := Label.new()
	blurb.text = detail
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.add_theme_font_size_override("font_size", 13)
	blurb.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	words.add_child(blurb)
	row.add_child(words)

	var button := _tab(action_name)
	button.custom_minimum_size = Vector2(84, 36)
	button.disabled = action_name != "Rent"
	if action_name == "Rent":
		var chosen := room_index
		button.pressed.connect(func() -> void: _rent(chosen))
	row.add_child(button)
	return slot


func _house_row(title: String, detail: String, action_name: String) -> Panel:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(0, 64)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.15, 0.18)
	style.border_color = Color(0.45, 0.4, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	slot.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12.0
	row.offset_top = 6.0
	row.offset_right = -12.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 10)
	slot.add_child(row)

	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name := Label.new()
	name.text = title
	name.add_theme_font_size_override("font_size", 16)
	name.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	words.add_child(name)
	var blurb := Label.new()
	blurb.text = detail
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.add_theme_font_size_override("font_size", 13)
	blurb.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	words.add_child(blurb)
	row.add_child(words)

	var button := _tab(action_name)
	button.custom_minimum_size = Vector2(84, 36)
	button.disabled = action_name != "Rent"
	if action_name == "Rent":
		button.pressed.connect(func() -> void: _rent_house())
	row.add_child(button)
	return slot


func _note(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(0.72, 0.72, 0.76))
	return label


func _tab(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(110, 36)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
	_style_tab(button, false)
	return button


func _style_tab(button: Button, selected: bool) -> void:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(8)
	style.set_border_width_all(2)
	if selected:
		style.bg_color = Color(0.24, 0.19, 0.1)
		style.border_color = Color(0.85, 0.72, 0.38)
	else:
		style.bg_color = Color(0.16, 0.15, 0.13)
		style.border_color = Color(0.45, 0.4, 0.28)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
