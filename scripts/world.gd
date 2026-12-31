extends Node2D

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
const TreeArt = preload("res://scripts/tree_art.gd")

var tree_textures := {}

const ROAD_COLOR := Color(0.62, 0.54, 0.36)
const ROAD_EDGE := Color(0.42, 0.36, 0.26)
const HOUSE_WALL := Color(0.46, 0.40, 0.56)
const HOUSE_TRIM := Color(0.30, 0.24, 0.36)
const HOUSE_FLOOR := Color(0.54, 0.37, 0.26)
const HOUSE_DOOR := Color(0.36, 0.22, 0.14)
const PLANK_LINE := Color(0.38, 0.24, 0.16)
const RUG := Color(0.62, 0.20, 0.22)
const RUG_EDGE := Color(0.28, 0.36, 0.62)

func _ready() -> void:
	_add_ground()
	_add_meadow()
	_add_roads()
	_add_forest()
	_add_west()
	_add_dungeon_basement()
	_add_dungeon_basement_two()
	_add_house()
	_add_bed()
	_add_shop()
	_add_blacksmith()
	_add_inn()
	_add_inn_basement()
	_add_inn_upstairs()
	_add_guild_hospital()
	_add_guild()
	_add_rescuers()
	_add_borders()
	_add_edge_forest()
	_add_hint()
	_add_ore_hint()
	var Save = preload("res://scripts/save_game.gd")
	if Save.load_on_start:
		Save.load_on_start = false
		Save.apply_slot(get_node("Player"), Save.pending_slot)
		Save.apply_enemies(self, Save.pending_slot)
		Save.apply_ore_rocks(self, Save.pending_slot)
		var chest := get_node_or_null("TreasureChest")
		if chest != null and chest.has_method("refresh"):
			chest.refresh()
	else:
		get_node("Player").player_name = Save.pending_player_name
		Save.pending_player_name = ""
	_add_clock()


func _add_roads() -> void:
	_add_road(Rect2(40, 500, 880, 56))
	_add_road(Rect2(640, 186, 48, 370))
	_add_road(Rect2(40, 190, 600, 56))


func _add_road(area: Rect2) -> void:
	_add_patch(area, ROAD_EDGE)
	_add_patch(Rect2(area.position.x + 6, area.position.y + 6, area.size.x - 12, area.size.y - 12), ROAD_COLOR)


func _add_forest() -> void:
	var woods := Node2D.new()
	woods.name = "Forest"
	add_child(woods)
	_add_patch(Rect2(960, 32, 1568, 576), Color(0.07, 0.2, 0.11))
	_add_patch(Rect2(1020, 60, 280, 120), Color(0.1, 0.27, 0.13))
	_add_patch(Rect2(1360, 360, 280, 150), Color(0.09, 0.24, 0.12))
	_add_patch(Rect2(2000, 70, 420, 180), Color(0.06, 0.18, 0.1))
	_add_patch(Rect2(1188, 300, 200, 110), Color(0.16, 0.32, 0.16))
	_add_patch(Rect2(1860, 300, 200, 110), Color(0.16, 0.32, 0.16))
	_add_road(Rect2(880, 500, 200, 56))
	_add_trail(Rect2(1040, 468, 80, 70))
	_add_trail(Rect2(1052, 188, 46, 320))
	_add_trail(Rect2(1052, 188, 1360, 42))
	_add_trail(Rect2(1508, 188, 42, 250))
	_add_trail(Rect2(1920, 220, 46, 100))
	_add_trail(Rect2(2280, 220, 46, 200))
	_add_trail(Rect2(2388, 220, 46, 120))
	_add_patch(Rect2(2360, 300, 160, 100), Color(0.14, 0.28, 0.14))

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
		_add_forest_tree(spot, 0)
	for spot in smalls:
		_add_forest_tree(spot, 2)
	for spot in pines:
		_add_forest_tree(spot, 1)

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
		_add_bush(spot, index % 3 == 0)
		index += 1

	_add_wall(Rect2(1248, 468, 72, 12), Color(0.42, 0.28, 0.16))
	_add_mushrooms(Vector2(1260, 340))
	_add_mushrooms(Vector2(1330, 360))
	_add_mushrooms(Vector2(1900, 340))
	_add_mushrooms(Vector2(1980, 360))
	_add_signpost(Vector2(968, 478), "FOREST")


func _add_west() -> void:
	_add_patch(Rect2(PLAY_WEST, 0, -PLAY_WEST, PLAY_SOUTH), Color(0.26, 0.32, 0.20))
	_add_patch(Rect2(-160, 40, 110, 200), Color(0.22, 0.28, 0.18))
	_add_patch(Rect2(-160, 300, 110, 160), Color(0.24, 0.30, 0.18))
	_add_road(Rect2(-920, 536, 960, 56))
	_add_road(Rect2(-40, 500, 80, 92))
	_add_trail(Rect2(-922, 526, 44, 18))
	for spot in [Vector2(-120, 80), Vector2(-100, 240), Vector2(-130, 400), Vector2(-740, 624), Vector2(-400, 620)]:
		_add_forest_tree(spot, 0)
	for spot in [Vector2(-150, 160), Vector2(-600, 624)]:
		_add_forest_tree(spot, 1)
	for spot in [Vector2(-90, 360), Vector2(-500, 622)]:
		_add_bush(spot, true)
	_add_dungeon_maze()
	_add_wall(Rect2(-40, 0, 40, 500), Color(0.18, 0.32, 0.18))
	_add_wall(Rect2(-40, 592, 40, 48), Color(0.18, 0.32, 0.18))


func _add_dungeon_maze() -> void:
	var stone := Color(0.34, 0.34, 0.36)
	var floor_color := Color(0.11, 0.10, 0.12)
	var origin := MAZE_ORIGIN
	var cell := MAZE_CELL
	var wall := MAZE_WALL
	var maze_size := MAZE_SIZE
	_add_patch(Rect2(origin.x - 8, origin.y - 8, maze_size + 16, maze_size + 16), Color(0.18, 0.18, 0.20))
	_add_patch(Rect2(origin.x, origin.y, maze_size, maze_size), floor_color)
	var horizontal := [
		".#########",
		".##...###.",
		"..####.##.",
		"..##.#..##",
		".#..#####.",
		"###..###..",
		".####.###.",
		".....##.##",
		"....##..#.",
		"...##.....",
		"##########",
	]
	var vertical := [
		"##########",
		".##...###.",
		".#.#...###",
		"....#.###.",
		".#.##..#..",
		"#.#..##...",
		".#.#....##",
		"..#....###",
		"......#.##",
		"....##..#.",
		"##########",
	]
	for row in range(11):
		var image_row := 10 - row
		for col in range(10):
			if str(horizontal[image_row])[col] != "#":
				continue
			_add_wall(Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), cell + wall, wall), stone)
	for col in range(11):
		for row in range(10):
			var image_row := 9 - row
			if str(vertical[col])[image_row] != "#":
				continue
			_add_wall(Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), wall, cell + wall), stone)
	for torch in [Vector2(1, 1), Vector2(4, 3), Vector2(7, 6), Vector2(2, 8), Vector2(8, 2)]:
		var torch_at := _maze_cell(origin, cell, wall, int(torch.x), 9 - int(torch.y))
		_add_patch(Rect2(torch_at.x - 4, torch_at.y - 4, 8, 8), Color(0.95, 0.62, 0.22))
	var exit_at := _maze_exit_at()
	_add_stairs_mark(exit_at, "Down")
	_add_stairs(exit_at, _basement_ladder_pos(BASEMENT_ONE_ORIGIN, BASEMENT_ONE_ROWS))
	_add_signpost(Vector2(-370, 500), "DUNGEON")
	_add_keeper(Vector2(-300, 564), "dungeon")
	_add_dungeon_vendor(Vector2(-300, 564))
	var skeleton_cells := [
		Vector2(0, 7), Vector2(1, 5), Vector2(2, 6), Vector2(3, 6), Vector2(3, 4),
		Vector2(5, 5), Vector2(8, 5), Vector2(6, 4), Vector2(7, 3), Vector2(9, 1),
	]
	for index in range(skeleton_cells.size()):
		var image_cell: Vector2 = skeleton_cells[index]
		var skeleton: Node = load("res://scenes/skeleton.tscn").instantiate()
		skeleton.name = "Skeleton%d" % (index + 1)
		skeleton.position = _maze_cell(origin, cell, wall, int(image_cell.x), 9 - int(image_cell.y))
		add_child(skeleton)


