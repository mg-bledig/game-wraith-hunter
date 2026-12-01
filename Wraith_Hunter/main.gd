extends Node3D

const OPENING_SEQUENCE = "res://sequences/opening/opening_sequence.tscn"

func _ready():
	Global.goto_scene(OPENING_SEQUENCE, "startup")
