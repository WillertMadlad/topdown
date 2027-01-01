extends RefCounted
## Terrain and outdoors: ground, meadow, roads, the west bank, map borders,
## the on-screen hints.

const Dungeon = preload("res://scripts/world_dungeon.gd")
const Forest = preload("res://scripts/world_forest.gd")
const Kit = preload("res://scripts/world_kit.gd")

static func add_ground(w: Node2D) -> void:
	var ground := Polygon2D.new()
	ground.color = Color(0.16, 0.38, 0.2)
	ground.polygon = PackedVector2Array([
		Vector2(Kit.WEST_EDGE, Kit.NORTH_EDGE),
		Vector2(Kit.MAP_SIZE.x, Kit.NORTH_EDGE),
		Vector2(Kit.MAP_SIZE.x, Kit.SOUTH_EDGE),
		Vector2(Kit.WEST_EDGE, Kit.SOUTH_EDGE),
	])
	w.add_child(ground)
	w.move_child(ground, 0)

static func add_meadow(w: Node2D) -> void:
	Kit.add_patch(w, Rect2(40, 30, 220, 90), Color(0.2, 0.46, 0.24))
	Kit.add_patch(w, Rect2(300, 40, 180, 70), Color(0.18, 0.42, 0.22))
	Kit.add_patch(w, Rect2(40, 360, 160, 80), Color(0.22, 0.48, 0.26))
	Kit.add_patch(w, Rect2(760, 360, 150, 90), Color(0.2, 0.45, 0.24))
	add_pond(w, Vector2(300, 590))
	for spot in [Vector2(860, 140), Vector2(740, 560), Vector2(80, 580), Vector2(480, 40)]:
		add_tree(w, spot)
	for flower in [Vector2(280, 200), Vector2(250, 560), Vector2(520, 580), Vector2(430, 580), Vector2(720, 570)]:
		add_flower(w, flower)
	add_fence(w)

static func add_pond(w: Node2D, center: Vector2) -> void:
	Kit.add_patch(w, Rect2(center.x - 46, center.y - 28, 92, 56), Color(0.2, 0.42, 0.58))
	Kit.add_patch(w, Rect2(center.x - 28, center.y - 16, 50, 28), Color(0.45, 0.7, 0.82))

static func add_tree(w: Node2D, origin: Vector2) -> void:
	Forest.add_forest_tree(w, origin, 0)

static func add_flower(w: Node2D, origin: Vector2) -> void:
	var bloom := Polygon2D.new()
	bloom.color = Color(0.86, 0.45, 0.55)
	bloom.polygon = PackedVector2Array([
		origin + Vector2(0, -5),
		origin + Vector2(5, 0),
		origin + Vector2(0, 5),
		origin + Vector2(-5, 0),
	])
	w.add_child(bloom)

static func add_fence(w: Node2D) -> void:
	pass

static func add_roads(w: Node2D) -> void:
	Kit.add_road(w, Rect2(40, 500, 880, 56))
	Kit.add_road(w, Rect2(640, 186, 48, 370))
	Kit.add_road(w, Rect2(40, 190, 600, 56))

static func add_west(w: Node2D) -> void:
	Kit.add_patch(w, Rect2(Kit.PLAY_WEST, 0, -Kit.PLAY_WEST, Kit.PLAY_SOUTH), Color(0.26, 0.32, 0.20))
	Kit.add_patch(w, Rect2(-160, 40, 110, 200), Color(0.22, 0.28, 0.18))
	Kit.add_patch(w, Rect2(-160, 300, 110, 160), Color(0.24, 0.30, 0.18))
	Kit.add_road(w, Rect2(-920, 536, 960, 56))
	Kit.add_road(w, Rect2(-40, 500, 80, 92))
	Kit.add_trail(w, Rect2(-922, 526, 44, 18))
	for spot in [Vector2(-120, 80), Vector2(-100, 240), Vector2(-130, 400), Vector2(-740, 624), Vector2(-400, 620)]:
		Forest.add_forest_tree(w, spot, 0)
	for spot in [Vector2(-150, 160), Vector2(-600, 624)]:
		Forest.add_forest_tree(w, spot, 1)
	for spot in [Vector2(-90, 360), Vector2(-500, 622)]:
		Forest.add_bush(w, spot, true)
	Dungeon.add_dungeon_maze(w)
	Kit.add_wall(w, Rect2(-40, 0, 40, 500), Color(0.18, 0.32, 0.18))
	Kit.add_wall(w, Rect2(-40, 592, 40, 48), Color(0.18, 0.32, 0.18))

static func add_borders(w: Node2D) -> void:
	var t := Kit.WALL_THICKNESS
	Kit.add_wall(w, Rect2(Kit.WEST_EDGE - t, Kit.NORTH_EDGE - t, Kit.MAP_SIZE.x - Kit.WEST_EDGE + t * 2.0, t))
	Kit.add_wall(w, Rect2(Kit.WEST_EDGE - t, Kit.MAP_SIZE.y, Kit.MAP_SIZE.x - Kit.WEST_EDGE + t * 2.0, t))
	Kit.add_wall(w, Rect2(Kit.WEST_EDGE - t, Kit.NORTH_EDGE, t, Kit.MAP_SIZE.y - Kit.NORTH_EDGE))
	Kit.add_wall(w, Rect2(Kit.MAP_SIZE.x, Kit.NORTH_EDGE, t, Kit.MAP_SIZE.y - Kit.NORTH_EDGE))

static func add_hint(w: Node2D) -> void:
	var layer := CanvasLayer.new()
	var label := Label.new()
	label.text = "Tab stats    Esc menu"
	label.position = Vector2(16, 12)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.layer = 8
	layer.add_child(label)
	w.add_child(layer)

static func add_ore_hint(w: Node2D) -> void:
	var hint := Label.new()
	hint.name = "OreHint"
	hint.visible = false
	hint.z_index = 20
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color.WHITE)
	w.add_child(hint)
