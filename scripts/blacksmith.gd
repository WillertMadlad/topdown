extends Area2D

const Items = preload("res://scripts/items.gd")

var player_near := false
var choosing := false
var craft_page := "recipes"
var player: Node
var prompt: CanvasLayer
var hint: Label
var coins_label: Label
var status_label: Label
var list_box: VBoxContainer
var recipes_tab: Button
var cancel_button: Button
var mining_minigame: CanvasLayer
var smithing_minigame: CanvasLayer
var pending_recipe_id: String
var pending_ore_qualities: Array
var pending_materials: Dictionary


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = get_parent().get_node("Player")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	mining_minigame = preload("res://scripts/mining_minigame.gd").instantiate()
	smithing_minigame = preload("res://scripts/smithing_minigame.gd").instantiate()
	add_child(mining_minigame)
	add_child(smithing_minigame)
	mining_minigame.finished.connect(_on_mining_finished)
	smithing_minigame.finished.connect(_on_smithing_finished)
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
	if bed != null and bed.choosing:
		return true
	var inn := get_parent().get_node_or_null("Inn")
	if inn != null and inn.choosing:
		return true
	var guild := get_parent().get_node_or_null("Guild")
	if guild != null and guild.choosing:
		return true
	var vendor := get_parent().get_node_or_null("DungeonVendor")
	if vendor != null and vendor.choosing:
		return true
	var shop := get_parent().get_node_or_null("Shop")
	if shop != null and shop.choosing:
		return true
	return false


func _set_choosing(show_choices: bool) -> void:
	choosing = show_choices
	prompt.visible = show_choices
	hint.visible = player_near and not show_choices
	player.in_combat = show_choices
	get_tree().paused = show_choices
	if show_choices:
		craft_page = "recipes"
		_refresh()


func _refresh() -> void:
	coins_label.text = "%d coins" % int(player.coins)
	for child in list_box.get_children():
		child.free()

	var rows: Array = Items.stack_bag(player.bag)
	var material_counts := {}
	for row in rows:
		material_counts[str(row.id)] = int(row.count)

	for recipe_id in Items.RECIPES.keys():
		var recipe := Items.RECIPES[recipe_id]
		var result_item := Items.get_item(str(recipe.result))
		var base_item := Items.get_item(str(recipe.base_item))
		var can_craft := true
		var missing_text := ""

		for mat_id in recipe.materials.keys():
			var needed := int(recipe.materials[mat_id])
			var have := material_counts.get(mat_id, 0)
			if have < needed:
				can_craft = false
				var mat_item := Items.get_item(mat_id)
				missing_text = "Need %s x%d (have %d)" % [mat_item.get("name", mat_id), needed, have]
				break

		if int(player.coins) < int(recipe.cost):
			can_craft = false
			missing_text = "Need %d coins" % int(recipe.cost)

		var base_in_bag := Items.item_count(player.bag, str(recipe.base_item))
		var base_equipped := Items.is_equipped(player.equipped, str(recipe.base_item))
		if base_in_bag <= 0:
			can_craft = false
			missing_text = "Need %s" % base_item.get("name", str(recipe.base_item))

		var title := "%s    %d coins" % [result_item.get("name", str(recipe.result)), int(recipe.cost)]
		var detail := "From %s + " % base_item.get("name", str(recipe.base_item))
		var mats: Array[String] = []
		for mat_id in recipe.materials.keys():
			var mat_item := Items.get_item(mat_id)
			mats.append("%s x%d" % [mat_item.get("name", mat_id), int(recipe.materials[mat_id])])
		detail += ", ".join(mats)
		if not can_craft:
			detail = "%s  [%s]" % [detail, missing_text]

		list_box.add_child(_recipe_row(title, detail, can_craft, recipe_id))


func _recipe_row(title: String, detail: String, can_craft: bool, recipe_id: String) -> Panel:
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

	var button := _tab(can_craft ? "Craft" : "Missing")
	button.custom_minimum_size = Vector2(84, 36)
	button.disabled = not can_craft
	var chosen := recipe_id
	button.pressed.connect(func() -> void: _start_craft(chosen))
	row.add_child(button)
	return slot


func _start_craft(recipe_id: String) -> void:
	var recipe := Items.RECIPES[recipe_id]
	pending_recipe_id = recipe_id
	pending_materials = recipe.materials.duplicate()

	var uses_ore := false
	for mat_id in pending_materials.keys():
		if mat_id == "iron_ore":
			uses_ore = true
			break

	if uses_ore:
		pending_ore_qualities = []
		var ore_needed := int(pending_materials["iron_ore"])
		var taken_ore := Items.take_oldest_from_bag(player.bag, "iron_ore", ore_needed)
		if taken_ore.size() < ore_needed:
			status_label.text = "Not enough iron ore (internal error)."
			_refresh()
			return
		for ore_str in taken_ore:
			pending_ore_qualities.append(Items.quality(str(ore_str)))

		var ore_minigame := mining_minigame
		ore_minigame.start(Vector2.ZERO, "iron_ore", int(player.mining_level))
	else:
		pending_ore_qualities = []
		_start_smithing()
	_refresh()


