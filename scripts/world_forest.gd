extends RefCounted
## Forests and tree art: the east forest, edge forest, tree/bush/mushroom
## drawing and the procedural tree textures.

const Dungeon = preload("res://scripts/world_dungeon.gd")
const Kit = preload("res://scripts/world_kit.gd")

const TreeArt = preload("res://scripts/tree_art.gd")

static var _textures := {}

static func add_forest(w: Node2D) -> void:
	var woods := Node2D.new()
	woods.name = "Forest"
	w.add_child(woods)
	Kit.add_patch(w, Rect2(960, 32, 1568, 576), Color(0.07, 0.2, 0.11))
	Kit.add_patch(w, Rect2(1020, 60, 280, 120), Color(0.1, 0.27, 0.13))
	Kit.add_patch(w, Rect2(1360, 360, 280, 150), Color(0.09, 0.24, 0.12))
	Kit.add_patch(w, Rect2(2000, 70, 420, 180), Color(0.06, 0.18, 0.1))
	Kit.add_patch(w, Rect2(1188, 300, 200, 110), Color(0.16, 0.32, 0.16))
	Kit.add_patch(w, Rect2(1860, 300, 200, 110), Color(0.16, 0.32, 0.16))
	Kit.add_road(w, Rect2(880, 500, 200, 56))
	Kit.add_trail(w, Rect2(1040, 468, 80, 70))
	Kit.add_trail(w, Rect2(1052, 188, 46, 320))
	Kit.add_trail(w, Rect2(1052, 188, 1360, 42))
	Kit.add_trail(w, Rect2(1508, 188, 42, 250))
	Kit.add_trail(w, Rect2(1920, 220, 46, 100))
	Kit.add_trail(w, Rect2(2280, 220, 46, 200))
	Kit.add_trail(w, Rect2(2388, 220, 46, 120))
	Kit.add_patch(w, Rect2(2360, 300, 160, 100), Color(0.14, 0.28, 0.14))

	var oaks: Array[Vector2] = [
		Vector2(990, 100), Vector2(1160, 90), Vector2(1280, 120),
		Vector2(1410, 80), Vector2(1560, 110), Vector2(1680, 90),
		Vector2(990, 280), Vector2(1160, 300), Vector2(1280, 470),
		Vector2(1430, 360), Vector2(1430, 490), Vector2(1620, 300),
		Vector2(1688, 450), Vector2(1120, 590), Vector2(1280, 580),
		Vector2(1500, 570), Vector2(1660, 590),
		Vector2(1780, 100), Vector2(1920, 80), Vector2(2100, 110),
		Vector2(2240, 90), Vector2(2400, 120), Vector2(2500, 80),
		Vector2(1780, 400), Vector2(1780, 540), Vector2(2100, 500),
		Vector2(2200, 400), Vector2(2420, 500), Vector2(2500, 360),
		Vector2(2500, 560),
	]
	var smalls: Array[Vector2] = [
		Vector2(1080, 70), Vector2(1340, 150), Vector2(990, 400),
		Vector2(1230, 560), Vector2(1580, 500),
		Vector2(1840, 160), Vector2(2140, 450), Vector2(2360, 300),
	]
	var pines: Array[Vector2] = [
		Vector2(1088, 140), Vector2(1500, 100), Vector2(1620, 160),
		Vector2(1200, 500), Vector2(1360, 530), Vector2(1688, 300),
		Vector2(1840, 70), Vector2(2040, 160), Vector2(2160, 520),
		Vector2(2360, 560), Vector2(2480, 200),
	]
	for spot in oaks:
		add_forest_tree(w, spot, 0)
	for spot in smalls:
		add_forest_tree(w, spot, 2)
	for spot in pines:
		add_forest_tree(w, spot, 1)

	var bushes: Array[Vector2] = [
		Vector2(1000, 160), Vector2(1118, 270), Vector2(1118, 400),
		Vector2(1200, 262), Vector2(1320, 262), Vector2(1440, 268),
		Vector2(1470, 330), Vector2(1240, 450), Vector2(1400, 450),
		Vector2(1560, 260), Vector2(1680, 200), Vector2(1680, 360),
		Vector2(1130, 590), Vector2(1400, 590), Vector2(1200, 340),
		Vector2(1760, 270), Vector2(1880, 260), Vector2(2080, 270),
		Vector2(2200, 260), Vector2(2360, 270), Vector2(1980, 450),
		Vector2(2340, 460), Vector2(2480, 280),
	]
	var index := 0
	for spot in bushes:
		add_bush(w, spot, index % 3 == 0)
		index += 1

	Kit.add_wall(w, Rect2(1248, 468, 72, 12), Color(0.42, 0.28, 0.16))
	add_mushrooms(w, Vector2(1260, 340))
	add_mushrooms(w, Vector2(1330, 360))
	add_mushrooms(w, Vector2(1900, 340))
	add_mushrooms(w, Vector2(1980, 360))
	Kit.add_signpost(w, Vector2(968, 478), "FOREST")

