extends Area2D

var player_near := false
var choosing := false
var player: Node
var prompt: CanvasLayer
var hint: Label
var body_label: Label
var accept_button: Button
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
	for other_name in ["Bed", "Shop", "Inn", "DungeonVendor", "Guild"]:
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
		status_label.text = ""
		_refresh()


func _refresh() -> void:
	var state := str(player.quest_state("relic"))
	if state == "none":
		body_label.text = "I'm Seraphine, the guild's recouter. Long ago a Sealed Relic was lost in the first dungeon level — it still sleeps in its chest. Wake it and bring it to me, and the guild will pay 120 coins. Will you take it?"
		accept_button.text = "Accept"
		accept_button.disabled = false
	elif state == "accepted":
		body_label.text = "The chest in the first dungeon level holds the Sealed Relic. Bring it to me and the guild pays its thanks. One relic, one time — don't waste it."
		accept_button.text = "Already accepted"
		accept_button.disabled = true
	else:
		body_label.text = "The relic is home and the guild is at peace. You've earned it."
		accept_button.text = "Quest complete"
		accept_button.disabled = true


func _accept() -> void:
	status_label.text = str(player.accept_relic_quest())
	_refresh()


func _build_prompt() -> void:
	hint = Label.new()
	hint.text = "E  Seraphine"
	hint.position = Vector2(862, 246)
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
	panel.offset_left = -250.0
	panel.offset_top = -220.0
	panel.offset_right = 250.0
	panel.offset_bottom = 220.0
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
	title.text = "Seraphine"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	body_label = Label.new()
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 16)
	body_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.88))
	box.add_child(body_label)

	accept_button = Button.new()
	accept_button.focus_mode = Control.FOCUS_NONE
	accept_button.custom_minimum_size = Vector2(0, 42)
	accept_button.add_theme_font_size_override("font_size", 18)
	accept_button.pressed.connect(_accept)
	box.add_child(accept_button)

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