func _on_mining_finished(score: int) -> void:
	if score < 0:
		for ore_qual in pending_ore_qualities:
			player.bag.append(Items.make_item_string("iron_ore", ore_qual))
		pending_ore_qualities = []
		_refresh()
		return

	var avg_ore_quality := 0
	if pending_ore_qualities.size() > 0:
		var sum := 0
		for q in pending_ore_qualities:
			sum += q
		avg_ore_quality = int(round(float(sum) / float(pending_ore_qualities.size())))
	else:
		avg_ore_quality = 50

	var mining_skill_score := min(int(player.mining_level) * 5, 100)
	var final_ore_quality := int(round(0.7 * score + 0.3 * mining_skill_score))
	final_ore_quality = clampi(final_ore_quality, 0, 100)

	var ore_minigame := mining_minigame
	var ore_result := final_ore_quality
	status_label.text = "Ore ready. Starting smithing..."

	var mining_exp_gain := maxi(1, int(round(float(score) * 0.5)))
	var levels_gained := player.gain_mining_experience(mining_exp_gain)
	if levels_gained > 0:
		status_label.text += " Mining level up to %d!" % player.mining_level

	await get_tree().create_timer(1.0).timeout
	_start_smithing(final_ore_quality)


func _start_smithing(avg_ore_quality: int = 50) -> void:
	var smithing_game := smithing_minigame
	smithing_game.start(int(player.blacksmith_level), avg_ore_quality)


func _on_smithing_finished(score: int) -> void:
	if score < 0:
		for ore_qual in pending_ore_qualities:
			player.bag.append(Items.make_item_string("iron_ore", ore_qual))
		pending_ore_qualities = []
		_refresh()
		return

	var recipe := Items.RECIPES[pending_recipe_id]

	var uses_ore := false
	for mat_id in pending_materials.keys():
		if mat_id == "iron_ore":
			uses_ore = true
			break

	var final_quality := 50
	if uses_ore:
		var avg_ore_quality := 0
		if pending_ore_qualities.size() > 0:
			var sum := 0
			for q in pending_ore_qualities:
				sum += q
			avg_ore_quality = int(round(float(sum) / float(pending_ore_qualities.size())))
		else:
			avg_ore_quality = 50

		var blacksmith_skill_score := min(int(player.blacksmith_level) * 5, 100)
		final_quality = int(round(0.4 * score + 0.35 * avg_ore_quality + 0.25 * blacksmith_skill_score))
		final_quality = clampi(final_quality, 0, 100)
	else:
		var blacksmith_skill_score := min(int(player.blacksmith_level) * 5, 100)
		final_quality = int(round(0.4 * score + 0.35 * 50 + 0.25 * blacksmith_skill_score))
		final_quality = clampi(final_quality, 0, 100)

	for mat_id in pending_materials.keys():
		var needed := int(pending_materials[mat_id])
		if mat_id == "iron_ore":
			continue
		Items.take_from_bag(player.bag, mat_id, needed)

	Items.take_from_bag(player.bag, str(recipe.base_item), 1)

	player.coins -= int(recipe.cost)

	player.advance_minutes(120)

	var result_item_string := Items.make_item_string(str(recipe.result), final_quality)
	player.bag.append(result_item_string)

	var smithing_exp_gain := maxi(1, int(round(float(score) * 0.5)))
	var levels_gained := player.gain_blacksmith_experience(smithing_exp_gain)
	if levels_gained > 0:
		status_label.text = "Crafted %s! Smithing level up to %d!" % [Items.display_name(result_item_string), player.blacksmith_level]
	else:
		status_label.text = "Crafted %s!" % Items.display_name(result_item_string)

	pending_recipe_id = ""
	pending_materials = {}
	pending_ore_qualities = []
	_refresh()


func _build_prompt() -> void:
	hint = Label.new()
	hint.text = "E  Blacksmith"
	hint.position = Vector2(108, 492)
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
	panel.offset_left = -320.0
	panel.offset_top = -360.0
	panel.offset_right = 320.0
	panel.offset_bottom = 360.0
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
	title.text = "Blacksmith"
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
	recipes_tab = _tab("Recipes")
	recipes_tab.disabled = true
	tabs.add_child(recipes_tab)
	box.add_child(tabs)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 480)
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

	cancel_button = _tab("Close")
	cancel_button.pressed.connect(func() -> void: _set_choosing(false))
	box.add_child(cancel_button)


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