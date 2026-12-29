extends CanvasLayer

const MIN_STRIKES := 5
const STAGE_CENTER := Vector2(90, 90)
const RING_MIN_RADIUS := 18.0
const RING_MAX_RADIUS := 86.0

signal finished(score: int)

var player: Node
var strikes_done := 0
var total_score := 0
var last_strike_score := 0
var waiting_for_strike := false
var ring_progress := 0.0
var ring_speed := 1.0
var ring_direction := 1
var target_zone_start := 0.0
var target_zone_end := 0.0
var blacksmith_level := 1

var screen: ColorRect
var stage: Control
var anvil: Panel
var ring: Panel
var target_zone: Panel
var prompt: Label
var score_label: Label
var strikes_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	player = _find_player()
	_build()
	screen.visible = false


func _find_player() -> Node:
	var node: Node = get_parent()
	while node != null:
		var found := node.get_node_or_null("Player")
		if found != null:
			return found
		node = node.get_parent()
	return null


func _build() -> void:
	screen = ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.color = Color(0, 0, 0, 0.6)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(screen)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -300.0
	panel.offset_top = -200.0
	panel.offset_right = 300.0
	panel.offset_bottom = 200.0
	panel.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.11, 0.14, 0.98)
	style.border_color = Color(0.85, 0.72, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	screen.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 20.0
	box.offset_top = 12.0
	box.offset_right = -20.0
	box.offset_bottom = -12.0
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Blacksmithing"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	prompt = Label.new()
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 16)
	prompt.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(prompt)

	strikes_label = Label.new()
	strikes_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	strikes_label.add_theme_font_size_override("font_size", 16)
	strikes_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.35))
	box.add_child(strikes_label)

	score_label = Label.new()
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 18)
	score_label.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(score_label)

	stage = Control.new()
	stage.custom_minimum_size = Vector2(180, 180)
	stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(stage)

	anvil = Panel.new()
	anvil.position = Vector2(50, 65)
	anvil.size = Vector2(80, 50)
	var anvil_style := StyleBoxFlat.new()
	anvil_style.bg_color = Color(0.35, 0.35, 0.38)
	anvil_style.border_color = Color(0.25, 0.25, 0.28)
	anvil_style.set_border_width_all(3)
	anvil_style.set_corner_radius_all(4)
	anvil.add_theme_stylebox_override("panel", anvil_style)
	stage.add_child(anvil)

	ring = Panel.new()
	var ring_style := StyleBoxFlat.new()
	ring_style.bg_color = Color(0, 0, 0, 0)
	ring_style.border_color = Color(0.96, 0.88, 0.58)
	ring_style.set_border_width_all(4)
	ring_style.set_corner_radius_all(100)
	ring.add_theme_stylebox_override("panel", ring_style)
	stage.add_child(ring)

	target_zone = Panel.new()
	var target_style := StyleBoxFlat.new()
	target_style.bg_color = Color(0.93, 0.78, 0.35, 0.22)
	target_style.border_color = Color(0.93, 0.78, 0.35, 0.9)
	target_style.set_border_width_all(3)
	target_style.set_corner_radius_all(100)
	target_zone.add_theme_stylebox_override("panel", target_style)
	target_zone.visible = false
	stage.add_child(target_zone)

	var hint := Label.new()
	hint.text = "Space: Strike    Esc: Cancel (before first strike)"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
	box.add_child(hint)


func start(blacksmith_lvl: int) -> void:
	blacksmith_level = blacksmith_lvl
	strikes_done = 0
	total_score = 0
	last_strike_score = 0
	waiting_for_strike = true
	ring_progress = 0.0
	ring_direction = 1
	ring_speed = 0.8 + randf_range(-0.15, 0.15)

	var base_window := 0.18
	var skill_bonus := minf(float(blacksmith_level) * 0.04, 0.25)
	var window_size := clampf(base_window + skill_bonus, 0.1, 0.4)

	target_zone_start = randf_range(window_size * 0.5, 1.0 - window_size * 0.5) - window_size * 0.5
	target_zone_end = target_zone_start + window_size

	if player == null:
		player = _find_player()
	screen.visible = true
	get_tree().paused = true
	if player != null:
		player.in_combat = true
	_refresh_ui()
	_setup_target_zone()
	_update_ring()