func _maze_cell(origin: Vector2, cell: float, wall: float, col: int, row: int) -> Vector2:
	return Vector2(
		origin.x + wall + col * (cell + wall) + cell * 0.5,
		origin.y + wall + row * (cell + wall) + cell * 0.5
	)


func _maze_exit_at() -> Vector2:
	return _maze_cell(MAZE_ORIGIN, MAZE_CELL, MAZE_WALL, 9, 0)


func _maze_margin_rect() -> Rect2:
	return Rect2(MAZE_ORIGIN - Vector2(8.0, 8.0), Vector2(MAZE_SIZE + 16.0, MAZE_SIZE + 16.0))


func _add_dungeon_basement() -> void:
	var stone := Color(0.34, 0.34, 0.36)
	var floor_color := Color(0.11, 0.10, 0.12)
	var origin := BASEMENT_ONE_ORIGIN
	var cell := MAZE_CELL
	var wall := MAZE_WALL
	var cols := 10
	var rows := BASEMENT_ONE_ROWS
	var maze_w := float(cols) * cell + float(cols + 1) * wall
	var maze_h := float(rows) * cell + float(rows + 1) * wall
	_add_patch(Rect2(origin.x - 16, origin.y - 16, maze_w + 32, maze_h + 88), Color(0.07, 0.07, 0.08))
	_add_patch(Rect2(origin.x, origin.y, maze_w, maze_h), floor_color)
	var maze := _carve_maze(cols, rows, 20)
	var east: Array = maze.east
	var south: Array = maze.south
	for row in range(rows + 1):
		for col in range(cols):
			var solid := row == 0 or row == rows or not bool(south[row - 1][col])
			if solid:
				_add_wall(Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), cell + wall, wall), stone)
	for col in range(cols + 1):
		for row in range(rows):
			var solid := col == 0 or col == cols or not bool(east[row][col - 1])
			if solid:
				_add_wall(Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), wall, cell + wall), stone)
	var entrance := _maze_cell(origin, cell, wall, 0, rows - 1)
	var stairs_at := entrance
	_add_stairs_mark(stairs_at, "Up")
	_add_stairs(stairs_at, _maze_exit_at())
	_add_treasure_chest(_maze_cell(origin, cell, wall, 1, 16))
	# Add 5 ore rocks in the first basement
	var ore_positions := [
		Vector2(1, 5), Vector2(4, 10), Vector2(7, 3), Vector2(2, 15), Vector2(9, 8)
	]
	for ore_pos in ore_positions:
		var ore_rock := Area2D.new()
		ore_rock.name = "OreRock%d" % (ore_positions.find(ore_pos) + 1)
		ore_rock.position = _maze_cell(origin, cell, wall, int(ore_pos.x), int(ore_pos.y))
		ore_rock.collision_layer = 0
		ore_rock.collision_mask = 1
		var ore_shape := CollisionShape2D.new()
		ore_shape.name = "CollisionShape2D"
		var ore_circle := CircleShape2D.new()
		ore_circle.radius = 14.0
		ore_shape.shape = ore_circle
		ore_rock.add_child(ore_shape)
		ore_rock.set_script(load("res://scripts/ore_rock.gd"))
		add_child(ore_rock)

	for torch in [Vector2(0, 19), Vector2(3, 14), Vector2(7, 10), Vector2(2, 6), Vector2(8, 3), Vector2(5, 0)]:
		var torch_at := _maze_cell(origin, cell, wall, int(torch.x), int(torch.y))
		_add_patch(Rect2(torch_at.x - 4, torch_at.y - 4, 8, 8), Color(0.95, 0.62, 0.22))
	var order := _maze_order(east, south, cols, rows, Vector2i(0, rows - 1))
	var ladder_cell: Vector2i = order[order.size() - 1]
	var ladder_at := _maze_cell(origin, cell, wall, ladder_cell.x, ladder_cell.y)
	_add_ladder_mark(ladder_at, "Down")
	_add_stairs(ladder_at, _basement_ladder_pos(BASEMENT_TWO_ORIGIN, BASEMENT_TWO_ROWS))
	for index in range(10):
		var skeleton: Node = load("res://scenes/skeleton.tscn").instantiate()
		skeleton.name = "BasementSkeleton%d" % (index + 1)
		var near_cell: Vector2i = order[8 + index * 4]
		skeleton.position = _maze_cell(origin, cell, wall, near_cell.x, near_cell.y)
		add_child(skeleton)
	for index in range(10):
		var warrior: Node = load("res://scenes/skeleton_warrior.tscn").instantiate()
		warrior.name = "SkeletonWarrior%d" % (index + 1)
		var far_cell: Vector2i = order[order.size() - 2 - index * 5]
		warrior.position = _maze_cell(origin, cell, wall, far_cell.x, far_cell.y)
		add_child(warrior)


