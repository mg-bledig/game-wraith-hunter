extends Node

var current_scene: Node
var first_playthrough := true
var scene_change_pending := false
var transition_reason := ""


func goto_scene(path: String, reason: String):
	if scene_change_pending:
		print_debug("[scene] skipped destination=%s reason=%s; transition pending" % [path, reason])
		return
	scene_change_pending = true
	# Input and physics callbacks must finish before their scene is freed.
	call_deferred("_deferred_goto_scene", path, reason)


func _deferred_goto_scene(path: String, reason: String):
	var scene := ResourceLoader.load(path) as PackedScene
	if scene == null:
		scene_change_pending = false
		push_error("[scene] cannot load %s reason=%s" % [path, reason])
		return
	var tree := get_tree()
	var source := "<none>"
	if is_instance_valid(tree.current_scene):
		source = tree.current_scene.scene_file_path
		tree.current_scene.free()
	print_debug("[scene] entering from=%s to=%s reason=%s" % [source, path, reason])
	current_scene = scene.instantiate()
	transition_reason = reason
	scene_change_pending = false
	tree.root.add_child(current_scene)
	tree.current_scene = current_scene
	print_debug("[scene] entered %s reason=%s" % [path, reason])
