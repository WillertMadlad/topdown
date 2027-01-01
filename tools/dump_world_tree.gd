extends SceneTree
## Regression helper: boots scenes/main.tscn, waits a few frames, and dumps the
## node tree (name, class, position, z, script, layer...) as text.
## Use it to prove a world refactor did not change what gets built:
##
##   GODOT="C:/Users/Erik/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe"
##   "$GODOT" --headless --path . --script res://tools/dump_world_tree.gd -- before.txt
##   ...make your change...
##   "$GODOT" --headless --path . --script res://tools/dump_world_tree.gd -- after.txt
##   diff before.txt after.txt
##
## Exit code 0; the dump path is the last argument (default user://world_tree.txt).

var _frames := 0
var _inst: Node
var _out_path := "user://world_tree.txt"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out_path = args[args.size() - 1]
	var scene: PackedScene = load("res://scenes/main.tscn")
	_inst = scene.instantiate()
	root.add_child(_inst)

func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 4:
		return false
	var out: PackedStringArray = []
	_dump(_inst, 0, out)
	var f := FileAccess.open(_out_path, FileAccess.WRITE)
	if f == null:
		push_error("cannot write dump to %s" % _out_path)
		return true
	f.store_string("\n".join(out))
	f.close()
	print("dumped %d nodes to %s" % [out.size(), _out_path])
	return true

func _dump(node: Node, depth: int, out: PackedStringArray) -> void:
	var parts: PackedStringArray = [node.get_class(), String(node.name)]
	var sc: Script = node.get_script()
	if sc != null:
		parts.append("script=" + sc.resource_path)
	if node is Node2D:
		parts.append("pos=%s" % str((node as Node2D).position))
		parts.append("z=%d" % (node as Node2D).z_index)
	if node is CanvasLayer:
		parts.append("layer=%d" % (node as CanvasLayer).layer)
	if node is Label:
		parts.append("visible=%s" % str((node as Label).visible))
	if node is CollisionObject2D:
		parts.append("layer_bits=%d" % (node as CollisionObject2D).collision_layer)
	out.append("  ".repeat(depth) + " ".join(parts))
	for c in node.get_children():
		_dump(c, depth + 1, out)