func _add_dungeon_basement_two() -> void:
	var stone := Color(0.34, 0.34, 0.36)
	var floor_color := Color(0.11, 0.10, 0.12)
	var origin := BASEMENT_TWO_ORIGIN
	var cell := MAZE_CELL
	var wall := MAZE_WALL
	var cols := 20
	var rows := BASEMENT_TWO_ROWS
	var maze_w := float(cols) * cell + float(cols + 1) * wall
	var maze_h := float(rows) * cell + float(rows + 1) * wall
	_add_patch(Rect2(origin.x - 16, origin.y - 16, maze_w + 32, maze_h + 88), Color(0.07, 0.07, 0.08))
	_add_patch(Rect2(origin.x, origin.y, maze_w, maze_h), floor_color)
	var maze := _carve_maze(cols, rows, 41)
	var east: Array = maze.east
	var south: Array = maze.south
	for row in range(rows + 1):
		for col in range(cols):
			var solid := row == 0 or row == rows or not bool(south[row - 1][col])
			if solid:
				_add_wall(Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), cell + wall, wall), stone)
	for col in range(cols + 1):
		for row in range(rows):
			var solid := col == 0 or col == cols or not bool(east[row][col - 1])
			if solid:
				_add_wall(Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), wall, cell + wall), stone)
	var entrance := _maze_cell(origin, cell, wall, 0, rows - 1)
	var ladder_at := entrance
	_add_ladder_mark(ladder_at, "Up")
	_add_stairs(ladder_at, _basement_ladder_pos(BASEMENT_ONE_ORIGIN, BASEMENT_ONE_ROWS))
	for torch in [Vector2(0, 9), Vector2(5, 7), Vector2(10, 4), Vector2(15, 6), Vector2(19, 2), Vector2(8, 1)]:
		var torch_at := _maze_cell(origin, cell, wall, int(torch.x), int(torch.y))
		_add_patch(Rect2(torch_at.x - 4, torch_at.y - 4, 8, 8), Color(0.95, 0.62, 0.22))
	var order := _maze_order(east, south, cols, rows, Vector2i(0, rows - 1))
	for index in range(10):
		var warrior: Node = load("res://scenes/skeleton_warrior.tscn").instantiate()
		warrior.name = "BasementWarrior%d" % (index + 1)
		var warrior_cell: Vector2i = order[10 + index * 5]
		warrior.position = _maze_cell(origin, cell, wall, warrior_cell.x, warrior_cell.y)
		add_child(warrior)
	for index in range(10):
		var knight: Node = load("res://scenes/skeleton_knight.tscn").instantiate()
		knight.name = "BasementKnight%d" % (index + 1)
		var knight_cell: Vector2i = order[order.size() - 6 - index * 7]
		knight.position = _maze_cell(origin, cell, wall, knight_cell.x, knight_cell.y)
		add_child(knight)


func _basement_ladder_pos(origin: Vector2, rows: int) -> Vector2:
	return _maze_cell(origin, MAZE_CELL, MAZE_WALL, 0, rows - 1)


func _carve_maze(cols: int, rows: int, seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var east: Array = []
	var south: Array = []
	var seen: Array = []
	for row in range(rows):
		var east_row: Array = []
		var south_row: Array = []
		var seen_row: Array = []
		for col in range(cols):
			east_row.append(false)
			south_row.append(false)
			seen_row.append(false)
		east.append(east_row)
		south.append(south_row)
		seen.append(seen_row)
	var stack: Array[Vector2i] = [Vector2i(0, rows - 1)]
	seen[rows - 1][0] = true
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not stack.is_empty():
		var at: Vector2i = stack[stack.size() - 1]
		var options: Array[Vector2i] = []
		for dir in dirs:
			var next: Vector2i = at + dir
			if next.x < 0 or next.y < 0 or next.x >= cols or next.y >= rows:
				continue
			if bool(seen[next.y][next.x]):
				continue
			options.append(dir)
		if options.is_empty():
			stack.pop_back()
			continue
		var dir: Vector2i = options[rng.randi_range(0, options.size() - 1)]
		var next: Vector2i = at + dir
		if dir.x == 1:
			east[at.y][at.x] = true
		elif dir.x == -1:
			east[next.y][next.x] = true
		elif dir.y == 1:
			south[at.y][at.x] = true
		else:
			south[next.y][next.x] = true
		seen[next.y][next.x] = true
		stack.append(next)
	return {"east": east, "south": south}


func _maze_order(east: Array, south: Array, cols: int, rows: int, start: Vector2i) -> Array[Vector2i]:
	var order: Array[Vector2i] = []
	var seen := {}
	var queue: Array[Vector2i] = [start]
	seen["%d,%d" % [start.x, start.y]] = true
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		order.append(at)
		var nexts: Array[Vector2i] = []
		if at.x + 1 < cols and bool(east[at.y][at.x]):
			nexts.append(Vector2i(at.x + 1, at.y))
		if at.x > 0 and bool(east[at.y][at.x - 1]):
			nexts.append(Vector2i(at.x - 1, at.y))
		if at.y + 1 < rows and bool(south[at.y][at.x]):
			nexts.append(Vector2i(at.x, at.y + 1))
		if at.y > 0 and bool(south[at.y - 1][at.x]):
			nexts.append(Vector2i(at.x, at.y - 1))
		for next in nexts:
			var key := "%d,%d" % [next.x, next.y]
			if seen.has(key):
				continue
			seen[key] = true
			queue.append(next)
	return order


func _add_trail(area: Rect2) -> void:
	_add_patch(area, Color(0.34, 0.28, 0.18))
	_add_patch(Rect2(area.position.x + 5, area.position.y + 5, area.size.x - 10, area.size.y - 10), Color(0.5, 0.42, 0.26))


func _add_forest_tree(origin: Vector2, kind: int) -> void:
	var sprite := Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.z_index = 6
	if kind == 1:
		sprite.texture = _tree_texture("pine", 0)
		sprite.scale = Vector2(2, 2)
		sprite.position = origin + Vector2(0, -28)
		_add_block(Rect2(origin.x - 5, origin.y - 8, 10, 22))
	else:
		var variant := int(abs(origin.x) + abs(origin.y)) % 4
		sprite.texture = _tree_texture("oak", variant)
		var draw_scale := 1.5 if kind == 2 else 2.0
		sprite.scale = Vector2(draw_scale, draw_scale)
		sprite.position = origin + Vector2(0, -24.0 * draw_scale / 2.0)
		_add_block(Rect2(origin.x - 6, origin.y - 4, 12, 20))
	add_child(sprite)


func _tree_texture(kind: String, variant: int) -> Texture2D:
	var key := "%s:%d" % [kind, variant]
	if tree_textures.has(key):
		return tree_textures[key]
	var texture: Texture2D
	if kind == "pine":
		texture = TreeArt.pine_texture()
	elif kind == "bush":
		texture = TreeArt.bush_texture()
	else:
		texture = TreeArt.oak_texture(variant)
	tree_textures[key] = texture
	return texture


func _build_oak(tree: Node2D, scale: float) -> void:
	_add_shape(tree, _scaled([
		Vector2(-26, 6), Vector2(-8, 14), Vector2(18, 10), Vector2(30, -2), Vector2(6, -8), Vector2(-18, -2),
	], scale), Color(0.02, 0.05, 0.03, 0.4), 0)
	_add_shape(tree, _scaled([
		Vector2(0, -52), Vector2(18, -40), Vector2(34, -22), Vector2(28, -4),
		Vector2(10, -12), Vector2(-8, -8), Vector2(-30, -16), Vector2(-34, -34), Vector2(-16, -48),
	], scale), Color(0.06, 0.26, 0.12), 12)
	_add_shape(tree, _scaled([
		Vector2(-4, -46), Vector2(14, -34), Vector2(22, -16), Vector2(4, -14), Vector2(-16, -22), Vector2(-22, -38),
	], scale), Color(0.14, 0.42, 0.2), 12)
	_add_shape(tree, _scaled([
		Vector2(-8, -44), Vector2(2, -36), Vector2(-4, -30), Vector2(-14, -34),
	], scale), Color(0.32, 0.58, 0.28), 13)
	_add_shape(tree, _scaled([
		Vector2(-20, -8), Vector2(-6, 8), Vector2(10, 10), Vector2(22, -2), Vector2(4, -12),
	], scale), Color(0.1, 0.36, 0.16), 4)
	_add_shape(tree, _scaled([
		Vector2(-16, 2), Vector2(-8, -10), Vector2(-2, 4),
	], scale), Color(0.33, 0.22, 0.12), 2)
	_add_shape(tree, _scaled([
		Vector2(4, 4), Vector2(14, -6), Vector2(10, 6),
	], scale), Color(0.33, 0.22, 0.12), 2)


func _build_pine(tree: Node2D) -> void:
	_add_shape(tree, PackedVector2Array([
		Vector2(-18, 8), Vector2(0, 16), Vector2(18, 8), Vector2(8, 0), Vector2(-8, 0),
	]), Color(0.02, 0.05, 0.03, 0.4), 0)
	_add_shape(tree, PackedVector2Array([
		Vector2(0, -62), Vector2(16, -30), Vector2(-16, -30),
	]), Color(0.05, 0.22, 0.14), 12)
	_add_shape(tree, PackedVector2Array([
		Vector2(0, -46), Vector2(24, -12), Vector2(-24, -12),
	]), Color(0.08, 0.32, 0.18), 12)
	_add_shape(tree, PackedVector2Array([
		Vector2(0, -28), Vector2(28, 10), Vector2(-28, 10),
	]), Color(0.07, 0.28, 0.15), 4)
	_add_shape(tree, PackedVector2Array([
		Vector2(-6, -50), Vector2(0, -58), Vector2(5, -46),
	]), Color(0.24, 0.48, 0.26), 13)


func _add_bush(origin: Vector2, broad: bool) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = _tree_texture("bush", 0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.z_index = 5
	var draw_scale := 1.25 if broad else 1.05
	sprite.scale = Vector2(draw_scale, draw_scale)
	sprite.position = origin + Vector2(0, -6)
	add_child(sprite)
	if broad:
		_add_block(Rect2(origin.x - 8, origin.y - 6, 16, 12))


func _add_mushrooms(origin: Vector2) -> void:
	var patch := Node2D.new()
	patch.position = origin
	add_child(patch)
	for spot in [Vector2.ZERO, Vector2(8, 4), Vector2(-6, 5)]:
		_add_shape(patch, PackedVector2Array([
			spot + Vector2(-3, 0), spot + Vector2(0, -6), spot + Vector2(3, 0),
		]), Color(0.72, 0.28, 0.22), 4)
		_add_shape(patch, PackedVector2Array([
			spot + Vector2(-1, 0), spot + Vector2(1, 0), spot + Vector2(1, 4), spot + Vector2(-1, 4),
		]), Color(0.9, 0.88, 0.8), 4)


func _scaled(points: Array, scale: float) -> PackedVector2Array:
	var scaled := PackedVector2Array()
	for point in points:
		scaled.append(point * scale)
	return scaled


func _add_shape(parent: Node2D, points: PackedVector2Array, color: Color, z: int) -> void:
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.color = color
	poly.z_index = z
	parent.add_child(poly)


func _add_house() -> void:
	var bounds := Rect2(564, 36, 200, 150)
	_add_planks(Rect2(582, 54, 164, 114))
	_add_patch(Rect2(640, 168, 48, 18), HOUSE_DOOR)
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 54, 18, 114), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 18, 54, 18, 114), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 168, 76, 18), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 76, 168, 76, 18), HOUSE_WALL)

	_add_patch(Rect2(582, 54, 164, 4), HOUSE_TRIM)
	_add_patch(Rect2(582, 54, 4, 114), HOUSE_TRIM)
	_add_patch(Rect2(742, 54, 4, 114), HOUSE_TRIM)
	_add_window(Vector2(640, 38))
	_add_rug(Rect2(638, 136, 52, 26))
	_add_shelf(Vector2(708, 62), false, 34)
	_add_plant(Vector2(690, 108))
	_add_patch(Rect2(700, 132, 28, 10), Color(0.42, 0.28, 0.18))
	_add_patch(Rect2(704, 128, 20, 6), Color(0.62, 0.58, 0.50))
	var door := StaticBody2D.new()
	door.name = "HouseDoor"
	door.position = Vector2(664, 177)
	door.set_script(load("res://scripts/house_door.gd"))
	var door_shape := CollisionShape2D.new()
	door_shape.name = "CollisionShape2D"
	var door_rect := RectangleShape2D.new()
	door_rect.size = Vector2(48, 18)
	door_shape.shape = door_rect
	door.add_child(door_shape)
	var visual := Polygon2D.new()
	visual.name = "Visual"
	visual.color = Color(0.36, 0.20, 0.12)
	visual.polygon = PackedVector2Array([
		Vector2(-24, -9), Vector2(24, -9), Vector2(24, 9), Vector2(-24, 9),
	])
	door.add_child(visual)
	var sensor := Area2D.new()
	sensor.name = "InsideSensor"
	sensor.position = Vector2(0, -67)
	sensor.collision_layer = 0
	sensor.collision_mask = 1
	var sensor_shape := CollisionShape2D.new()
	var sensor_rect := RectangleShape2D.new()
	sensor_rect.size = Vector2(196, 140)
	sensor_shape.shape = sensor_rect
	sensor.add_child(sensor_shape)
	door.add_child(sensor)
	add_child(door)


