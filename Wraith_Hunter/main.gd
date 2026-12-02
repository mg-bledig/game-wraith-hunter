extends Node3D

const OPENING_SEQUENCE = "res://sequences/opening/opening_sequence.tscn"
const MAIN_MENU = "res://menu/menu.tscn"

func _ready():
	Global.first_playthrough = not Config.config.get("tutorial_completed", false)
	if Config.config.get("initial_setup_completed", false):
		Global.goto_scene(MAIN_MENU, "returning_player")
	else:
		Global.goto_scene(OPENING_SEQUENCE, "startup")
