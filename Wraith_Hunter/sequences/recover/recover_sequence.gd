extends Node3D


var RECOVER_FAINT := Config.load_voice("res://audio/game/%s/RECOVER_FAINT.wav")
var FALL := load("res://audio/sound_fx/player/fall.wav")

var CURRENT_LEVEL := Game.current_level


func _ready():
	_start_sequence()


func _start_sequence():
	var reason := Global.transition_reason
	print_debug("[recovery] started reason=%s return=%s" % [reason, CURRENT_LEVEL])
	await Config.play_and_wait($RecoverAudio, FALL)
	await get_tree().create_timer(3.0).timeout

	var voice_path: String = RECOVER_FAINT.resource_path if RECOVER_FAINT != null else "<missing>"
	print_debug("[recovery] narration=%s reason=%s" % [voice_path, reason])
	await Config.play_and_wait($RecoverAudio, RECOVER_FAINT)
	await get_tree().create_timer(1.0).timeout
	
	# TODO Open door sound ?
	
	Global.goto_scene(CURRENT_LEVEL, "recovery_complete:" + reason)