func _add_meadow() -> void:
	_add_patch(Rect2(40, 30, 220, 90), Color(0.2, 0.46, 0.24))
	_add_patch(Rect2(300, 40, 180, 70), Color(0.18, 0.42, 0.22))
	_add_patch(Rect2(40, 360, 160, 80), Color(0.22, 0.48, 0.26))
	_add_patch(Rect2(760, 360, 150, 90), Color(0.2, 0.45, 0.24))
	_add_pond(Vector2(300, 590))
	for spot in [Vector2(860, 140), Vector2(740, 560), Vector2(80, 580), Vector2(480, 40)]:
		_add_tree(spot)
	for flower in [Vector2(280, 200), Vector2(250, 560), Vector2(520, 580), Vector2(430, 580), Vector2(720, 570)]:
		_add_flower(flower)
	_add_fence()


func _add_pond(center: Vector2) -> void:
	_add_patch(Rect2(center.x - 46, center.y - 28, 92, 56), Color(0.2, 0.42, 0.58))
	_add_patch(Rect2(center.x - 28, center.y - 16, 50, 28), Color(0.45, 0.7, 0.82))


func _add_tree(origin: Vector2) -> void:
	_add_forest_tree(origin, 0)


func _add_flower(origin: Vector2) -> void:
	var bloom := Polygon2D.new()
	bloom.color = Color(0.86, 0.45, 0.55)
	bloom.polygon = PackedVector2Array([
		origin + Vector2(0, -5),
		origin + Vector2(5, 0),
		origin + Vector2(0, 5),
		origin + Vector2(-5, 0),
	])
	add_child(bloom)


func _add_fence() -> void:
	pass


func _add_bed() -> void:
	var frame := Color(0.72, 0.68, 0.62)
	var post := Color(0.48, 0.44, 0.40)
	_add_patch(Rect2(592, 82, 62, 54), frame)
	_add_patch(Rect2(596, 86, 54, 12), Color(0.92, 0.90, 0.86))
	_add_patch(Rect2(596, 98, 54, 32), Color(0.30, 0.50, 0.74))
	_add_patch(Rect2(596, 98, 54, 4), Color(0.46, 0.66, 0.86))
	_add_patch(Rect2(604, 108, 38, 3), Color(0.24, 0.42, 0.64))
	for corner in [Vector2(590, 80), Vector2(646, 80), Vector2(590, 128), Vector2(646, 128)]:
		_add_patch(Rect2(corner.x, corner.y, 8, 8), post)
	var bed := Area2D.new()
	bed.name = "Bed"
	bed.position = Vector2(623, 110)
	bed.collision_layer = 0
	bed.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(70, 58)
	shape_node.shape = shape
	bed.add_child(shape_node)
	bed.set_script(load("res://scripts/bed.gd"))
	bed.set("requires_house_rent", true)
	add_child(bed)


