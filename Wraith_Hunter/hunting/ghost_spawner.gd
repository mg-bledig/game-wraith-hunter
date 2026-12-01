extends Node3D


const GHOST = preload("res://hunting/ghost.tscn") 

var ghosts_left := 3

var ghost


func _ready():
	var room := get_parent().scene_file_path
	if room in Game.ROOMS:
		set_process(false)
		var cue := "ROOM_ENTRY_" + room.get_file().get_basename().to_upper()
		await Game.play_campaign_cue($CampaignAudio, cue)
		set_process(true)


func _process(_delta):
	if Global.scene_change_pending or is_instance_valid(ghost):
		return

	if ghosts_left == 0:
		set_process(false)
		var room := get_parent().scene_file_path
		print_debug("[hunt] final capture effect finished room=%s" % room)
		if room in Game.ROOMS:
			await Game.play_campaign_cue($CampaignAudio, "ROOM_DONE")
			Game.next_level(room)
		return

	var spawn_position = Vector3(randf_range(-10, 10), 0, 0)
	ghost = _spawn_ghost(spawn_position)


func _on_wraith_captured():
	ghosts_left -= 1


func _spawn_ghost(_position):
	var _ghost = GHOST.instantiate()
	_ghost.position = _position
	_ghost.died.connect(_on_wraith_captured, CONNECT_ONE_SHOT)
	match Config.config.difficulty:
		"normal":
			_ghost.homing_speed = .3
		"hard":
			_ghost.homing_speed = .4
			_ghost.move_during_capture = true
	get_parent().add_child(_ghost)
	return _ghost