static func add_forest_tree(w: Node2D, origin: Vector2, kind: int) -> void:
	var sprite := Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.z_index = 6
	if kind == 1:
		sprite.texture = tree_texture(w, "pine", 0)
		sprite.scale = Vector2(2, 2)
		sprite.position = origin + Vector2(0, -28)
		Kit.add_block(w, Rect2(origin.x - 5, origin.y - 8, 10, 22))
	else:
		var variant := int(abs(origin.x) + abs(origin.y)) % 4
		sprite.texture = tree_texture(w, "oak", variant)
		var draw_scale := 1.5 if kind == 2 else 2.0
		sprite.scale = Vector2(draw_scale, draw_scale)
		sprite.position = origin + Vector2(0, -24.0 * draw_scale / 2.0)
		Kit.add_block(w, Rect2(origin.x - 6, origin.y - 4, 12, 20))
	w.add_child(sprite)

static func tree_texture(w: Node2D, kind: String, variant: int) -> Texture2D:
	var key := "%s:%d" % [kind, variant]
	if _textures.has(key):
		return _textures[key]
	var texture: Texture2D
	if kind == "pine":
		texture = TreeArt.pine_texture()
	elif kind == "bush":
		texture = TreeArt.bush_texture()
	else:
		texture = TreeArt.oak_texture(variant)
	_textures[key] = texture
	return texture

static func build_oak(w: Node2D, tree: Node2D, scale: float) -> void:
	add_shape(w, tree, scaled(w, [
		Vector2(-26, 6), Vector2(-8, 14), Vector2(18, 10), Vector2(30, -2), Vector2(6, -8), Vector2(-18, -2),
	], scale), Color(0.02, 0.05, 0.03, 0.4), 0)
	add_shape(w, tree, scaled(w, [
		Vector2(0, -52), Vector2(18, -40), Vector2(34, -22), Vector2(28, -4),
		Vector2(10, -12), Vector2(-8, -8), Vector2(-30, -16), Vector2(-34, -34), Vector2(-16, -48),
	], scale), Color(0.06, 0.26, 0.12), 12)
	add_shape(w, tree, scaled(w, [
		Vector2(-4, -46), Vector2(14, -34), Vector2(22, -16), Vector2(4, -14), Vector2(-16, -22), Vector2(-22, -38),
	], scale), Color(0.14, 0.42, 0.2), 12)
	add_shape(w, tree, scaled(w, [
		Vector2(-8, -44), Vector2(2, -36), Vector2(-4, -30), Vector2(-14, -34),
	], scale), Color(0.32, 0.58, 0.28), 13)
	add_shape(w, tree, scaled(w, [
		Vector2(-20, -8), Vector2(-6, 8), Vector2(10, 10), Vector2(22, -2), Vector2(4, -12),
	], scale), Color(0.1, 0.36, 0.16), 4)
	add_shape(w, tree, scaled(w, [
		Vector2(-16, 2), Vector2(-8, -10), Vector2(-2, 4),
	], scale), Color(0.33, 0.22, 0.12), 2)
	add_shape(w, tree, scaled(w, [
		Vector2(4, 4), Vector2(14, -6), Vector2(10, 6),
	], scale), Color(0.33, 0.22, 0.12), 2)

