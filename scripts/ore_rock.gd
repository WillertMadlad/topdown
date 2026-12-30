extends Area2D

@export var respawn_hours := 24
@export var drop_id := "iron_ore"

var player_near := false
var depleted := false
var respawn_at := -1
var home := Vector2.ZERO
var body_shape: CircleShape2D
var shape_node: CollisionShape2D


func _ready() -> void:
	home = global_position
	body_shape = CircleShape2D.new()
	body_shape.radius = 14.0
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_get_shape()
	_add_look()


func _get_shape() -> CollisionShape2D:
	if shape_node != null and is_instance_valid(shape_node):
		return shape_node
	for child in get_children():
		if child is CollisionShape2D:
			shape_node = child
			return shape_node
	return null


func _add_look() -> void:
	var rock := Polygon2D.new()
	rock.color = Color(0.34, 0.32, 0.36)
	rock.polygon = PackedVector2Array([
		Vector2(-14, 4), Vector2(-10, -8), Vector2(-1, -13), Vector2(10, -9),
		Vector2(15, 2), Vector2(9, 12), Vector2(-7, 12),
	])
	rock.z_index = 3
	add_child(rock)
	var shine := Polygon2D.new()
	shine.color = Color(0.62, 0.60, 0.68)
	shine.polygon = PackedVector2Array([
		Vector2(-7, -5), Vector2(0, -10), Vector2(7, -5), Vector2(0, -1),
	])
	shine.z_index = 4
	add_child(shine)
	var ore_spot := Polygon2D.new()
	ore_spot.color = Color(0.72, 0.52, 0.26)
	ore_spot.polygon = PackedVector2Array([
		Vector2(4, 2), Vector2(9, 1), Vector2(8, 7), Vector2(3, 6),
	])
	ore_spot.z_index = 4
	add_child(ore_spot)


func _physics_process(delta: float) -> void:
	_try_respawn()


func _try_respawn() -> void:
	if not depleted or respawn_at < 0:
		return
	var player := get_parent().get_node_or_null("Player")
	if player == null or int(player.world_minutes()) < respawn_at:
		return
	depleted = false
	respawn_at = -1
	visible = true
	var shape := _get_shape()
	if shape:
		shape.disabled = false


func respawn_state() -> Dictionary:
	return {
		"depleted": depleted,
		"respawn_at": respawn_at,
	}


func apply_respawn_state(state: Dictionary) -> void:
	respawn_at = int(state.get("respawn_at", -1))
	if not bool(state.get("depleted", false)):
		return
	var player := get_parent().get_node_or_null("Player")
	if player != null and respawn_at >= 0 and int(player.world_minutes()) >= respawn_at:
		respawn_at = -1
		return
	depleted = true
	visible = false
	var shape := _get_shape()
	if shape:
		shape.disabled = true


func _on_body_entered(body: Node) -> void:
	if body == null or body.name != "Player":
		return
	player_near = true
	if depleted:
		return
	var hint := get_parent().get_node_or_null("OreHint")
	if hint:
		hint.visible = true
		hint.text = "E  Mine"
		hint.position = global_position + Vector2(0, -40)


func _on_body_exited(body: Node) -> void:
	if body == null or body.name != "Player":
		return
	player_near = false
	var hint := get_parent().get_node_or_null("OreHint")
	if hint:
		hint.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if not player_near:
		return
	if key.keycode == KEY_E:
		if depleted:
			return
		var player := get_parent().get_node("Player")
		var combat := get_parent().get_node_or_null("Combat")
		if combat != null and combat.fighting:
			return
		var menu := get_parent().get_node_or_null("GameMenu")
		if menu != null and menu.open:
			return
		var stats := get_parent().get_node_or_null("PlayerMenu")
		if stats != null and stats.is_open:
			return
		var bed := get_parent().get_node_or_null("Bed")
		if bed != null and bed.choosing:
			return
		var inn := get_parent().get_node_or_null("Inn")
		if inn != null and inn.choosing:
			return
		var guild := get_parent().get_node_or_null("Guild")
		if guild != null and guild.choosing:
			return
		var vendor := get_parent().get_node_or_null("DungeonVendor")
		if vendor != null and vendor.choosing:
			return
		var shop := get_parent().get_node_or_null("Shop")
		if shop != null and shop.choosing:
			return
		var smith := get_parent().get_node_or_null("Blacksmith")
		if smith != null and smith.choosing:
			return
		var hint := get_parent().get_node_or_null("OreHint")
		if hint:
			hint.visible = false
		_mine(player)
		get_viewport().set_input_as_handled()


func _mine(player: Node) -> void:
	depleted = true
	visible = false
	player_near = false
	var hint := get_parent().get_node_or_null("OreHint")
	if hint:
		hint.visible = false
	var shape := _get_shape()
	if shape:
		shape.disabled = true
	respawn_at = int(player.world_minutes()) + respawn_hours * 60
	var mining_game: CanvasLayer = preload("res://scripts/mining_minigame.gd").new()
	add_child(mining_game)
	mining_game.finished.connect(func(score: int) -> void:
		if score >= 0:
			var mining_exp_gain := maxi(1, int(round(float(score) * 0.5)))
			var levels_gained: int = player.gain_mining_experience(mining_exp_gain)
			if levels_gained > 0:
				var log := get_parent().get_node_or_null("Combat")
				if log and log.has_method("_log"):
					log._log("Mining level up to %d!" % player.mining_level)
			var skill_per_level: float = preload("res://scripts/items.gd").ore_skill_per_level(drop_id)
			var mining_skill_score := minf(float(player.mining_level) * skill_per_level, 100.0)
			var ore_quality := int(round(0.90 * float(score) + 0.30 * mining_skill_score))
			ore_quality = clampi(ore_quality, 0, 100)
			var ore_string: String = preload("res://scripts/items.gd").make_item_string(drop_id, ore_quality)
			player.bag.append(ore_string)
			var item: Dictionary = preload("res://scripts/items.gd").get_item(drop_id)
			var log := get_parent().get_node_or_null("Combat")
			if log and log.has_method("_log"):
				log._log("Mined %s." % item.get("name", drop_id))
		else:
			var log := get_parent().get_node_or_null("Combat")
			if log and log.has_method("_log"):
				log._log("Mining cancelled.")
		mining_game.queue_free()
	)
	mining_game.start(global_position, drop_id, int(player.mining_level))