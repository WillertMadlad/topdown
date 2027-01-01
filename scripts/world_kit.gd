extends RefCounted
## Shared world-building primitives: geometry/colour constants, drawing helpers
## and prop spawners used by every world_*.gd module. Stateless. `w` is always the
## world root node (Main).

const MAP_SIZE := Vector2(2816, 5600)
const BASEMENT_ONE_ORIGIN := Vector2(-930, 3120)
const BASEMENT_ONE_ROWS := 20
const BASEMENT_TWO_ORIGIN := Vector2(-930, 4700)
const BASEMENT_TWO_ROWS := 10
const WEST_EDGE := -1216.0
const NORTH_EDGE := -256.0
const SOUTH_EDGE := 896.0
const PLAY_WEST := -960.0
const PLAY_EAST := 2560.0
const PLAY_SOUTH := 640.0
const WALL_THICKNESS := 32.0
const MAZE_ORIGIN := Vector2(-930, -176)
const MAZE_CELL := 44.0
const MAZE_WALL := 24.0
const MAZE_SIZE := 10.0 * MAZE_CELL + 11.0 * MAZE_WALL
const ROAD_COLOR := Color(0.62, 0.54, 0.36)
const ROAD_EDGE := Color(0.42, 0.36, 0.26)
const HOUSE_WALL := Color(0.46, 0.40, 0.56)
const HOUSE_TRIM := Color(0.30, 0.24, 0.36)
const HOUSE_FLOOR := Color(0.54, 0.37, 0.26)
const HOUSE_DOOR := Color(0.36, 0.22, 0.14)
const PLANK_LINE := Color(0.38, 0.24, 0.16)
const RUG := Color(0.62, 0.20, 0.22)
const RUG_EDGE := Color(0.28, 0.36, 0.62)

static func add_patch(w: Node2D, area: Rect2, color: Color) -> void:
	var patch := Polygon2D.new()
	patch.color = color
	patch.polygon = PackedVector2Array([
		area.position,
		area.position + Vector2(area.size.x, 0),
		area.position + area.size,
		area.position + Vector2(0, area.size.y),
	])
	w.add_child(patch)

static func add_block(w: Node2D, area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size * 0.5
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	shape_node.shape = shape
	body.add_child(shape_node)
	w.add_child(body)

static func add_wall(w: Node2D, area: Rect2, color: Color = Color(0.32, 0.27, 0.24)) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size * 0.5

	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	shape_node.shape = shape
	body.add_child(shape_node)

	var visual := Polygon2D.new()
	var half := area.size * 0.5
	visual.color = color
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		half,
		Vector2(-half.x, half.y),
	])
	body.add_child(visual)
	w.add_child(body)

static func add_road(w: Node2D, area: Rect2) -> void:
	add_patch(w, area, ROAD_EDGE)
	add_patch(w, Rect2(area.position.x + 6, area.position.y + 6, area.size.x - 12, area.size.y - 12), ROAD_COLOR)

static func add_trail(w: Node2D, area: Rect2) -> void:
	add_patch(w, area, Color(0.34, 0.28, 0.18))
	add_patch(w, Rect2(area.position.x + 5, area.position.y + 5, area.size.x - 10, area.size.y - 10), Color(0.5, 0.42, 0.26))

static func add_signpost(w: Node2D, at: Vector2, text: String) -> void:
	var board_w := 18 + text.length() * 8
	add_patch(w, Rect2(at.x + board_w * 0.5 - 3, at.y + 8, 6, 28), Color(0.36, 0.22, 0.12))
	add_patch(w, Rect2(at.x, at.y, board_w, 22), Color(0.48, 0.30, 0.16))
	add_patch(w, Rect2(at.x + 2, at.y + 2, board_w - 4, 18), Color(0.62, 0.42, 0.22))
	var label := Label.new()
	label.text = text
	label.position = at + Vector2(6, 1)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.98, 0.90, 0.62))
	w.add_child(label)

static func add_stairs(w: Node2D, at: Vector2, dest: Vector2) -> void:
	var stairs := Area2D.new()
	stairs.position = at
	stairs.collision_layer = 0
	stairs.collision_mask = 1
	stairs.set_script(load("res://scripts/inn_stairs.gd"))
	stairs.set("dest", dest)
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(28, 22)
	shape_node.shape = shape
	stairs.add_child(shape_node)
	w.add_child(stairs)

static func add_stairs_mark(w: Node2D, at: Vector2, label_text: String) -> void:
	add_patch(w, Rect2(at.x - 16, at.y - 12, 32, 24), Color(0.62, 0.50, 0.32))
	add_patch(w, Rect2(at.x - 12, at.y - 8, 24, 4), Color(0.42, 0.30, 0.18))
	add_patch(w, Rect2(at.x - 12, at.y, 24, 4), Color(0.42, 0.30, 0.18))
	var label := Label.new()
	label.text = label_text
	label.position = at + Vector2(-16, 12)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.70))
	w.add_child(label)

static func add_ladder_mark(w: Node2D, at: Vector2, label_text: String) -> void:
	add_patch(w, Rect2(at.x - 12, at.y - 16, 4, 32), Color(0.55, 0.38, 0.20))
	add_patch(w, Rect2(at.x + 8, at.y - 16, 4, 32), Color(0.55, 0.38, 0.20))
	for rung in range(4):
		add_patch(w, Rect2(at.x - 10, at.y - 12 + rung * 8, 20, 3), Color(0.72, 0.54, 0.30))
	var label := Label.new()
	label.text = label_text
	label.position = at + Vector2(-16, 16)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.70))
	w.add_child(label)