static func build_pine(w: Node2D, tree: Node2D) -> void:
	add_shape(w, tree, PackedVector2Array([
		Vector2(-18, 8), Vector2(0, 16), Vector2(18, 8), Vector2(8, 0), Vector2(-8, 0),
	]), Color(0.02, 0.05, 0.03, 0.4), 0)
	add_shape(w, tree, PackedVector2Array([
		Vector2(0, -62), Vector2(16, -30), Vector2(-16, -30),
	]), Color(0.05, 0.22, 0.14), 12)
	add_shape(w, tree, PackedVector2Array([
		Vector2(0, -46), Vector2(24, -12), Vector2(-24, -12),
	]), Color(0.08, 0.32, 0.18), 12)
	add_shape(w, tree, PackedVector2Array([
		Vector2(0, -28), Vector2(28, 10), Vector2(-28, 10),
	]), Color(0.07, 0.28, 0.15), 4)
	add_shape(w, tree, PackedVector2Array([
		Vector2(-6, -50), Vector2(0, -58), Vector2(5, -46),
	]), Color(0.24, 0.48, 0.26), 13)

static func add_bush(w: Node2D, origin: Vector2, broad: bool) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = tree_texture(w, "bush", 0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.z_index = 5
	var draw_scale := 1.25 if broad else 1.05
	sprite.scale = Vector2(draw_scale, draw_scale)
	sprite.position = origin + Vector2(0, -6)
	w.add_child(sprite)
	if broad:
		Kit.add_block(w, Rect2(origin.x - 8, origin.y - 6, 16, 12))

static func add_mushrooms(w: Node2D, origin: Vector2) -> void:
	var patch := Node2D.new()
	patch.position = origin
	w.add_child(patch)
	for spot in [Vector2.ZERO, Vector2(8, 4), Vector2(-6, 5)]:
		add_shape(w, patch, PackedVector2Array([
			spot + Vector2(-3, 0), spot + Vector2(0, -6), spot + Vector2(3, 0),
		]), Color(0.72, 0.28, 0.22), 4)
		add_shape(w, patch, PackedVector2Array([
			spot + Vector2(-1, 0), spot + Vector2(1, 0), spot + Vector2(1, 4), spot + Vector2(-1, 4),
		]), Color(0.9, 0.88, 0.8), 4)

static func add_edge_forest(w: Node2D) -> void:
	var floor_color := Color(0.07, 0.2, 0.11)
	var block := Color(0.08, 0.22, 0.12)
	Kit.add_patch(w, Rect2(Kit.WEST_EDGE, Kit.NORTH_EDGE, Kit.PLAY_WEST - Kit.WEST_EDGE, Kit.SOUTH_EDGE - Kit.NORTH_EDGE), floor_color)
	Kit.add_patch(w, Rect2(Kit.PLAY_EAST, Kit.NORTH_EDGE, Kit.MAP_SIZE.x - Kit.PLAY_EAST, Kit.SOUTH_EDGE - Kit.NORTH_EDGE), floor_color)
	var maze := Dungeon.maze_margin_rect(w)
	Kit.add_patch(w, Rect2(Kit.WEST_EDGE, Kit.NORTH_EDGE, maze.position.x - Kit.WEST_EDGE, -Kit.NORTH_EDGE), floor_color)
	Kit.add_patch(w, Rect2(maze.end.x, Kit.NORTH_EDGE, Kit.MAP_SIZE.x - maze.end.x, -Kit.NORTH_EDGE), floor_color)
	Kit.add_patch(w, Rect2(Kit.WEST_EDGE, Kit.PLAY_SOUTH, Kit.MAP_SIZE.x - Kit.WEST_EDGE, Kit.SOUTH_EDGE - Kit.PLAY_SOUTH), floor_color)
	Kit.add_wall(w, Rect2(Kit.WEST_EDGE, Kit.NORTH_EDGE, Kit.PLAY_WEST - Kit.WEST_EDGE, Kit.SOUTH_EDGE - Kit.NORTH_EDGE), block)
	Kit.add_wall(w, Rect2(Kit.PLAY_EAST, Kit.NORTH_EDGE, Kit.MAP_SIZE.x - Kit.PLAY_EAST, Kit.SOUTH_EDGE - Kit.NORTH_EDGE), block)
	Kit.add_wall(w, Rect2(Kit.WEST_EDGE, Kit.NORTH_EDGE, maze.position.x - Kit.WEST_EDGE, -Kit.NORTH_EDGE), block)
	Kit.add_wall(w, Rect2(maze.end.x, Kit.NORTH_EDGE, Kit.MAP_SIZE.x - maze.end.x, -Kit.NORTH_EDGE), block)
	Kit.add_wall(w, Rect2(Kit.WEST_EDGE, Kit.PLAY_SOUTH, Kit.MAP_SIZE.x - Kit.WEST_EDGE, Kit.SOUTH_EDGE - Kit.PLAY_SOUTH), block)
	var y := Kit.NORTH_EDGE + 36.0
	while y < Kit.SOUTH_EDGE - 20.0:
		add_forest_tree(w, Vector2(Kit.WEST_EDGE + 48.0, y), 0 if int(y) % 3 != 0 else 1)
		add_forest_tree(w, Vector2(Kit.WEST_EDGE + 96.0, y + 22.0), 1 if int(y) % 2 == 0 else 0)
		add_forest_tree(w, Vector2(Kit.WEST_EDGE + 148.0, y), 0 if int(y) % 2 == 0 else 1)
		add_forest_tree(w, Vector2(Kit.WEST_EDGE + 200.0, y + 22.0), 1 if int(y) % 3 != 0 else 0)
		add_forest_tree(w, Vector2(Kit.PLAY_EAST + 40.0, y), 1 if int(y) % 3 != 0 else 0)
		add_forest_tree(w, Vector2(Kit.PLAY_EAST + 92.0, y + 22.0), 0 if int(y) % 2 == 0 else 1)
		add_forest_tree(w, Vector2(Kit.PLAY_EAST + 148.0, y), 1 if int(y) % 2 == 0 else 0)
		add_forest_tree(w, Vector2(Kit.PLAY_EAST + 204.0, y + 22.0), 0 if int(y) % 3 != 0 else 1)
		y += 48.0
	var x := Kit.WEST_EDGE + 36.0
	while x < Kit.MAP_SIZE.x - 20.0:
		add_forest_tree(w, Vector2(x, Kit.NORTH_EDGE + 46.0), 0 if int(x) % 3 != 0 else 1)
		var spot_north_2 := Vector2(x + 24.0, Kit.NORTH_EDGE + 92.0)
		if not maze.has_point(spot_north_2):
			add_forest_tree(w, spot_north_2, 1 if int(x) % 2 == 0 else 0)
		var spot_north_3 := Vector2(x, Kit.NORTH_EDGE + 142.0)
		if not maze.has_point(spot_north_3):
			add_forest_tree(w, spot_north_3, 0 if int(x) % 2 == 0 else 1)
		var spot_north_4 := Vector2(x + 24.0, Kit.NORTH_EDGE + 196.0)
		if not maze.has_point(spot_north_4):
			add_forest_tree(w, spot_north_4, 1 if int(x) % 3 != 0 else 0)
		add_forest_tree(w, Vector2(x, Kit.PLAY_SOUTH + 42.0), 1 if int(x) % 3 != 0 else 0)
		add_forest_tree(w, Vector2(x + 24.0, Kit.PLAY_SOUTH + 96.0), 0 if int(x) % 2 == 0 else 1)
		add_forest_tree(w, Vector2(x, Kit.PLAY_SOUTH + 146.0), 1 if int(x) % 2 == 0 else 0)
		add_forest_tree(w, Vector2(x + 24.0, Kit.PLAY_SOUTH + 200.0), 0 if int(x) % 3 != 0 else 1)
		x += 52.0

static func scaled(w: Node2D, points: Array, scale: float) -> PackedVector2Array:
	var scaled := PackedVector2Array()
	for point in points:
		scaled.append(point * scale)
	return scaled

static func add_shape(w: Node2D, parent: Node2D, points: PackedVector2Array, color: Color, z: int) -> void:
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.color = color
	poly.z_index = z
	parent.add_child(poly)
