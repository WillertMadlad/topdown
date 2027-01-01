extends RefCounted
## The dungeon under the west bank: maze, basement levels, maze carving, ladder
## marks, the dungeon vendor.

const Kit = preload("res://scripts/world_kit.gd")

static func add_dungeon_maze(w: Node2D) -> void:
	var stone := Color(0.34, 0.34, 0.36)
	var floor_color := Color(0.11, 0.10, 0.12)
	var origin := Kit.MAZE_ORIGIN
	var cell := Kit.MAZE_CELL
	var wall := Kit.MAZE_WALL
	var maze_size := Kit.MAZE_SIZE
	Kit.add_patch(w, Rect2(origin.x - 8, origin.y - 8, maze_size + 16, maze_size + 16), Color(0.18, 0.18, 0.20))
	Kit.add_patch(w, Rect2(origin.x, origin.y, maze_size, maze_size), floor_color)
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
			Kit.add_wall(w, Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), cell + wall, wall), stone)
	for col in range(11):
		for row in range(10):
			var image_row := 9 - row
			if str(vertical[col])[image_row] != "#":
				continue
			Kit.add_wall(w, Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), wall, cell + wall), stone)
	for torch in [Vector2(1, 1), Vector2(4, 3), Vector2(7, 6), Vector2(2, 8), Vector2(8, 2)]:
		var torch_at := maze_cell(w, origin, cell, wall, int(torch.x), 9 - int(torch.y))
		Kit.add_patch(w, Rect2(torch_at.x - 4, torch_at.y - 4, 8, 8), Color(0.95, 0.62, 0.22))
	var exit_at := maze_exit_at(w)
	Kit.add_stairs_mark(w, exit_at, "Down")
	Kit.add_stairs(w, exit_at, basement_ladder_pos(w, Kit.BASEMENT_ONE_ORIGIN, Kit.BASEMENT_ONE_ROWS))
	Kit.add_signpost(w, Vector2(-370, 500), "DUNGEON")
	Kit.add_keeper(w, Vector2(-300, 564), "dungeon")
	add_dungeon_vendor(w, Vector2(-300, 564))
	var skeleton_cells := [
		Vector2(0, 7), Vector2(1, 5), Vector2(2, 6), Vector2(3, 6), Vector2(3, 4),
		Vector2(5, 5), Vector2(8, 5), Vector2(6, 4), Vector2(7, 3), Vector2(9, 1),
	]
	for index in range(skeleton_cells.size()):
		var image_cell: Vector2 = skeleton_cells[index]
		var skeleton: Node = load("res://scenes/skeleton.tscn").instantiate()
		skeleton.name = "Skeleton%d" % (index + 1)
		skeleton.position = maze_cell(w, origin, cell, wall, int(image_cell.x), 9 - int(image_cell.y))
		w.add_child(skeleton)

static func maze_cell(w: Node2D, origin: Vector2, cell: float, wall: float, col: int, row: int) -> Vector2:
	return Vector2(
		origin.x + wall + col * (cell + wall) + cell * 0.5,
		origin.y + wall + row * (cell + wall) + cell * 0.5
	)

static func maze_exit_at(w: Node2D) -> Vector2:
	return maze_cell(w, Kit.MAZE_ORIGIN, Kit.MAZE_CELL, Kit.MAZE_WALL, 9, 0)

static func maze_margin_rect(w: Node2D) -> Rect2:
	return Rect2(Kit.MAZE_ORIGIN - Vector2(8.0, 8.0), Vector2(Kit.MAZE_SIZE + 16.0, Kit.MAZE_SIZE + 16.0))