func _add_shop() -> void:
	var bounds := Rect2(16, 254, 220, 236)
	_add_planks(Rect2(34, 272, 184, 200))
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 272, 18, 200), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 18, 272, 18, 200), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 472, 82, 18), HOUSE_WALL)
	_add_wall(Rect2(154, 472, 82, 18), HOUSE_WALL)
	_add_wall(Rect2(40, 316, 172, 16), Color(0.42, 0.28, 0.18))
	_add_patch(Rect2(34, 272, 184, 4), HOUSE_TRIM)
	_add_patch(Rect2(34, 272, 4, 200), HOUSE_TRIM)
	_add_patch(Rect2(214, 272, 4, 200), HOUSE_TRIM)
	_add_window(Vector2(102, 254))
	_add_shelf(Vector2(44, 278), true, 34)
	_add_shelf(Vector2(180, 278), true, 34)
	_add_shelf(Vector2(44, 348), true, 34)
	_add_shelf(Vector2(180, 348), true, 34)
	_add_rug(Rect2(78, 398, 80, 48))
	_add_plant(Vector2(196, 428))
	_add_patch(Rect2(40, 314, 172, 4), Color(0.62, 0.46, 0.28))
	_add_keeper(Vector2(126, 300), "shop")
	_add_signpost(Vector2(188, 478), "SHOP")
	var shop := Area2D.new()
	shop.name = "Shop"
	shop.position = Vector2(126, 400)
	shop.collision_layer = 0
	shop.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(150, 90)
	shape_node.shape = shape
	shop.add_child(shape_node)
	shop.set_script(load("res://scripts/shop.gd"))
	add_child(shop)


func _add_blacksmith() -> void:
	var bounds := Rect2(250, 254, 220, 236)
	_add_planks(Rect2(268, 272, 184, 200))
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 272, 18, 200), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 18, 272, 18, 200), HOUSE_WALL)
	_add_wall(Rect2(bounds.position.x, 472, 82, 18), HOUSE_WALL)
	_add_wall(Rect2(372, 472, 82, 18), HOUSE_WALL)
	_add_wall(Rect2(274, 316, 172, 16), Color(0.42, 0.28, 0.18))
	_add_patch(Rect2(268, 272, 184, 4), HOUSE_TRIM)
	_add_patch(Rect2(268, 272, 4, 200), HOUSE_TRIM)
	_add_patch(Rect2(448, 272, 4, 200), HOUSE_TRIM)
	_add_window(Vector2(336, 254))
	_add_shelf(Vector2(278, 278), true, 34)
	_add_shelf(Vector2(414, 278), true, 34)
	_add_shelf(Vector2(278, 348), true, 34)
	_add_shelf(Vector2(414, 348), true, 34)
	_add_rug(Rect2(310, 398, 80, 48))
	_add_plant(Vector2(430, 428))
	_add_patch(Rect2(274, 314, 172, 4), Color(0.62, 0.46, 0.28))
	_add_keeper(Vector2(360, 300), "blacksmith")
	_add_signpost(Vector2(422, 478), "SMITHY")
	var smith := Area2D.new()
	smith.name = "Blacksmith"
	smith.position = Vector2(360, 400)
	smith.collision_layer = 0
	smith.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(150, 90)
	shape_node.shape = shape
	smith.add_child(shape_node)
	smith.set_script(load("res://scripts/blacksmith.gd"))
	add_child(smith)


func _add_inn() -> void:
	var bounds := Rect2(40, 30, 332, 160)
	var wall := Color(0.50, 0.34, 0.28)
	_add_planks(Rect2(58, 48, 296, 124))
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), wall)
	_add_wall(Rect2(bounds.position.x, 48, 18, 124), wall)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 18, 48, 18, 124), wall)
	_add_wall(Rect2(bounds.position.x, 172, 128, 18), wall)
	_add_wall(Rect2(216, 172, 148, 18), wall)
	_add_wall(Rect2(76, 86, 190, 14), Color(0.38, 0.22, 0.14))
	_add_window(Vector2(158, 30))
	_add_patch(Rect2(64, 56, 10, 20), Color(0.72, 0.55, 0.22))
	_add_patch(Rect2(78, 54, 10, 22), Color(0.28, 0.46, 0.62))
	_add_patch(Rect2(92, 56, 10, 20), Color(0.62, 0.22, 0.20))
	_add_patch(Rect2(106, 54, 10, 22), Color(0.36, 0.58, 0.32))
	_add_patch(Rect2(98, 122, 48, 20), Color(0.42, 0.26, 0.16))
	_add_patch(Rect2(162, 122, 48, 20), Color(0.42, 0.26, 0.16))
	_add_stairs_mark(Vector2(86, 146), "Down")
	_add_stairs_mark(Vector2(298, 146), "Up")
	_add_keeper(Vector2(138, 62), "inn")
	_add_stairs(Vector2(86, 146), Vector2(210, 2260))
	_add_stairs(Vector2(298, 146), Vector2(200, 2688))
	_add_signpost(Vector2(228, 172), "INN")
	var inn := Area2D.new()
	inn.name = "Inn"
	inn.position = Vector2(198, 122)
	inn.collision_layer = 0
	inn.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(180, 90)
	shape_node.shape = shape
	inn.add_child(shape_node)
	inn.set_script(load("res://scripts/inn.gd"))
	add_child(inn)


func _add_inn_basement() -> void:
	_add_patch(Rect2(0, 2072, MAP_SIZE.x, 360), Color(0.10, 0.09, 0.08))
	var wall := Color(0.28, 0.26, 0.24)
	_add_patch(Rect2(96, 2136, 388, 248), Color(0.32, 0.30, 0.28))
	_add_wall(Rect2(80, 2120, 420, 16), wall)
	_add_wall(Rect2(80, 2120, 16, 280), wall)
	_add_wall(Rect2(484, 2120, 16, 280), wall)
	_add_wall(Rect2(80, 2384, 420, 16), wall)
	_add_barrel(Vector2(180, 2200))
	_add_barrel(Vector2(220, 2220))
	_add_barrel(Vector2(400, 2190))
	_add_patch(Rect2(300, 2260, 70, 28), Color(0.40, 0.28, 0.16))
	_add_patch(Rect2(150, 2300, 36, 22), Color(0.46, 0.34, 0.20))
	_add_stairs_mark(Vector2(160, 2320), "Up")
	_add_stairs(Vector2(160, 2320), Vector2(126, 146))
	var sign := Label.new()
	sign.text = "BASEMENT"
	sign.position = Vector2(230, 2408)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.86, 0.78, 0.58))
	add_child(sign)