static func add_planks(w: Node2D, area: Rect2) -> void:
	add_patch(w, area, HOUSE_FLOOR)
	var row := 0
	var y := area.position.y
	while y < area.position.y + area.size.y:
		var line_h := mini(1, int(area.position.y + area.size.y - y))
		add_patch(w, Rect2(area.position.x, y, area.size.x, line_h), PLANK_LINE)
		var x := area.position.x + (0 if row % 2 == 0 else 8)
		while x < area.position.x + area.size.x:
			var seam_h := mini(8, int(area.position.y + area.size.y - y))
			add_patch(w, Rect2(x, y, 1, seam_h), PLANK_LINE)
			x += 16
		y += 8
		row += 1

static func add_window(w: Node2D, origin: Vector2) -> void:
	add_patch(w, Rect2(origin.x, origin.y, 48, 16), Color(0.22, 0.18, 0.16))
	add_patch(w, Rect2(origin.x + 4, origin.y + 3, 40, 10), Color(0.95, 0.82, 0.36))
	add_patch(w, Rect2(origin.x + 23, origin.y + 3, 2, 10), Color(0.55, 0.40, 0.18))
	add_patch(w, Rect2(origin.x + 4, origin.y + 7, 40, 2), Color(0.55, 0.40, 0.18))
	add_patch(w, Rect2(origin.x - 4, origin.y + 1, 6, 14), Color(0.28, 0.48, 0.72))
	add_patch(w, Rect2(origin.x + 46, origin.y + 1, 6, 14), Color(0.28, 0.48, 0.72))

static func add_rug(w: Node2D, area: Rect2) -> void:
	add_patch(w, area, RUG_EDGE)
	add_patch(w, Rect2(area.position.x + 4, area.position.y + 4, area.size.x - 8, area.size.y - 8), RUG)
	add_patch(w, Rect2(area.position.x + 10, area.position.y + 10, area.size.x - 20, 2), Color(0.78, 0.42, 0.28))
	add_patch(w, Rect2(area.position.x + area.size.x * 0.5 - 1, area.position.y + 8, 2, area.size.y - 16), Color(0.78, 0.42, 0.28))

static func add_shelf(w: Node2D, origin: Vector2, goods: bool, height: int) -> void:
	add_patch(w, Rect2(origin.x, origin.y, 28, height), Color(0.40, 0.26, 0.16))
	add_patch(w, Rect2(origin.x + 2, origin.y + 2, 24, height - 4), Color(0.28, 0.18, 0.12))
	var colors := [
		Color(0.72, 0.22, 0.22),
		Color(0.28, 0.48, 0.72),
		Color(0.82, 0.70, 0.28),
		Color(0.32, 0.58, 0.34),
	]
	if goods:
		colors = [
			Color(0.78, 0.62, 0.28),
			Color(0.55, 0.55, 0.58),
			Color(0.70, 0.32, 0.22),
			Color(0.36, 0.50, 0.32),
		]
	var rows := 3 if height >= 30 else 2
	for row in range(rows):
		add_patch(w, Rect2(origin.x + 2, origin.y + 10 + row * 9, 24, 2), Color(0.46, 0.30, 0.18))
		for col in range(4):
			add_patch(w, Rect2(origin.x + 4 + col * 5, origin.y + 4 + row * 9, 4, 6), colors[(row + col) % colors.size()])

static func add_plant(w: Node2D, origin: Vector2) -> void:
	add_patch(w, Rect2(origin.x - 5, origin.y + 6, 10, 8), Color(0.62, 0.36, 0.22))
	add_patch(w, Rect2(origin.x - 2, origin.y - 2, 4, 10), Color(0.28, 0.48, 0.22))
	add_patch(w, Rect2(origin.x - 8, origin.y - 4, 8, 5), Color(0.24, 0.52, 0.26))
	add_patch(w, Rect2(origin.x, origin.y - 6, 8, 5), Color(0.30, 0.58, 0.28))
	add_patch(w, Rect2(origin.x - 4, origin.y - 8, 6, 4), Color(0.22, 0.46, 0.22))

static func add_barrel(w: Node2D, at: Vector2) -> void:
	add_patch(w, Rect2(at.x - 10, at.y - 12, 20, 24), Color(0.42, 0.26, 0.14))
	add_patch(w, Rect2(at.x - 10, at.y - 4, 20, 3), Color(0.28, 0.16, 0.10))
	add_patch(w, Rect2(at.x - 10, at.y + 4, 20, 3), Color(0.28, 0.16, 0.10))

static func add_keeper(w: Node2D, origin: Vector2, role: String) -> void:
	var npc := Node2D.new()
	npc.position = origin
	npc.z_index = 8
	npc.set_script(load("res://scripts/npc_look.gd"))
	npc.set("role", role)
	w.add_child(npc)

static func add_treasure_chest(w: Node2D, at: Vector2) -> void:
	var chest := Area2D.new()
	chest.name = "TreasureChest"
	chest.position = at
	chest.collision_layer = 0
	chest.collision_mask = 1
	chest.set_script(load("res://scripts/chest.gd"))
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 28.0
	shape_node.shape = shape
	chest.add_child(shape_node)
	w.add_child(chest)