static func add_dungeon_basement(w: Node2D) -> void:
	var stone := Color(0.34, 0.34, 0.36)
	var floor_color := Color(0.11, 0.10, 0.12)
	var origin := Kit.BASEMENT_ONE_ORIGIN
	var cell := Kit.MAZE_CELL
	var wall := Kit.MAZE_WALL
	var cols := 10
	var rows := Kit.BASEMENT_ONE_ROWS
	var maze_w := float(cols) * cell + float(cols + 1) * wall
	var maze_h := float(rows) * cell + float(rows + 1) * wall
	Kit.add_patch(w, Rect2(origin.x - 16, origin.y - 16, maze_w + 32, maze_h + 88), Color(0.07, 0.07, 0.08))
	Kit.add_patch(w, Rect2(origin.x, origin.y, maze_w, maze_h), floor_color)
	var maze := carve_maze(w, cols, rows, 20)
	var east: Array = maze.east
	var south: Array = maze.south
	for row in range(rows + 1):
		for col in range(cols):
			var solid := row == 0 or row == rows or not bool(south[row - 1][col])
			if solid:
				Kit.add_wall(w, Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), cell + wall, wall), stone)
	for col in range(cols + 1):
		for row in range(rows):
			var solid := col == 0 or col == cols or not bool(east[row][col - 1])
			if solid:
				Kit.add_wall(w, Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), wall, cell + wall), stone)
	var entrance := maze_cell(w, origin, cell, wall, 0, rows - 1)
	var stairs_at := entrance
	Kit.add_stairs_mark(w, stairs_at, "Up")
	Kit.add_stairs(w, stairs_at, maze_exit_at(w))
	Kit.add_treasure_chest(w, maze_cell(w, origin, cell, wall, 1, 16))
	# Add 5 ore rocks in the first basement
	var ore_positions := [
		Vector2(1, 5), Vector2(4, 10), Vector2(7, 3), Vector2(2, 15), Vector2(9, 8)
	]
	for ore_pos in ore_positions:
		var ore_rock := Area2D.new()
		ore_rock.name = "OreRock%d" % (ore_positions.find(ore_pos) + 1)
		ore_rock.position = maze_cell(w, origin, cell, wall, int(ore_pos.x), int(ore_pos.y))
		ore_rock.collision_layer = 0
		ore_rock.collision_mask = 1
		var ore_shape := CollisionShape2D.new()
		ore_shape.name = "CollisionShape2D"
		var ore_circle := CircleShape2D.new()
		ore_circle.radius = 14.0
		ore_shape.shape = ore_circle
		ore_rock.add_child(ore_shape)
		ore_rock.set_script(load("res://scripts/ore_rock.gd"))
		w.add_child(ore_rock)

	for torch in [Vector2(0, 19), Vector2(3, 14), Vector2(7, 10), Vector2(2, 6), Vector2(8, 3), Vector2(5, 0)]:
		var torch_at := maze_cell(w, origin, cell, wall, int(torch.x), int(torch.y))
		Kit.add_patch(w, Rect2(torch_at.x - 4, torch_at.y - 4, 8, 8), Color(0.95, 0.62, 0.22))
	var order := maze_order(w, east, south, cols, rows, Vector2i(0, rows - 1))
	var ladder_cell: Vector2i = order[order.size() - 1]
	var ladder_at := maze_cell(w, origin, cell, wall, ladder_cell.x, ladder_cell.y)
	Kit.add_ladder_mark(w, ladder_at, "Down")
	Kit.add_stairs(w, ladder_at, basement_ladder_pos(w, Kit.BASEMENT_TWO_ORIGIN, Kit.BASEMENT_TWO_ROWS))
	for index in range(10):
		var skeleton: Node = load("res://scenes/skeleton.tscn").instantiate()
		skeleton.name = "BasementSkeleton%d" % (index + 1)
		var near_cell: Vector2i = order[8 + index * 4]
		skeleton.position = maze_cell(w, origin, cell, wall, near_cell.x, near_cell.y)
		w.add_child(skeleton)
	for index in range(10):
		var warrior: Node = load("res://scenes/skeleton_warrior.tscn").instantiate()
		warrior.name = "SkeletonWarrior%d" % (index + 1)
		var far_cell: Vector2i = order[order.size() - 2 - index * 5]
		warrior.position = maze_cell(w, origin, cell, wall, far_cell.x, far_cell.y)
		w.add_child(warrior)

