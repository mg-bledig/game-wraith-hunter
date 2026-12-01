extends Node3D

enum Behavior {
	IDLE,
	SIDE_TO_SIDE,
	ZIG_ZAG,
	HOMING,
	DYING,
}

@export_enum("Idle", "SideToSide", "ZigZag", "Homing") var default_behavior := 3
@export var health := 100.0
@export var strength := 1.0
@export var homing_speed := .2
@export var side_to_side_speed := 10.0
@export var move_during_capture := false
@export var capture_speed_multiplier := 0.2
@export_range(0, 30, 0.1, "suffix:s", "or_greater") var repeat_time_min := 1.0
@export_range(0, 30, 0.1, "suffix:s", "or_greater") var repeat_time_max := 2.0

var capture_delay := 0.1
var being_captured := false
var dying := false
var attacking := false
var behavior := default_behavior

var growl_fade_out_tween:Tween
var hurt_fade_out_tween:Tween
var player:Node3D
var original_position:Vector3

var growl_sound_1 := preload("res://audio/sound_fx/ghost/creature-growl01.wav")
var growl_sound_2 := preload("res://audio/sound_fx/ghost/creature-growl02.wav")
var growl_sound_3 := preload("res://audio/sound_fx/ghost/creature-growl03.wav")

var growl_sounds := [growl_sound_1, growl_sound_2, growl_sound_3]


@onready var growl_timer := $GrowlTimer
@onready var ghost_emoji := $GhostEmoji


signal died


func _ready():
	# Play the sound if easy difficulty
#	if Config.config.difficulty == Config.Difficulty.EASY:
#		$GrowlSound.play()
	
	# Start the timer for the first time
	growl_timer.wait_time = randf_range(repeat_time_min, repeat_time_max)
	growl_timer.start()
	
	# Find the player
	var player_name := "Player"
	var player_exists := get_parent().has_node(player_name)
	if player_exists:
		player = get_parent().get_node(player_name)
	
	if is_inside_tree():
		original_position = position


func _process(_delta):
	if (health <= 0.0) and not dying:
		die()
	
	if dying:
		$GhostEmoji.modulate = Color.RED
		$GhostEmoji.modulate.a = 0.5
		return
	
	if not being_captured:
		if not dying:
			$GhostEmoji.modulate = Color.WHITE
		if $HurtSound.playing:
			hurt_fade_out_tween = create_tween()
			hurt_fade_out_tween.tween_property($HurtSound, "volume_db", -100, 4)
	
	if $GrowlSound.playing and $GrowlSound.volume_db <= -100.0:
		$GrowlSound.stop()


func _physics_process(delta):
	if dying:
		position.y -= 0.01
		return
	if attacking:
		return
	match behavior:
		Behavior.IDLE:
			pass
		Behavior.SIDE_TO_SIDE:
			_move_side_to_side(delta)
		Behavior.ZIG_ZAG:
			_move_zig_zag(delta)
		Behavior.HOMING:
			_move_home_in(delta)
		_:
			pass


func can_be_captured() -> bool:
	return health > 0.0 and not dying and not attacking


func capture(capture_rate):
	if can_be_captured() and not being_captured:
		being_captured = true
		health = maxf(0.0, health - capture_rate)
		if health == 0.0:
			die()
			return
		
		$GhostEmoji.modulate = Color.YELLOW
		
		# Behavior
		if not move_during_capture:
			behavior = Behavior.IDLE
		
		# Hurt sound
		if hurt_fade_out_tween != null:
			if hurt_fade_out_tween.is_running():
				hurt_fade_out_tween.stop()
		$HurtSound.volume_db = 0.0
		$HurtSound.play()
		
		$CaptureDelayTimer.start(capture_delay)


func die():
	if dying:
		return
	dying = true
	attacking = false
	being_captured = false
	behavior = Behavior.DYING
	growl_timer.stop()
	$CaptureDelayTimer.stop()
	$GrowlSound.stop()
	$HurtSound.stop()
	$AttackSound.stop()
	$CollisionArea.set_deferred("monitoring", false)
	$CollisionArea.set_deferred("monitorable", false)
	$CollisionArea/CollisionShape3D.set_deferred("disabled", true)
	print_debug("[hunt] captured ghost=%s; contact disabled" % get_instance_id())
	$DieSound.play()
	emit_signal("died")


func _move_home_in(delta):
	if player:
		var player_direction = (player.position - position).normalized()
		var _homing_speed = homing_speed
		if being_captured:
			_homing_speed *= capture_speed_multiplier
		global_translate(_homing_speed * player_direction * delta)


# TODO : Update for _physics_process
func _move_side_to_side(_delta):
#	var _tween := get_tree().create_tween()
#	var _left = -10
#	var _right = 10
#	var _duration = 5
#	var _loops = 100
#
#	_tween.tween_property(self, "position", Vector3(_right, position.y, position.z), _duration)
#	_tween.tween_property(self, "position", Vector3(_left, position.y, position.z), _duration)
#
#	_tween.set_loops(_loops)
	pass


func _move_zig_zag(_delta):
	pass


func _on_growl_sound_finished():
	# DEBUG : Reset the color to white
	#ghost_emoji.modulate = Color.WHITE
	pass


func _on_die_sound_finished():
	queue_free()


func _on_growl_timer_timeout():
	if dying:
		return
	if not $GrowlSound.playing:
		# Play the sound
		$GrowlSound.volume_db = 0.0
		$GrowlSound.stream = growl_sounds.pick_random()
		$GrowlSound.play()
		growl_fade_out_tween = create_tween()
		growl_fade_out_tween.tween_property($GrowlSound, "volume_db", -100, $GrowlSound.stream.get_length()/2)
		
		# DEBUG : Change the GhostEmoji text color to green
		#ghost_emoji.modulate = Color.GREEN
	
	# Repeat the timer
	growl_timer.wait_time = randf_range(repeat_time_min, repeat_time_max)
	growl_timer.start()


func _on_capture_delay_timer_timeout():
	being_captured = false
	if not dying: 
		behavior = default_behavior


func _on_collision_area_area_entered(area):
	if not can_be_captured() or not is_instance_valid(player) or area != player.get_node("Area3D"):
		return
	attacking = true
	if not player.receive_wraith_attack(self):
		attacking = false
		return
	$CollisionArea.set_deferred("monitorable", false)
	$AttackSound.play()
	if $AttackSound.playing:
		await $AttackSound.finished
	if dying or not is_instance_valid(player):
		return
	if player.fainting:
		player.finish_fainting()
		return
	position = original_position
	$CollisionArea.monitorable = true
	attacking = false
