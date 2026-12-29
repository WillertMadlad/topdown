extends CanvasLayer

const MIN_STRIKES := 3

signal finished(score: int)

var player: Node
var rock_position: Vector2
var rock_name: String
var strikes_done := 0
var total_score := 0
var waiting_for_strike := false
var marker_pos := 0.0
var marker_dir := 1.0
var zone_center := 0.5
var zone_width := 0.2
var mining_level := 1

var screen: ColorRect
var bar_bg: Control
var marker: Control
var zone_left: Control
var zone_right: Control
var prompt: Label
var score_label: Label
var strikes_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	player = get_parent().get_node("Player")
	_build()


func _build() -> void:
	screen = ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.color = Color(0, 0, 0, 0.6)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(screen)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280.0
	panel.offset_top = -160.0
	panel.offset_right = 280.0
	panel.offset_bottom = 160.0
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
	box.offset_top = 16.0
	box.offset_right = -20.0
	box.offset_bottom = -16.0
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Mining"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(title)

	prompt = Label.new()
	prompt.text = "Press Space when the marker is in the yellow zone"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 16)
	prompt.add_theme_color_override("font_color", Color(0.78, 0.78, 0.82))
	box.add_child(prompt)

	strikes_label = Label.new()
	strikes_label.text = "Strike 1 / %d" % MIN_STRIKES
	strikes_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	strikes_label.add_theme_font_size_override("font_size", 16)
	strikes_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.35))
	box.add_child(strikes_label)

	score_label = Label.new()
	score_label.text = "Total Score: 0"
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 18)
	score_label.add_theme_color_override("font_color", Color(0.96, 0.88, 0.58))
	box.add_child(score_label)

	var bar_container := Control.new()
	bar_container.custom_minimum_size = Vector2(400, 40)
	bar_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(bar_container)

	bar_bg = Control.new()
	bar_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_bg.offset_left = 20.0
	bar_bg.offset_top = 10.0
	bar_bg.offset_right = -20.0
	bar_bg.offset_bottom = -10.0
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.18, 0.18, 0.22)
	bg_style.set_corner_radius_all(8)
	bar_bg.add_theme_stylebox_override("panel", bg_style)
	bar_container.add_child(bar_bg)

	zone_left = Control.new()
	zone_left.set_anchors_preset(Control.PRESET_FULL_RECT)
	var zone_style := StyleBoxFlat.new()
	zone_style.bg_color = Color(0.93, 0.78, 0.35, 0.5)
	zone_style.set_corner_radius_all(8)
	zone_left.add_theme_stylebox_override("panel", zone_style)
	bar_container.add_child(zone_left)

	zone_right = Control.new()
	zone_right.set_anchors_preset(Control.PRESET_FULL_RECT)
	zone_right.add_theme_stylebox_override("panel", zone_style)
	bar_container.add_child(zone_right)

	marker = Control.new()
	marker.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	marker.anchor_left = 0.5
	marker.anchor_right = 0.5
	marker.anchor_top = 0.0
	marker.anchor_bottom = 1.0
	marker.offset_left = -2.0
	marker.offset_right = 2.0
	marker.offset_top = 0.0
	marker.offset_bottom = 0.0
	var marker_style := StyleBoxFlat.new()
	marker_style.bg_color = Color(0.96, 0.96, 0.96)
	marker.add_theme_stylebox_override("panel", marker_style)
	bar_container.add_child(marker)

	var hint := Label.new()
	hint.text = "Space: Strike    Esc: Cancel (before first strike)"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.68, 0.68, 0.72))
	box.add_child(hint)


func start(rock_pos: Vector2, rock_name_str: String, mining_lvl: int) -> void:
	rock_position = rock_pos
	rock_name = rock_name_str
	mining_level = mining_lvl
	strikes_done = 0
	total_score = 0
	waiting_for_strike = true
	marker_pos = 0.0
	marker_dir = 1.0

	var q := preload("res://scripts/items.gd").QUALITY_BONUS_TABLE
	var base_width := 0.2
	var skill_bonus := min(float(mining_level) * 0.05, 0.3)
	zone_width = base_width + skill_bonus
	zone_width = clampf(zone_width, 0.1, 0.5)
	zone_center = randf_range(zone_width * 0.5, 1.0 - zone_width * 0.5)

	screen.visible = true
	get_tree().paused = true
	player.in_combat = true
	_refresh_ui()


func _process(_delta: float) -> void:
	if not screen.visible or not waiting_for_strike:
		return

	var speed := 1.8
	marker_pos += marker_dir * speed * _delta
	if marker_pos >= 1.0:
		marker_pos = 1.0
		marker_dir = -1.0
	elif marker_pos <= 0.0:
		marker_pos = 0.0
		marker_dir = 1.0

	var bar_width := bar_bg.size.x
	marker.offset_left = -2.0 + int(bar_width * marker_pos)
	marker.offset_right = 2.0 + int(bar_width * marker_pos)

	var zone_left_edge := zone_center - zone_width * 0.5
	var zone_right_edge := zone_center + zone_width * 0.5
	zone_left.offset_right = int(bar_width * zone_left_edge)
	zone_right.offset_left = int(bar_width * zone_right_edge)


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

	var zone_left_edge := zone_center - zone_width * 0.5
	var zone_right_edge := zone_center + zone_width * 0.5
	var in_zone := marker_pos >= zone_left_edge and marker_pos <= zone_right_edge

	var strike_score := 0
	if in_zone:
		var dist_from_center := abs(marker_pos - zone_center)
		var max_dist := zone_width * 0.5
		var accuracy := 1.0 - (dist_from_center / max_dist)
		strike_score = int(round(accuracy * 100.0))
	else:
		strike_score = 0

	total_score += strike_score
	_refresh_ui()

	if strikes_done >= MIN_STRIKES:
		await get_tree().create_timer(0.8).timeout
		_finish()
	else:
		await get_tree().create_timer(0.5).timeout
		marker_pos = 0.0
		marker_dir = 1.0
		zone_center = randf_range(zone_width * 0.5, 1.0 - zone_width * 0.5)
		waiting_for_strike = true
		_refresh_ui()


func _refresh_ui() -> void:
	strikes_label.text = "Strike %d / %d" % [strikes_done + 1, MIN_STRIKES] if strikes_done < MIN_STRIKES else "Complete"
	score_label.text = "Total Score: %d" % total_score
	if waiting_for_strike:
		prompt.text = "Press Space when the marker is in the yellow zone"
	else:
		prompt.text = "Strike scored: %d" % (total_score - (total_score - (strikes_done > 0 ? 0 : 0))) # placeholder


func _finish() -> void:
	var avg_score := 0
	if MIN_STRIKES > 0:
		avg_score = int(round(float(total_score) / float(MIN_STRIKES)))
	screen.visible = false
	get_tree().paused = false
	player.in_combat = false
	finished.emit(avg_score)


func _cancel() -> void:
	screen.visible = false
	get_tree().paused = false
	player.in_combat = false
	finished.emit(-1)