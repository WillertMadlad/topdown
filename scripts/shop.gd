extends Area2D

const Items = preload("res://scripts/items.gd")

var player_near := false
var choosing := false
var shop_page := "buy"
var player: Node
var prompt: CanvasLayer
var hint: Label
var coins_label: Label
var status_label: Label
var list_box: VBoxContainer
var buy_tab: Button
var sell_tab: Button
var hunt_tab: Button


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
	var bed := get_parent().get_node_or_null("Bed")
	return bed != null and bed.choosing


func _set_choosing(show_choices: bool) -> void:
	choosing = show_choices
	prompt.visible = show_choices
	hint.visible = player_near and not show_choices
	player.in_combat = show_choices
	get_tree().paused = show_choices
	if show_choices:
		shop_page = "buy"
		_refresh_goods()


func _show_page(page: String) -> void:
	shop_page = page
	_refresh_goods()


func _refresh_goods() -> void:
	coins_label.text = "%d coins" % int(player.coins)
	_style_tab(buy_tab, shop_page == "buy")
	_style_tab(sell_tab, shop_page == "sell")
	_style_tab(hunt_tab, shop_page == "hunt")
	for child in list_box.get_children():
		child.free()
	if shop_page == "hunt":
		_show_hunt()
		return
	if shop_page == "sell":
		var rows: Array = Items.stack_bag(player.bag)
		if rows.is_empty():
			list_box.add_child(_note("Your bag is empty."))
			return
		for row in rows:
			var item_id := str(row.id)
			var item := Items.get_item(item_id)
			var count := int(row.count)
			var title := "%s  x%d" % [item.get("name", item_id), count]
			var detail := "Sell for %d coins. %s" % [Items.sell_price(item_id), item.get("blurb", "")]
			list_box.add_child(_goods_row(title, detail, "Sell", item_id))
		return
	for item_id in Items.SHOP_IDS:
		var item := Items.get_item(item_id)
		var title := "%s    %d coins" % [item.name, int(item.price)]
		list_box.add_child(_goods_row(title, str(item.blurb), "Buy", item_id))


func _show_hunt() -> void:
	var ears := int(player.item_count("goblin_ear"))
	list_box.add_child(_note("Goblin Hunt"))
	list_box.add_child(_note("Goblins drop ears. Turn in 3 ears for 80 coins."))
	list_box.add_child(_note("Goblin ears: %d" % ears))
	var claim := _tab("Complete")
	claim.pressed.connect(_claim_hunt)
	list_box.add_child(claim)


func _claim_hunt() -> void:
	status_label.text = str(player.claim_hunt())
	_refresh_goods()


func _buy(item_id: String) -> void:
	var result: String = player.try_buy(item_id)
	status_label.text = result
	_refresh_goods()


func _sell(item_id: String) -> void:
	var result: String = player.try_sell(item_id)
	status_label.text = result
	_refresh_goods()


func _build_prompt() -> void:
	hint = Label.new()
	hint.text = "E  Shop"
	hint.position = Vector2(70, 392)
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
	panel.offset_top = -340.0
	panel.offset_right = 280.0
	panel.offset_bottom = 340.0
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
	title.text = "Shop"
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
	buy_tab = _tab("Buy")
	sell_tab = _tab("Sell")
	hunt_tab = _tab("Hunt")
	buy_tab.pressed.connect(func() -> void: _show_page("buy"))
	sell_tab.pressed.connect(func() -> void: _show_page("sell"))
	hunt_tab.pressed.connect(func() -> void: _show_page("hunt"))
	tabs.add_child(buy_tab)
	tabs.add_child(sell_tab)
	tabs.add_child(hunt_tab)
	box.add_child(tabs)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 430)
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


func _goods_row(title: String, detail: String, action_name: String, item_id: String) -> Panel:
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
	var chosen := item_id
	if action_name == "Sell":
		button.pressed.connect(func() -> void: _sell(chosen))
	else:
		button.pressed.connect(func() -> void: _buy(chosen))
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
	button.custom_minimum_size = Vector2(140, 36)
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
