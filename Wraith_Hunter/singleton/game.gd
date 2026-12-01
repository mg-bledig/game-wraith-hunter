extends Node

const HALLWAY = "res://levels/hallway.tscn"
const KITCHEN = "res://levels/kitchen.tscn"
const BEDROOM = "res://levels/bedroom.tscn"
const BATHROOM = "res://levels/bathroom.tscn"
const ROOMS = [HALLWAY, KITCHEN, BEDROOM, BATHROOM]
const RECOVER = "res://sequences/recover/recover_sequence.tscn"
const VICTORY = "res://sequences/victory/victory.tscn"

var current_level := HALLWAY

# Flags
var tutorial_from_menu := false
var menu_intro_pending := false


func next_level(completed_room: String):
	var index := ROOMS.find(completed_room)
	if index < 0 or completed_room != current_level or Global.scene_change_pending:
		return
	var reason := completed_room.get_file().get_basename() + "_cleared"
	if index == ROOMS.size() - 1:
		print_debug("[hunt] room cleared room=%s; campaign complete" % completed_room)
		Global.goto_scene(VICTORY, reason)
		return
	current_level = ROOMS[index + 1]
	print_debug("[hunt] room cleared room=%s next=%s" % [completed_room, current_level])
	Global.goto_scene(current_level, reason)


func play_campaign_cue(audio: AudioStreamPlayer, cue: String):
	var voice := Config.load_voice("res://audio/game/%s/" + cue + ".wav", false)
	if voice == null:
		print_debug("[campaign] cue unavailable cue=%s language=%s" % [cue, Config.config.language])
		return
	print_debug("[campaign] playing cue=%s" % voice.resource_path)
	await Config.play_and_wait(audio, voice)
