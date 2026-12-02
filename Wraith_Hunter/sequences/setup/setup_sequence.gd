extends Node3D

const MENU_SEQUENCE = "res://sequences/menu/menu_sequence.tscn"
const MAIN_MENU = "res://menu/menu.tscn"
const WRAITH_GROWL = preload("res://audio/sound_fx/ghost/creature-growl01.wav")
const LEFT := Vector3(-20, 0, 0)
const RIGHT := Vector3(20, 0, 0)

var waiting_for_side := false
var chosen_side := Vector3.ZERO

signal side_chosen


func _ready():
	_start_sequence()


func _start_sequence():
	await get_tree().create_timer(3.0).timeout
	await _play_instruction("SETUP_SOUND_CHECK")
	await _play_instruction("SETUP_CHAIR")
	await _play_instruction("SETUP_CALIBRATION")
	if OS.has_feature("mobile"):
		await _play_instruction("TEL_TUTORIAL_ORIENTATION_PHONE")
	await _play_instruction("SETUP_BINAURAL")

	var expected_side: Vector3 = [LEFT, RIGHT].pick_random()
	waiting_for_side = true
	$SetupAudio.position = expected_side
	$SetupAudio.stream = WRAITH_GROWL
	while chosen_side != expected_side:
		$SetupAudio.play()
		await side_chosen
	waiting_for_side = false
	$SetupAudio.stop()
	$SetupAudio.position = Vector3.ZERO

	await get_tree().create_timer(1.0).timeout
	await _play_instruction("SETUP_COMPLETE")
	if Config.config.get("initial_setup_completed", false):
		Global.goto_scene(MAIN_MENU, "recalibration_complete")
	else:
		Config.config.initial_setup_completed = true
		Config.save_config()
		Global.goto_scene(MENU_SEQUENCE, "calibration_complete")


func _play_instruction(cue: String):
	var stream := Config.load_voice("res://audio/setup/%s/" + cue + ".wav")
	await Config.play_and_wait($SetupAudio, stream)
	await get_tree().create_timer(1.0).timeout


func _input(event):
	if not waiting_for_side:
		return
	if event is InputEventScreenTouch and not event.pressed:
		var middle := get_viewport().get_visible_rect().size.x / 2
		chosen_side = LEFT if event.position.x <= middle else RIGHT
	elif event.is_action_released("ui_left"):
		chosen_side = LEFT
	elif event.is_action_released("ui_right"):
		chosen_side = RIGHT
	else:
		return
	get_viewport().set_input_as_handled()
	side_chosen.emit()
