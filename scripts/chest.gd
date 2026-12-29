extends Area2D

const Items = preload("res://scripts/items.gd")

const LEATHER := ["leather_helm", "leather_body", "leather_legs", "leather_gloves", "leather_boots"]

var player_near := false
var player: Node
var hint: Label
var lid: Polygon2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = get_parent().get_node("Player")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_look()
	_build_hint()
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if player_near and key.keycode == KEY_E:
		if _blocked():
			return
		_open()
		get_viewport().set_input_as_handled()


func _on_body_entered(body: Node) -> void:
	if body == player:
		player_near = true
		_refresh_hint()


func _on_body_exited(body: Node) -> void:
	if body == player:
		player_near = false
		hint.visible = false


func _blocked() -> bool:
	var combat := get_parent().get_node_or_null("Combat")
	if combat != null and combat.fighting:
		return true
	var menu := get_parent().get_node_or_null("GameMenu")
	if menu != null and menu.open:
		return true
	var stats := get_parent().get_node_or_null("PlayerMenu")
	if stats != null and stats.is_open:
		return true
	for other_name in ["Bed", "Shop", "Inn", "Guild", "DungeonVendor"]:
		var other := get_parent().get_node_or_null(other_name)
		if other != null and other.choosing:
			return true
	return false


func _open() -> void:
	if bool(player.chest_opened):
		hint.text = "The chest is empty."
		hint.visible = true
		return
	var item_id: String = LEATHER[randi() % LEATHER.size()]
	player.bag.append(item_id)
	player.bag.append("relic")
	player.chest_opened = true
	refresh()
	hint.text = "You found %s and the Sealed Relic. The Guild will want it." % Items.display_name(item_id)
	hint.visible = true


func refresh() -> void:
	if lid == null:
		return
	if bool(player.chest_opened):
		lid.position = Vector2(0, -16)
		lid.rotation = -0.7
	else:
		lid.position = Vector2.ZERO
		lid.rotation = 0.0
	_refresh_hint()


func _refresh_hint() -> void:
	if hint == null:
		return
	hint.position = global_position + Vector2(-36, -48)
	if not player_near:
		hint.visible = false
		return
	hint.text = "E  Chest" if not bool(player.chest_opened) else "Empty chest"
	hint.visible = true


func _build_hint() -> void:
	hint = Label.new()
	hint.visible = false
	hint.z_index = 20
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color.WHITE)
	get_parent().add_child(hint)


func _build_look() -> void:
	var body := Polygon2D.new()
	body.color = Color(0.46, 0.28, 0.12)
	body.polygon = PackedVector2Array([
		Vector2(-14, -4), Vector2(14, -4), Vector2(14, 12), Vector2(-14, 12),
	])
	body.z_index = 8
	add_child(body)
	var band := Polygon2D.new()
	band.color = Color(0.78, 0.62, 0.22)
	band.polygon = PackedVector2Array([
		Vector2(-14, 2), Vector2(14, 2), Vector2(14, 5), Vector2(-14, 5),
	])
	band.z_index = 9
	add_child(band)
	lid = Polygon2D.new()
	lid.color = Color(0.58, 0.36, 0.16)
	lid.polygon = PackedVector2Array([
		Vector2(-15, -12), Vector2(15, -12), Vector2(15, -3), Vector2(-15, -3),
	])
	lid.z_index = 9
	add_child(lid)
	var lock := Polygon2D.new()
	lock.color = Color(0.86, 0.72, 0.28)
	lock.polygon = PackedVector2Array([
		Vector2(-3, -2), Vector2(3, -2), Vector2(3, 4), Vector2(-3, 4),
	])
	lock.z_index = 10
	add_child(lock)
