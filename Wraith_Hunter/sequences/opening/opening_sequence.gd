extends Node3D


var OPENING_HANDLER
var OPENING_REAPER
var OPENING_WRAITHS

const SETUP_SEQUENCE = "res://sequences/setup/setup_sequence.tscn"

func _ready():
	_load_sounds()
	_start_sequence()


func _start_sequence():
	await get_tree().create_timer(2.0).timeout
	
	
	await Config.play_and_wait($OpeningAudio, OPENING_HANDLER)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($OpeningAudio, OPENING_REAPER)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($OpeningAudio, OPENING_WRAITHS)
	await get_tree().create_timer(1.0).timeout
	
	Global.goto_scene(SETUP_SEQUENCE, "opening_complete")



func _load_sounds():
	OPENING_HANDLER = Config.load_voice("res://audio/setup/%s/OPENING_HANDLER.wav")
	OPENING_REAPER = Config.load_voice("res://audio/setup/%s/OPENING_REAPER.wav")
	OPENING_WRAITHS = Config.load_voice("res://audio/setup/%s/OPENING_WRAITHS.wav")
