extends Node3D

var TUTORIAL_AIM
var TUTORIAL_CAPTURE_END
var TUTORIAL_CAPTURE_READY
var TUTORIAL_CAPTURE_START
var TUTORIAL_LOW_HEALTH_1
var TUTORIAL_PAUSE
var TUTORIAL_LOW_HEALTH_3
var TUTORIAL_WRAITH
var TUTORIAL_WRAITH_ATTACK_1
var TUTORIAL_WRAITH_ATTACK_2
var TUTORIAL_WRAITH_MOVE

# SFX
var WRAITH_GROWL
var WRAITH_ATTACK
var LOW_HEALTH

# Flags
var aim_success := false
var screen_touched := false
var ghost_dead := false

var MAIN_MENU := "res://menu/menu.tscn"

const GHOST = preload("res://hunting/ghost.tscn") 
var ghost

# Sequence
# 1. Play WRAITH_GROWL
# 2. Play TUTORIAL_WRAITH
# 3. Play TUTORIAL_AIM
# 4. Wait for aim_success == true
# 5. Play TUTORIAL_CAPTURE_READY
# 6. Play TUTORIAL_CAPTURE_START
# 7. Wait for screen_touched == true
# 8. Wait for ghost_dead == true
# 9. Play TUTORIAL_CAPTURE_END
# 10. Play TUTORIAL_WRAITH_ATTACK_1
# 11. Play WRAITH_ATTACK, TUTORIAL_WRAITH_ATTACK_2
# 12. Play TUTORIAL_LOW_HEALTH, low health sfx, low health vibration
# 13. Play TUTORIAL_WRAITH_MOVE


func _ready():
	_load_sounds()
	
	# Create a ghost
	var spawn_position = Vector3(0, 0, randf_range(-9, 9))
	if spawn_position.z <= 2 and spawn_position.z >= -2:
		spawn_position.z = -8
	ghost = _spawn_ghost()
	ghost.set_process(false)
	ghost.behavior = ghost.Behavior.IDLE
	ghost.default_behavior = ghost.Behavior.IDLE
	ghost.original_position = spawn_position
	ghost.position = spawn_position
	
	
	_start_sequence()


func _start_sequence():
	$Player.can_aim = false
	$Player.can_capture = false
	await ghost.ready
	ghost.get_node("GrowlTimer").stop()
	
	_play_sound(WRAITH_GROWL)
	await get_tree().create_timer(2.0).timeout
	$TutorialAudio.stop()
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_WRAITH)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_AIM)
	await get_tree().create_timer(1.0).timeout
	
	$Player.can_aim = true
	ghost._on_growl_timer_timeout()
	await $Player.wraith_locked_on
	$Player.can_aim = false
	ghost.get_node("GrowlTimer").stop()
	ghost.get_node("GrowlSound").stop()
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_CAPTURE_READY)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_CAPTURE_START)
	await get_tree().create_timer(1.0).timeout
	
	$Player.can_capture = true
	ghost.set_process(true)
	await ghost.died
	$Player.can_capture = false
	$Player.suspend_capture()
	if ghost.get_node("DieSound").playing:
		await ghost.tree_exited
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_CAPTURE_END)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_WRAITH_ATTACK_1)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, WRAITH_ATTACK)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_WRAITH_ATTACK_2)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_LOW_HEALTH_1)
	#await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, LOW_HEALTH)
	await get_tree().create_timer(1.0).timeout
	
#	_play_sound(TUTORIAL_LOW_HEALTH_2)
#	await $TutorialAudio.finished
#	await get_tree().create_timer(1.0).timeout
#
#	Input.vibrate_handheld(400)
#	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_LOW_HEALTH_3)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_WRAITH_MOVE)
	await get_tree().create_timer(1.0).timeout
	
	await Config.play_and_wait($TutorialAudio, TUTORIAL_PAUSE)
	Global.first_playthrough = false
	if not Config.config.get("tutorial_completed", false):
		Config.config.tutorial_completed = true
		Config.save_config()
	if Game.tutorial_from_menu:
		Game.tutorial_from_menu = false
		Global.goto_scene(MAIN_MENU, "tutorial_replay_complete")
	else:
		Global.goto_scene(Game.current_level, "tutorial_complete")


func _play_sound(stream, volume:float = 1.0):
	if volume != 1.0:
		$TutorialAudio.volume_db = volume
	if $TutorialAudio.playing:
		$TutorialAudio.stop()
	$TutorialAudio.stream = stream
	$TutorialAudio.play()


func _spawn_ghost():
	var _ghost = GHOST.instantiate()
	call_deferred("add_child", _ghost)
	return _ghost


func _load_sounds():
	TUTORIAL_AIM = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_AIM.wav")
	TUTORIAL_CAPTURE_END = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_CAPTURE_END.wav")
	TUTORIAL_CAPTURE_READY = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_CAPTURE_READY.wav")
	TUTORIAL_CAPTURE_START = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_CAPTURE_START.wav")
	TUTORIAL_LOW_HEALTH_1 = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_LOW_HEALTH_1.wav")
	# The archived French pause instruction describes an obsolete gesture.
	if Config.config.language == "en":
		TUTORIAL_PAUSE = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_PAUSE.wav", false)
	TUTORIAL_LOW_HEALTH_3 = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_LOW_HEALTH_3.wav")
	TUTORIAL_WRAITH = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_WRAITH.wav")
	TUTORIAL_WRAITH_ATTACK_1 = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_WRAITH_ATTACK_1.wav")
	TUTORIAL_WRAITH_ATTACK_2 = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_WRAITH_ATTACK_2.wav")
	TUTORIAL_WRAITH_MOVE = Config.load_voice("res://audio/tutorial/%s/TUTORIAL_WRAITH_MOVE.wav")

	# SFX
	WRAITH_GROWL = load("res://audio/sound_fx/ghost/creature-growl01.wav")
	WRAITH_ATTACK = load("res://audio/sound_fx/ghost/Monster_Roar_2.wav")
	LOW_HEALTH = load("res://audio/sound_fx/player/human-breathingrapid01.wav") #TODO change to heartbeat