func _add_inn_upstairs() -> void:
	_add_patch(Rect2(0, 2440, MAP_SIZE.x, 400), Color(0.12, 0.10, 0.09))
	var wall := Color(0.50, 0.34, 0.28)
	_add_planks(Rect2(96, 2496, 620, 300))
	_add_wall(Rect2(80, 2480, 652, 16), wall)
	_add_wall(Rect2(80, 2480, 16, 332), wall)
	_add_wall(Rect2(716, 2480, 16, 332), wall)
	_add_wall(Rect2(80, 2796, 652, 16), wall)
	for room_index in range(3):
		_add_inn_room(room_index)
	_add_stairs_mark(Vector2(150, 2720), "Down")
	_add_stairs(Vector2(150, 2720), Vector2(258, 146))
	var sign := Label.new()
	sign.text = "ROOMS"
	sign.position = Vector2(360, 2818)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.96, 0.86, 0.42))
	add_child(sign)


func _add_inn_room(room_index: int) -> void:
	var left := 120 + room_index * 190
	var wall := Color(0.42, 0.28, 0.22)
	_add_wall(Rect2(left, 2496, 12, 150), wall)
	_add_wall(Rect2(left + 158, 2496, 12, 150), wall)
	_add_wall(Rect2(left, 2496, 170, 12), wall)
	_add_wall(Rect2(left, 2634, 58, 12), wall)
	_add_wall(Rect2(left + 112, 2634, 58, 12), wall)
	_add_patch(Rect2(left + 28, 2520, 52, 58), Color(0.72, 0.68, 0.62))
	_add_patch(Rect2(left + 32, 2526, 44, 12), Color(0.92, 0.90, 0.86))
	_add_patch(Rect2(left + 32, 2538, 44, 32), Color(0.30, 0.50, 0.74))
	_add_patch(Rect2(left + 100, 2540, 36, 16), Color(0.42, 0.26, 0.16))
	var bed := Area2D.new()
	bed.name = "InnBed%d" % (room_index + 1)
	bed.position = Vector2(left + 54, 2548)
	bed.collision_layer = 0
	bed.collision_mask = 1
	var bed_shape := CollisionShape2D.new()
	var bed_rect := RectangleShape2D.new()
	bed_rect.size = Vector2(64, 58)
	bed_shape.shape = bed_rect
	bed.add_child(bed_shape)
	bed.set_script(load("res://scripts/bed.gd"))
	add_child(bed)

	var door := StaticBody2D.new()
	door.name = "InnDoor%d" % room_index
	door.position = Vector2(left + 85, 2640)
	door.set_script(load("res://scripts/inn_door.gd"))
	door.set("room_index", room_index)
	var door_shape := CollisionShape2D.new()
	door_shape.name = "CollisionShape2D"
	var door_rect := RectangleShape2D.new()
	door_rect.size = Vector2(54, 16)
	door_shape.shape = door_rect
	door.add_child(door_shape)
	var visual := Polygon2D.new()
	visual.name = "Visual"
	visual.color = Color(0.36, 0.20, 0.12)
	visual.polygon = PackedVector2Array([
		Vector2(-27, -8), Vector2(27, -8), Vector2(27, 8), Vector2(-27, 8),
	])
	door.add_child(visual)
	add_child(door)

	var room := Area2D.new()
	room.name = "InnRoom%d" % room_index
	room.position = Vector2(left + 85, 2570)
	room.collision_layer = 0
	room.collision_mask = 1
	room.set_script(load("res://scripts/inn_room.gd"))
	room.set("room_index", room_index)
	var room_shape := CollisionShape2D.new()
	var room_rect := RectangleShape2D.new()
	room_rect.size = Vector2(140, 120)
	room_shape.shape = room_rect
	room.add_child(room_shape)
	add_child(room)


func _add_signpost(at: Vector2, text: String) -> void:
	var board_w := 18 + text.length() * 8
	_add_patch(Rect2(at.x + board_w * 0.5 - 3, at.y + 8, 6, 28), Color(0.36, 0.22, 0.12))
	_add_patch(Rect2(at.x, at.y, board_w, 22), Color(0.48, 0.30, 0.16))
	_add_patch(Rect2(at.x + 2, at.y + 2, board_w - 4, 18), Color(0.62, 0.42, 0.22))
	var label := Label.new()
	label.text = text
	label.position = at + Vector2(6, 1)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.98, 0.90, 0.62))
	add_child(label)


func _add_stairs(at: Vector2, dest: Vector2) -> void:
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
	add_child(stairs)


func _add_treasure_chest(at: Vector2) -> void:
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
	add_child(chest)


func _add_ladder_mark(at: Vector2, label_text: String) -> void:
	_add_patch(Rect2(at.x - 12, at.y - 16, 4, 32), Color(0.55, 0.38, 0.20))
	_add_patch(Rect2(at.x + 8, at.y - 16, 4, 32), Color(0.55, 0.38, 0.20))
	for rung in range(4):
		_add_patch(Rect2(at.x - 10, at.y - 12 + rung * 8, 20, 3), Color(0.72, 0.54, 0.30))
	var label := Label.new()
	label.text = label_text
	label.position = at + Vector2(-16, 16)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.70))
	add_child(label)


func _add_stairs_mark(at: Vector2, label_text: String) -> void:
	_add_patch(Rect2(at.x - 16, at.y - 12, 32, 24), Color(0.62, 0.50, 0.32))
	_add_patch(Rect2(at.x - 12, at.y - 8, 24, 4), Color(0.42, 0.30, 0.18))
	_add_patch(Rect2(at.x - 12, at.y, 24, 4), Color(0.42, 0.30, 0.18))
	var label := Label.new()
	label.text = label_text
	label.position = at + Vector2(-16, 12)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.70))
	add_child(label)


func _add_barrel(at: Vector2) -> void:
	_add_patch(Rect2(at.x - 10, at.y - 12, 20, 24), Color(0.42, 0.26, 0.14))
	_add_patch(Rect2(at.x - 10, at.y - 4, 20, 3), Color(0.28, 0.16, 0.10))
	_add_patch(Rect2(at.x - 10, at.y + 4, 20, 3), Color(0.28, 0.16, 0.10))


func _add_guild() -> void:
	var bounds := Rect2(796, 214, 162, 276)
	var wall := Color(0.34, 0.40, 0.52)
	_add_planks(Rect2(814, 232, 126, 222))
	_add_wall(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), wall)
	_add_wall(Rect2(bounds.position.x, 232, 18, 222), wall)
	_add_wall(Rect2(bounds.position.x + bounds.size.x - 18, 232, 18, 222), wall)
	_add_wall(Rect2(bounds.position.x, 454, 52, 18), wall)
	_add_wall(Rect2(904, 454, 54, 18), wall)
	_add_window(Vector2(852, 214))
	_add_patch(Rect2(822, 244, 28, 40), Color(0.22, 0.28, 0.42))
	_add_patch(Rect2(828, 254, 16, 10), Color(0.82, 0.68, 0.28))
	_add_patch(Rect2(868, 250, 62, 36), Color(0.36, 0.24, 0.16))
	_add_patch(Rect2(874, 256, 50, 24), Color(0.86, 0.80, 0.64))
	_add_patch(Rect2(828, 310, 52, 20), Color(0.40, 0.26, 0.16))
	_add_patch(Rect2(828, 360, 52, 20), Color(0.40, 0.26, 0.16))
	_add_rug(Rect2(840, 400, 72, 44))
	_add_plant(Vector2(910, 330))
	_add_keeper(Vector2(890, 280), "guild")
	_add_quest_giver(Vector2(890, 278))
	_add_signpost(Vector2(908, 478), "GUILD")
	var guild := Area2D.new()
	guild.name = "Guild"
	guild.position = Vector2(877, 360)
	guild.collision_layer = 0
	guild.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(110, 120)
	shape_node.shape = shape
	guild.add_child(shape_node)
	guild.set_script(load("res://scripts/guild.gd"))
	add_child(guild)