func _ring_half(progress: float) -> float:
	return RING_MIN_RADIUS + (RING_MAX_RADIUS - RING_MIN_RADIUS) * (1.0 - progress)


func _update_ring() -> void:
	var half := _ring_half(ring_progress)
	ring.position = STAGE_CENTER - Vector2(half, half)
	ring.size = Vector2(half * 2.0, half * 2.0)


func _setup_target_zone() -> void:
	var mid := (target_zone_start + target_zone_end) * 0.5
	var half := _ring_half(mid)
	target_zone.position = STAGE_CENTER - Vector2(half, half)
	target_zone.size = Vector2(half * 2.0, half * 2.0)
	target_zone.visible = true


func _process(_delta: float) -> void:
	if not screen.visible or not waiting_for_strike:
		return

	ring_progress += ring_direction * ring_speed * _delta
	if ring_progress >= 1.0:
		ring_progress = 1.0
		ring_direction = -1
	elif ring_progress <= 0.0:
		ring_progress = 0.0
		ring_direction = 1
	_update_ring()


func _unhandled_input(event: InputEvent) -> void:
	if not screen.visible:
		return
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return

	if key.keycode == KEY_ESCAPE:
		if strikes_done == 0:
			_cancel()
		get_viewport().set_input_as_handled()
		return

	if key.keycode == KEY_SPACE and waiting_for_strike:
		_do_strike()
		get_viewport().set_input_as_handled()


func _do_strike() -> void:
	waiting_for_strike = false
	strikes_done += 1

	var in_zone := ring_progress >= target_zone_start and ring_progress <= target_zone_end

	var strike_score := 0
	if in_zone:
		var zone_center := (target_zone_start + target_zone_end) * 0.5
		var dist_from_center := absf(ring_progress - zone_center)
		var max_dist := (target_zone_end - target_zone_start) * 0.5
		var accuracy := 1.0
		if max_dist > 0.0:
			accuracy = 1.0 - (dist_from_center / max_dist)
		strike_score = int(round(accuracy * 100.0))
	else:
		strike_score = 0

	last_strike_score = strike_score
	total_score += strike_score
	_refresh_ui()

	if strikes_done >= MIN_STRIKES:
		await get_tree().create_timer(0.8).timeout
		_finish()
	else:
		await get_tree().create_timer(0.5).timeout
		ring_progress = 0.0
		ring_direction = 1
		ring_speed = 0.8 + randf_range(-0.15, 0.15)
		var base_window := 0.18
		var skill_bonus := minf(float(blacksmith_level) * 0.04, 0.25)
		var window_size := clampf(base_window + skill_bonus, 0.1, 0.4)
		target_zone_start = randf_range(window_size * 0.5, 1.0 - window_size * 0.5) - window_size * 0.5
		target_zone_end = target_zone_start + window_size
		_setup_target_zone()
		waiting_for_strike = true
		_refresh_ui()


func _refresh_ui() -> void:
	strikes_label.text = "Strike %d / %d" % [strikes_done + 1, MIN_STRIKES] if strikes_done < MIN_STRIKES else "Complete"
	score_label.text = "Total Score: %d" % total_score
	if waiting_for_strike:
		prompt.text = "Press Space when the ring closes on the yellow target"
	else:
		prompt.text = "Strike scored: %d" % last_strike_score


func _finish() -> void:
	var avg_score := 0
	if MIN_STRIKES > 0:
		avg_score = int(round(float(total_score) / float(MIN_STRIKES)))
	screen.visible = false
	get_tree().paused = false
	if player != null:
		player.in_combat = false
	finished.emit(avg_score)


func _cancel() -> void:
	screen.visible = false
	get_tree().paused = false
	if player != null:
		player.in_combat = false
	finished.emit(-1)
