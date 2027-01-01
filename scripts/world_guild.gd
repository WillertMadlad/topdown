extends RefCounted
## The guild: guild hall, guild hospital, rescuers and the quest giver.

const Kit = preload("res://scripts/world_kit.gd")

static func add_guild(w: Node2D) -> void:
	var bounds := Rect2(796, 214, 162, 276)
	var wall := Color(0.34, 0.40, 0.52)
	Kit.add_planks(w, Rect2(814, 232, 126, 222))
	Kit.add_wall(w, Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 18), wall)
	Kit.add_wall(w, Rect2(bounds.position.x, 232, 18, 222), wall)
	Kit.add_wall(w, Rect2(bounds.position.x + bounds.size.x - 18, 232, 18, 222), wall)
	Kit.add_wall(w, Rect2(bounds.position.x, 454, 52, 18), wall)
	Kit.add_wall(w, Rect2(904, 454, 54, 18), wall)
	Kit.add_window(w, Vector2(852, 214))
	Kit.add_patch(w, Rect2(822, 244, 28, 40), Color(0.22, 0.28, 0.42))
	Kit.add_patch(w, Rect2(828, 254, 16, 10), Color(0.82, 0.68, 0.28))
	Kit.add_patch(w, Rect2(868, 250, 62, 36), Color(0.36, 0.24, 0.16))
	Kit.add_patch(w, Rect2(874, 256, 50, 24), Color(0.86, 0.80, 0.64))
	Kit.add_patch(w, Rect2(828, 310, 52, 20), Color(0.40, 0.26, 0.16))
	Kit.add_patch(w, Rect2(828, 360, 52, 20), Color(0.40, 0.26, 0.16))
	Kit.add_rug(w, Rect2(840, 400, 72, 44))
	Kit.add_plant(w, Vector2(910, 330))
	Kit.add_keeper(w, Vector2(890, 280), "guild")
	add_quest_giver(w, Vector2(890, 278))
	Kit.add_signpost(w, Vector2(908, 478), "GUILD")
	var guild := Area2D.new()
	guild.name = "Guild"
	guild.position = Vector2(877, 380)
	guild.collision_layer = 0
	guild.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(110, 80)
	shape_node.shape = shape
	guild.add_child(shape_node)
	guild.set_script(load("res://scripts/guild.gd"))
	w.add_child(guild)

static func add_guild_hospital(w: Node2D) -> void:
	var wall := Color(0.34, 0.40, 0.52)
	Kit.add_planks(w, Rect2(840, 2500, 360, 260))
	Kit.add_wall(w, Rect2(822, 2482, 396, 18), wall)
	Kit.add_wall(w, Rect2(822, 2482, 18, 296), wall)
	Kit.add_wall(w, Rect2(1200, 2482, 18, 296), wall)
	Kit.add_wall(w, Rect2(822, 2760, 108, 18), wall)
	Kit.add_wall(w, Rect2(1038, 2760, 180, 18), wall)
	Kit.add_patch(w, Rect2(880, 2524, 76, 104), Color(0.72, 0.68, 0.62))
	Kit.add_patch(w, Rect2(884, 2528, 68, 18), Color(0.94, 0.94, 0.92))
	Kit.add_patch(w, Rect2(884, 2546, 68, 76), Color(0.78, 0.84, 0.88))
	Kit.add_patch(w, Rect2(884, 2546, 68, 5), Color(0.60, 0.74, 0.84))
	Kit.add_patch(w, Rect2(1100, 2524, 76, 104), Color(0.72, 0.68, 0.62))
	Kit.add_patch(w, Rect2(1104, 2528, 68, 18), Color(0.94, 0.94, 0.92))
	Kit.add_patch(w, Rect2(1104, 2546, 68, 76), Color(0.78, 0.84, 0.88))
	Kit.add_patch(w, Rect2(1104, 2546, 68, 5), Color(0.60, 0.74, 0.84))
	Kit.add_patch(w, Rect2(1010, 2556, 56, 22), Color(0.42, 0.28, 0.18))
	Kit.add_keeper(w, Vector2(1036, 2536), "nurse")
	Kit.add_stairs_mark(w, Vector2(978, 2720), "Exit")
	Kit.add_stairs(w, Vector2(978, 2720), Vector2(877, 490))
	var sign := Label.new()
	sign.text = "GUILD HOSPITAL"
	sign.position = Vector2(930, 2800)
	sign.z_index = 5
	sign.add_theme_font_size_override("font_size", 18)
	sign.add_theme_color_override("font_color", Color(0.86, 0.78, 0.58))
	w.add_child(sign)
	var hospital := Area2D.new()
	hospital.name = "GuildHospital"
	hospital.position = Vector2(1020, 2630)
	hospital.collision_layer = 0
	hospital.collision_mask = 1
	hospital.set_script(load("res://scripts/guild_hospital.gd"))
	hospital.set("bed_position", Vector2(920, 2590))
	w.add_child(hospital)

static func add_rescuers(w: Node2D) -> void:
	add_rescuer(w, Vector2(150, 222), "mira")
	add_rescuer(w, Vector2(262, 222), "jax")
	add_rescuer(w, Vector2(876, 520), "bram")

static func add_rescuer(w: Node2D, at: Vector2, rescuer_id: String) -> void:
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
	w.add_child(rescuer)
	Kit.add_keeper(w, at, "rescuer_%s" % rescuer_id)

static func add_quest_giver(w: Node2D, at: Vector2) -> void:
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
	w.add_child(giver)