func _add_guild_hospital() -> void:
	var wall := Color(0.34, 0.40, 0.52)
	_add_planks(Rect2(840, 2500, 360, 260))
	_add_wall(Rect2(822, 2482, 396, 18), wall)
	_add_wall(Rect2(822, 2482, 18, 296), wall)
	_add_wall(Rect2(1200, 2482, 18, 296), wall)
	_add_wall(Rect2(822, 2760, 108, 18), wall)
	_add_wall(Rect2(1038, 2760, 180, 18), wall)
	_add_patch(Rect2(880, 2524, 76, 104), Color(0.72, 0.68, 0.62))
	_add_patch(Rect2(884, 2528, 68, 18), Color(0.94, 0.94, 0.92))
	_add_patch(Rect2(884, 2546, 68, 76), Color(0.78, 0.84, 0.88))
	_add_patch(Rect2(884, 2546, 68, 5), Color(0.60, 0.74, 0.84))
	_add_patch(Rect2(1100, 2524, 76, 104), Color(0.72, 0.68, 0.62))
	_add_patch(Rect2(1104, 2528, 68, 18), Color(0.94, 0.94, 0.92))
	_add_patch(Rect2(1104, 2546, 68, 76), Color(0.78, 0.84, 0.88))
	_add_patch(Rect2(1104, 2546, 68, 5), Color(0.60, 0.74, 0.84))
	_add_patch(Rect2(1010, 2556, 56, 22), Color(0.42, 0.28, 0.18))
	_add_keeper(Vector2(1036, 2536), "nurse")
	_add_stairs_mark(Vector2(978, 2720), "Exit")
	_add_stairs(Vector2(978, 2720), Vector2(877, 490))
	var sign := Label.new()
	sign.text = "GUILD HOSPITAL"
	sign.position = Vector2(930, 2800)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.86, 0.78, 0.58))
	add_child(sign)
	var hospital := Area2D.new()
	hospital.name = "GuildHospital"
	hospital.position = Vector2(1020, 2630)
	hospital.collision_layer = 0
	hospital.collision_mask = 1
	hospital.set_script(load("res://scripts/guild_hospital.gd"))
	hospital.set("bed_position", Vector2(920, 2590))
	add_child(hospital)


func _add_rescuers() -> void:
	_add_rescuer(Vector2(150, 222), "mira")
	_add_rescuer(Vector2(262, 222), "jax")
	_add_rescuer(Vector2(876, 520), "bram")


func _add_rescuer(at: Vector2, rescuer_id: String) -> void:
	var rescuer := Area2D.new()
	rescuer.name = "Rescuer_%s" % rescuer_id
	rescuer.position = at
	rescuer.collision_layer = 0
	rescuer.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(48, 48)
	shape_node.shape = shape
	rescuer.add_child(shape_node)
	rescuer.set_script(load("res://scripts/rescuer_npc.gd"))
	rescuer.set("rescuer_id", rescuer_id)
	add_child(rescuer)
	_add_keeper(at, "rescuer_%s" % rescuer_id)


func _add_clock() -> void:
	var clock := CanvasLayer.new()
	clock.name = "Clock"
	clock.layer = 9
	clock.set_script(load("res://scripts/clock.gd"))
	add_child(clock)


func _add_ground() -> void:
	var ground := Polygon2D.new()
	ground.color = Color(0.16, 0.38, 0.2)
	ground.polygon = PackedVector2Array([
		Vector2(WEST_EDGE, NORTH_EDGE),
		Vector2(MAP_SIZE.x, NORTH_EDGE),
		Vector2(MAP_SIZE.x, SOUTH_EDGE),
		Vector2(WEST_EDGE, SOUTH_EDGE),
	])
	add_child(ground)
	move_child(ground, 0)


func _add_borders() -> void:
	var t := WALL_THICKNESS
	_add_wall(Rect2(WEST_EDGE - t, NORTH_EDGE - t, MAP_SIZE.x - WEST_EDGE + t * 2.0, t))
	_add_wall(Rect2(WEST_EDGE - t, MAP_SIZE.y, MAP_SIZE.x - WEST_EDGE + t * 2.0, t))
	_add_wall(Rect2(WEST_EDGE - t, NORTH_EDGE, t, MAP_SIZE.y - NORTH_EDGE))
	_add_wall(Rect2(MAP_SIZE.x, NORTH_EDGE, t, MAP_SIZE.y - NORTH_EDGE))


func _add_edge_forest() -> void:
	var floor_color := Color(0.07, 0.2, 0.11)
	var block := Color(0.08, 0.22, 0.12)
	_add_patch(Rect2(WEST_EDGE, NORTH_EDGE, PLAY_WEST - WEST_EDGE, SOUTH_EDGE - NORTH_EDGE), floor_color)
	_add_patch(Rect2(PLAY_EAST, NORTH_EDGE, MAP_SIZE.x - PLAY_EAST, SOUTH_EDGE - NORTH_EDGE), floor_color)
	var maze := _maze_margin_rect()
	_add_patch(Rect2(WEST_EDGE, NORTH_EDGE, maze.position.x - WEST_EDGE, -NORTH_EDGE), floor_color)
	_add_patch(Rect2(maze.end.x, NORTH_EDGE, MAP_SIZE.x - maze.end.x, -NORTH_EDGE), floor_color)
	_add_patch(Rect2(WEST_EDGE, PLAY_SOUTH, MAP_SIZE.x - WEST_EDGE, SOUTH_EDGE - PLAY_SOUTH), floor_color)
	_add_wall(Rect2(WEST_EDGE, NORTH_EDGE, PLAY_WEST - WEST_EDGE, SOUTH_EDGE - NORTH_EDGE), block)
	_add_wall(Rect2(PLAY_EAST, NORTH_EDGE, MAP_SIZE.x - PLAY_EAST, SOUTH_EDGE - NORTH_EDGE), block)
	_add_wall(Rect2(WEST_EDGE, NORTH_EDGE, maze.position.x - WEST_EDGE, -NORTH_EDGE), block)
	_add_wall(Rect2(maze.end.x, NORTH_EDGE, MAP_SIZE.x - maze.end.x, -NORTH_EDGE), block)
	_add_wall(Rect2(WEST_EDGE, PLAY_SOUTH, MAP_SIZE.x - WEST_EDGE, SOUTH_EDGE - PLAY_SOUTH), block)
	var y := NORTH_EDGE + 36.0
	while y < SOUTH_EDGE - 20.0:
		_add_forest_tree(Vector2(WEST_EDGE + 48.0, y), 0 if int(y) % 3 != 0 else 1)
		_add_forest_tree(Vector2(WEST_EDGE + 96.0, y + 22.0), 1 if int(y) % 2 == 0 else 0)
		_add_forest_tree(Vector2(WEST_EDGE + 148.0, y), 0 if int(y) % 2 == 0 else 1)
		_add_forest_tree(Vector2(WEST_EDGE + 200.0, y + 22.0), 1 if int(y) % 3 != 0 else 0)
		_add_forest_tree(Vector2(PLAY_EAST + 40.0, y), 1 if int(y) % 3 != 0 else 0)
		_add_forest_tree(Vector2(PLAY_EAST + 92.0, y + 22.0), 0 if int(y) % 2 == 0 else 1)
		_add_forest_tree(Vector2(PLAY_EAST + 148.0, y), 1 if int(y) % 2 == 0 else 0)
		_add_forest_tree(Vector2(PLAY_EAST + 204.0, y + 22.0), 0 if int(y) % 3 != 0 else 1)
		y += 48.0
	var x := WEST_EDGE + 36.0
	while x < MAP_SIZE.x - 20.0:
		_add_forest_tree(Vector2(x, NORTH_EDGE + 46.0), 0 if int(x) % 3 != 0 else 1)
		var spot_north_2 := Vector2(x + 24.0, NORTH_EDGE + 92.0)
		if not maze.has_point(spot_north_2):
			_add_forest_tree(spot_north_2, 1 if int(x) % 2 == 0 else 0)
		var spot_north_3 := Vector2(x, NORTH_EDGE + 142.0)
		if not maze.has_point(spot_north_3):
			_add_forest_tree(spot_north_3, 0 if int(x) % 2 == 0 else 1)
		var spot_north_4 := Vector2(x + 24.0, NORTH_EDGE + 196.0)
		if not maze.has_point(spot_north_4):
			_add_forest_tree(spot_north_4, 1 if int(x) % 3 != 0 else 0)
		_add_forest_tree(Vector2(x, PLAY_SOUTH + 42.0), 1 if int(x) % 3 != 0 else 0)
		_add_forest_tree(Vector2(x + 24.0, PLAY_SOUTH + 96.0), 0 if int(x) % 2 == 0 else 1)
		_add_forest_tree(Vector2(x, PLAY_SOUTH + 146.0), 1 if int(x) % 2 == 0 else 0)
		_add_forest_tree(Vector2(x + 24.0, PLAY_SOUTH + 200.0), 0 if int(x) % 3 != 0 else 1)
		x += 52.0


