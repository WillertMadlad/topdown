extends Node2D
## World root ("Main"). Builds the whole map in _ready by delegating to the
## world_*.gd builder modules, then restores a pending save and adds the clock.
##
## Modules (stateless static builders; `w` is always this node):
##   world_kit.gd      shared primitives: geometry/colour constants, drawing helpers, props
##   world_terrain.gd  ground, meadow, roads, west bank, borders, hints
##   world_forest.gd   east forest, edge forest, tree/bush/mushroom art
##   world_dungeon.gd  maze, basement levels, dungeon vendor
##   world_town.gd     house, bed, shop, blacksmith, inn + basement + upstairs
##   world_guild.gd    guild hall, guild hospital, rescuers, quest giver
##
## Add a new area as its own module (or in the closest one) and call it from
## _ready at the point in the build order where it should run. Build order
## matters: later nodes sit on top of earlier ones, and _add_ground moves the
## ground to the back.

const Kit = preload("res://scripts/world_kit.gd")
const Terrain = preload("res://scripts/world_terrain.gd")
const Forest = preload("res://scripts/world_forest.gd")
const Dungeon = preload("res://scripts/world_dungeon.gd")
const Town = preload("res://scripts/world_town.gd")
const Guild = preload("res://scripts/world_guild.gd")

func _ready() -> void:
	Terrain.add_ground(self)
	Terrain.add_meadow(self)
	Terrain.add_roads(self)
	Forest.add_forest(self)
	Terrain.add_west(self)
	Dungeon.add_dungeon_basement(self)
	Dungeon.add_dungeon_basement_two(self)
	Town.add_house(self)
	Town.add_bed(self)
	Town.add_shop(self)
	Town.add_blacksmith(self)
	Town.add_inn(self)
	Town.add_inn_basement(self)
	Town.add_inn_upstairs(self)
	Guild.add_guild_hospital(self)
	Guild.add_guild(self)
	Guild.add_rescuers(self)
	Terrain.add_borders(self)
	Forest.add_edge_forest(self)
	Terrain.add_hint(self)
	Terrain.add_ore_hint(self)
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


func _add_clock() -> void:
	var clock := CanvasLayer.new()
	clock.name = "Clock"
	clock.layer = 9
	clock.set_script(load("res://scripts/clock.gd"))
	add_child(clock)
