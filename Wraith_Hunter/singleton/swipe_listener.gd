extends Node

const TAP_SLOP_RATIO := 0.035
const SWIPE_DISTANCE_RATIO := 0.10
const MIN_TAP_SLOP := 14.0
const MIN_SWIPE_DISTANCE := 40.0

var menu_instance_id := 0
var menu_touch_index := -1
var menu_touch_start := Vector2.ZERO
var menu_touch_moved := false


func _input(event):
	var scene := get_tree().current_scene
	if scene == null or not scene.has_method("handle_menu_action"):
		menu_touch_index = -1
		menu_instance_id = 0
		return
	if menu_instance_id != scene.get_instance_id():
		menu_instance_id = scene.get_instance_id()
		menu_touch_index = -1
	if scene.input_locked:
		menu_touch_index = -1
		return

	if event is InputEventScreenTouch and event.pressed and menu_touch_index == -1:
		menu_touch_index = event.index
		menu_touch_start = event.position
		menu_touch_moved = false
	elif (event is InputEventScreenTouch or event is InputEventScreenDrag) and event.index == menu_touch_index:
		var displacement: Vector2 = event.position - menu_touch_start
		menu_touch_moved = menu_touch_moved or displacement.length() > tap_slop()
		if event is InputEventScreenTouch and not event.pressed:
			menu_touch_index = -1
			var action := menu_action(displacement, menu_touch_moved)
			if not action.is_empty():
				scene.handle_menu_action(action)


func tap_slop() -> float:
	return maxf(MIN_TAP_SLOP, _short_edge() * TAP_SLOP_RATIO)


func menu_action(displacement: Vector2, moved: bool, tap_allowed := true) -> String:
	var distance := maxf(MIN_SWIPE_DISTANCE, _short_edge() * SWIPE_DISTANCE_RATIO)
	if absf(displacement.x) >= distance and absf(displacement.x) > absf(displacement.y):
		return "ui_right" if displacement.x < 0.0 else "ui_left"
	if not moved and tap_allowed:
		return "ui_accept"
	return ""


func _short_edge() -> float:
	var size := get_viewport().get_visible_rect().size
	return minf(size.x, size.y)