func _add_planks(area: Rect2) -> void:
	_add_patch(area, HOUSE_FLOOR)
	var row := 0
	var y := area.position.y
	while y < area.position.y + area.size.y:
		var line_h := mini(1, int(area.position.y + area.size.y - y))
		_add_patch(Rect2(area.position.x, y, area.size.x, line_h), PLANK_LINE)
		var x := area.position.x + (0 if row % 2 == 0 else 8)
		while x < area.position.x + area.size.x:
			var seam_h := mini(8, int(area.position.y + area.size.y - y))
			_add_patch(Rect2(x, y, 1, seam_h), PLANK_LINE)
			x += 16
		y += 8
		row += 1


func _add_window(origin: Vector2) -> void:
	_add_patch(Rect2(origin.x, origin.y, 48, 16), Color(0.22, 0.18, 0.16))
	_add_patch(Rect2(origin.x + 4, origin.y + 3, 40, 10), Color(0.95, 0.82, 0.36))
	_add_patch(Rect2(origin.x + 23, origin.y + 3, 2, 10), Color(0.55, 0.40, 0.18))
	_add_patch(Rect2(origin.x + 4, origin.y + 7, 40, 2), Color(0.55, 0.40, 0.18))
	_add_patch(Rect2(origin.x - 4, origin.y + 1, 6, 14), Color(0.28, 0.48, 0.72))
	_add_patch(Rect2(origin.x + 46, origin.y + 1, 6, 14), Color(0.28, 0.48, 0.72))


func _add_rug(area: Rect2) -> void:
	_add_patch(area, RUG_EDGE)
	_add_patch(Rect2(area.position.x + 4, area.position.y + 4, area.size.x - 8, area.size.y - 8), RUG)
	_add_patch(Rect2(area.position.x + 10, area.position.y + 10, area.size.x - 20, 2), Color(0.78, 0.42, 0.28))
	_add_patch(Rect2(area.position.x + area.size.x * 0.5 - 1, area.position.y + 8, 2, area.size.y - 16), Color(0.78, 0.42, 0.28))


func _add_shelf(origin: Vector2, goods: bool, height: int) -> void:
	_add_patch(Rect2(origin.x, origin.y, 28, height), Color(0.40, 0.26, 0.16))
	_add_patch(Rect2(origin.x + 2, origin.y + 2, 24, height - 4), Color(0.28, 0.18, 0.12))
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
		_add_patch(Rect2(origin.x + 2, origin.y + 10 + row * 9, 24, 2), Color(0.46, 0.30, 0.18))
		for col in range(4):
			_add_patch(Rect2(origin.x + 4 + col * 5, origin.y + 4 + row * 9, 4, 6), colors[(row + col) % colors.size()])


func _add_plant(origin: Vector2) -> void:
	_add_patch(Rect2(origin.x - 5, origin.y + 6, 10, 8), Color(0.62, 0.36, 0.22))
	_add_patch(Rect2(origin.x - 2, origin.y - 2, 4, 10), Color(0.28, 0.48, 0.22))
	_add_patch(Rect2(origin.x - 8, origin.y - 4, 8, 5), Color(0.24, 0.52, 0.26))
	_add_patch(Rect2(origin.x, origin.y - 6, 8, 5), Color(0.30, 0.58, 0.28))
	_add_patch(Rect2(origin.x - 4, origin.y - 8, 6, 4), Color(0.22, 0.46, 0.22))


func _add_dungeon_vendor(at: Vector2) -> void:
	var vendor := Area2D.new()
	vendor.name = "DungeonVendor"
	vendor.position = at
	vendor.collision_layer = 0
	vendor.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(90, 70)
	shape_node.shape = shape
	vendor.add_child(shape_node)
	vendor.set_script(load("res://scripts/dungeon_vendor.gd"))
	add_child(vendor)


func _add_keeper(origin: Vector2, role: String) -> void:
	var npc := Node2D.new()
	npc.position = origin
	npc.z_index = 8
	npc.set_script(load("res://scripts/npc_look.gd"))
	npc.set("role", role)
	add_child(npc)


func _add_quest_giver(at: Vector2) -> void:
	var giver := Area2D.new()
	giver.name = "QuestGiver"
	giver.position = at
	giver.collision_layer = 0
	giver.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(44, 36)
	shape_node.shape = shape
	giver.add_child(shape_node)
	giver.set_script(load("res://scripts/quest_giver.gd"))
	add_child(giver)


func _add_patch(area: Rect2, color: Color) -> void:
	var patch := Polygon2D.new()
	patch.color = color
	patch.polygon = PackedVector2Array([
		area.position,
		area.position + Vector2(area.size.x, 0),
		area.position + area.size,
		area.position + Vector2(0, area.size.y),
	])
	add_child(patch)


func _add_block(area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size * 0.5
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	shape_node.shape = shape
	body.add_child(shape_node)
	add_child(body)


func _add_wall(area: Rect2, color: Color = Color(0.32, 0.27, 0.24)) -> void:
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
	add_child(body)


func _add_hint() -> void:
	var layer := CanvasLayer.new()
	var label := Label.new()
	label.text = "Tab stats    Esc menu"
	label.position = Vector2(16, 12)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.layer = 8
	layer.add_child(label)
	add_child(layer)


func _add_ore_hint() -> void:
	var hint := Label.new()
	hint.name = "OreHint"
	hint.visible = false
	hint.z_index = 20
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color.WHITE)
	add_child(hint)