static func add_dungeon_basement_two(w: Node2D) -> void:
	var stone := Color(0.34, 0.34, 0.36)
	var floor_color := Color(0.11, 0.10, 0.12)
	var origin := Kit.BASEMENT_TWO_ORIGIN
	var cell := Kit.MAZE_CELL
	var wall := Kit.MAZE_WALL
	var cols := 20
	var rows := Kit.BASEMENT_TWO_ROWS
	var maze_w := float(cols) * cell + float(cols + 1) * wall
	var maze_h := float(rows) * cell + float(rows + 1) * wall
	Kit.add_patch(w, Rect2(origin.x - 16, origin.y - 16, maze_w + 32, maze_h + 88), Color(0.07, 0.07, 0.08))
	Kit.add_patch(w, Rect2(origin.x, origin.y, maze_w, maze_h), floor_color)
	var maze := carve_maze(w, cols, rows, 41)
	var east: Array = maze.east
	var south: Array = maze.south
	for row in range(rows + 1):
		for col in range(cols):
			var solid := row == 0 or row == rows or not bool(south[row - 1][col])
			if solid:
				Kit.add_wall(w, Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), cell + wall, wall), stone)
	for col in range(cols + 1):
		for row in range(rows):
			var solid := col == 0 or col == cols or not bool(east[row][col - 1])
			if solid:
				Kit.add_wall(w, Rect2(origin.x + col * (cell + wall), origin.y + row * (cell + wall), wall, cell + wall), stone)
	var entrance := maze_cell(w, origin, cell, wall, 0, rows - 1)
	var ladder_at := entrance
	Kit.add_ladder_mark(w, ladder_at, "Up")
	Kit.add_stairs(w, ladder_at, basement_ladder_pos(w, Kit.BASEMENT_ONE_ORIGIN, Kit.BASEMENT_ONE_ROWS))
	for torch in [Vector2(0, 9), Vector2(5, 7), Vector2(10, 4), Vector2(15, 6), Vector2(19, 2), Vector2(8, 1)]:
		var torch_at := maze_cell(w, origin, cell, wall, int(torch.x), int(torch.y))
		Kit.add_patch(w, Rect2(torch_at.x - 4, torch_at.y - 4, 8, 8), Color(0.95, 0.62, 0.22))
	var order := maze_order(w, east, south, cols, rows, Vector2i(0, rows - 1))
	for index in range(10):
		var warrior: Node = load("res://scenes/skeleton_warrior.tscn").instantiate()
		warrior.name = "BasementWarrior%d" % (index + 1)
		var warrior_cell: Vector2i = order[10 + index * 5]
		warrior.position = maze_cell(w, origin, cell, wall, warrior_cell.x, warrior_cell.y)
		w.add_child(warrior)
	for index in range(10):
		var knight: Node = load("res://scenes/skeleton_knight.tscn").instantiate()
		knight.name = "BasementKnight%d" % (index + 1)
		var knight_cell: Vector2i = order[order.size() - 6 - index * 7]
		knight.position = maze_cell(w, origin, cell, wall, knight_cell.x, knight_cell.y)
		w.add_child(knight)

static func basement_ladder_pos(w: Node2D, origin: Vector2, rows: int) -> Vector2:
	return maze_cell(w, origin, Kit.MAZE_CELL, Kit.MAZE_WALL, 0, rows - 1)

static func carve_maze(w: Node2D, cols: int, rows: int, seed_value: int) -> Dictionary:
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

static func maze_order(w: Node2D, east: Array, south: Array, cols: int, rows: int, start: Vector2i) -> Array[Vector2i]:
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

static func add_dungeon_vendor(w: Node2D, at: Vector2) -> void:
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
	w.add_child(vendor)
