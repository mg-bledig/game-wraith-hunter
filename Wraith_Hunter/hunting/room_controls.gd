extends Node

const PAUSE_MENU = preload("res://menu/menu.tscn")
const CHORD_WINDOW_MS := 120
const TAP_DURATION_MS := 260

enum Gesture { IDLE, SINGLE, CAPTURE, CHORD, BLOCKED }

var gesture := Gesture.IDLE
var touches := {}
var primary := -1
var started_ms := 0
var moved := false
var pause_layer: CanvasLayer
var leaving := false
var pause_enabled := true

@onready var player := get_parent()


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta):
	if pause_layer == null and gesture == Gesture.SINGLE and Time.get_ticks_msec() - started_ms >= CHORD_WINDOW_MS:
		_begin_capture()


func _input(event):
	if leaving:
		return
	if pause_enabled and event is InputEventKey and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if not touches.is_empty():
			gesture = Gesture.BLOCKED
		_toggle_pause()
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
		if event is InputEventScreenDrag:
			_update_motion(event.index, event.position)
		elif event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index, event.position)


func _press(index: int, position: Vector2):
	if touches.has(index):
		return
	if touches.is_empty():
		primary = index
		started_ms = Time.get_ticks_msec()
		moved = false
		gesture = Gesture.CAPTURE if pause_layer == null and player.is_capturing else Gesture.SINGLE
	elif gesture == Gesture.SINGLE:
		if not moved and Time.get_ticks_msec() - started_ms < CHORD_WINDOW_MS:
			gesture = Gesture.CHORD
		elif pause_layer == null:
			_begin_capture()
		else:
			gesture = Gesture.BLOCKED
	elif gesture == Gesture.CHORD:
		gesture = Gesture.BLOCKED
	touches[index] = position


func _release(index: int, position: Vector2):
	if not touches.has(index):
		return
	_update_motion(index, position)
	var displacement: Vector2 = position - touches[index]
	touches.erase(index)
	if gesture == Gesture.CAPTURE and index == primary:
		player.end_capture()
		gesture = Gesture.BLOCKED
	if not touches.is_empty():
		return
	var finished := gesture
	gesture = Gesture.IDLE
	var elapsed := Time.get_ticks_msec() - started_ms
	if finished == Gesture.CHORD and elapsed <= TAP_DURATION_MS and pause_enabled:
		_toggle_pause()
	elif finished == Gesture.SINGLE and pause_layer != null:
		var action := SwipeListener.menu_action(displacement, moved, elapsed <= TAP_DURATION_MS)
		if not action.is_empty():
			pause_layer.get_child(0).handle_menu_action(action)
	elif finished == Gesture.SINGLE and pause_layer == null:
		# Preserve a quick single tap's capture attempt after ruling out a chord.
		player.start_capture()
		if player.is_capturing:
			player._capture()
			player.end_capture()


func _update_motion(index: int, position: Vector2):
	if not touches.has(index) or position.distance_to(touches[index]) <= SwipeListener.tap_slop():
		return
	moved = true
	if gesture == Gesture.CHORD:
		gesture = Gesture.BLOCKED
	elif gesture == Gesture.SINGLE and pause_layer == null:
		_begin_capture()


func _begin_capture():
	gesture = Gesture.CAPTURE
	player.start_capture()


func _toggle_pause():
	if pause_layer != null:
		_close_pause_menu()
		return
	player.suspend_capture()
	get_tree().paused = true
	pause_layer = CanvasLayer.new()
	pause_layer.layer = 10
	add_child(pause_layer)
	var menu = PAUSE_MENU.instantiate()
	menu.is_pause_menu = true
	menu.pause_option_selected.connect(_on_pause_option)
	pause_layer.add_child(menu)


func _close_pause_menu():
	pause_layer.hide()
	pause_layer.process_mode = Node.PROCESS_MODE_DISABLED
	pause_layer.queue_free()
	pause_layer = null
	get_tree().paused = false


func _on_pause_option(return_to_menu: bool):
	if return_to_menu:
		leaving = true
		Game.current_level = Game.HALLWAY
		Global.goto_scene("res://menu/menu.tscn", "pause_return_to_menu")
	else:
		if not touches.is_empty():
			gesture = Gesture.BLOCKED
		_close_pause_menu()


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(player):
		touches.clear()
		gesture = Gesture.IDLE
		player.suspend_capture()


func _exit_tree():
	if pause_layer != null:
		get_tree().paused = false
