extends CanvasLayer

var shade: ColorRect
var label: Label
var coins_label: Label
var player: Node


func _ready() -> void:
	layer = 9
	player = get_parent().get_node("Player")
	shade = ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	label = Label.new()
	label.position = Vector2(1500, 16)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(0.96, 0.93, 0.82))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(label)
	coins_label = Label.new()
	coins_label.position = Vector2(1500, 44)
	coins_label.add_theme_font_size_override("font_size", 22)
	coins_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.35))
	coins_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	coins_label.add_theme_constant_override("shadow_offset_x", 1)
	coins_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(coins_label)


func _process(_delta: float) -> void:
	if player == null:
		return
	label.text = player.clock_text()
	coins_label.text = "%d coins" % int(player.coins)
	shade.color = player.sky_tint()
