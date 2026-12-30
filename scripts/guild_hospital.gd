extends Area2D

const DeathRules = preload("res://scripts/death_rules.gd")
const Rescuers = preload("res://scripts/rescuers.gd")
const Save = preload("res://scripts/save_game.gd")

@export var bed_position := Vector2.ZERO

var choosing := false
var player: Node
var prompt: CanvasLayer
var enemy_label: Label
var bed_label: Label
var treatment_label: Label
var rescue_label: Label
var total_label: Label
var paid_label: Label
var continue_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = get_parent().get_node("Player")
	_build_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if not choosing or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.keycode == KEY_ESCAPE or key.keycode == KEY_ENTER or key.keycode == KEY_SPACE:
		_close_bill()
		get_viewport().set_input_as_handled()


func wake_from_death(enemy_name: String) -> void:
	if player == null:
		player = get_parent().get_node("Player")
	var wake_at: Vector2 = bed_position
	if wake_at == Vector2.ZERO:
		wake_at = global_position
	player.global_position = wake_at
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
	player.advance_minutes(int(DeathRules.WAKE_HOURS) * 60)
	player.energy = player.ENERGY_MAX
	player.health = maxi(1, int(round(float(player.max_health()) * float(DeathRules.WAKE_HEALTH_PERCENT))))
	player.rescuer = Rescuers.random_id()

	var total := int(DeathRules.BILL_TOTAL)
	var paid := mini(int(player.coins), total)
	player.coins -= paid
	var added := total - paid
	player.debt = mini(int(player.debt) + added, int(DeathRules.DEBT_CAP))

	if int(Save.active_slot) > 0:
		Save.save_player(player, int(Save.active_slot))

	_show_bill(enemy_name, paid, added)


func _show_bill(enemy_name: String, paid: int, added: int) -> void:
	enemy_label.text = "Defeated by: %s" % enemy_name
	bed_label.text = "Bed ............ %d coins" % int(DeathRules.BILL_BED)
	treatment_label.text = "Treatment ............ %d coins" % int(DeathRules.BILL_TREATMENT)
	rescue_label.text = "Rescue reward (%s) ............ %d coins" % [Rescuers.display_name(str(player.rescuer)), int(DeathRules.BILL_RESCUE_REWARD)]
	total_label.text = "Total ............ %d coins" % int(DeathRules.BILL_TOTAL)
	paid_label.text = "Paid now: %d coins\nAdded to guild debt: %d coins\nGuild debt: %d coins" % [paid, added, int(player.debt)]
	choosing = true
	prompt.visible = true
	player.in_combat = true
	get_tree().paused = true


func _close_bill() -> void:
	choosing = false
	prompt.visible = false
	player.in_combat = false
	get_tree().paused = false


func _build_prompt() -> void:
	prompt = CanvasLayer.new()
	prompt.layer = 35
	prompt.process_mode = Node.PROCESS_MODE_ALWAYS
	prompt.visible = false
	add_child(prompt)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	prompt.add_child(dim)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -330.0
	panel.offset_top = -260.0
	panel.offset_right = 330.0
	panel.offset_bottom = 260.0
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
	box.offset_left = 26.0
	box.offset_top = 14.0
	box.offset_right = -26.0
	box.offset_bottom = -14.0
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Guild Hospital"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	var nurse := Label.new()
	nurse.text = "The nurse hands you a bill."
	nurse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nurse.add_theme_font_size_override("font_size", 15)
	nurse.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(nurse)

	enemy_label = _bill_label(18, Color(0.93, 0.78, 0.35))
	box.add_child(enemy_label)
	bed_label = _bill_label(18, Color(0.90, 0.90, 0.92))
	box.add_child(bed_label)
	treatment_label = _bill_label(18, Color(0.90, 0.90, 0.92))
	box.add_child(treatment_label)
	rescue_label = _bill_label(18, Color(0.90, 0.90, 0.92))
	box.add_child(rescue_label)
	total_label = _bill_label(20, Color(0.96, 0.88, 0.58))
	box.add_child(total_label)
	paid_label = _bill_label(15, Color(0.78, 0.78, 0.82))
	box.add_child(paid_label)

	continue_button = Button.new()
	continue_button.text = "Continue"
	continue_button.focus_mode = Control.FOCUS_NONE
	continue_button.custom_minimum_size = Vector2(0, 44)
	continue_button.add_theme_font_size_override("font_size", 18)
	continue_button.pressed.connect(_close_bill)
	box.add_child(continue_button)


func _bill_label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
