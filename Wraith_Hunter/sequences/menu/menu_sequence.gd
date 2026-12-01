extends Node3D

const MAIN_MENU = "res://menu/menu.tscn"


func _ready():
	Game.menu_intro_pending = true
	Global.goto_scene(MAIN_MENU, "show_main_menu")
