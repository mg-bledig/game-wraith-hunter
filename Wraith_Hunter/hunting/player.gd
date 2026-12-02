extends Node3D

const ROOM_CONTROLS = preload("res://hunting/room_controls.gd")
const LOCK_ON_VIBRATION_MS := 400
const ATTACK_DAMAGE := 10.0
const LOW_HEALTH := 50.0

var RECOVER_SEQUENCE := "res://sequences/recover/recover_sequence.tscn"

var vibrated := false
var can_aim := true
var can_capture := true
var is_capturing := false
var new_touch := true
var vibration_end_ms := 0
var room_controls: Node
var capture_rate := 3.0
var health := 100.0
var fainting := false

var fade_out_tween:Tween

var gravity:Vector3
var gyroscope:Vector3

var capturing_original_db:float

@onready var head := $Head
@onready var raycast := $Head/RayCast3D
@onready var raycast_debug := $Head/RayCast3D/RayCastDebug

signal wraith_locked_on


func _ready():
	capturing_original_db = $CapturingSound.volume_db
	# The tutorial uses this WAV as a one-shot, so loop only this player's copy.
	var source := $BreathingSound.stream as AudioStreamWAV
	if source != null:
		var breathing := source.duplicate() as AudioStreamWAV
		breathing.loop_end = roundi(breathing.get_length() * breathing.mix_rate)
		breathing.loop_mode = AudioStreamWAV.LOOP_FORWARD
		$BreathingSound.stream = breathing
	print_debug("[hunt] player ready room=%s health=%s" % [get_parent().scene_file_path, health])
	room_controls = ROOM_CONTROLS.new()
	room_controls.name = "RoomControls"
	room_controls.pause_enabled = get_parent().has_node("GhostSpawner")
	add_child(room_controls)


func _process(delta):	
	gravity   = Input.get_gravity()
	gyroscope = Input.get_gyroscope()
	
	var new_basis = rotate_by_gyro(gyroscope, head.transform.basis, delta).orthonormalized()
	
	if can_aim:
		head.transform.basis = new_basis
	
		# PC controls
		if Input.is_action_pressed("ui_left"):
			head.transform.basis = rotate_by_gyro(Vector3.UP, head.transform.basis, delta).orthonormalized()
		
		if Input.is_action_pressed("ui_right"):
			head.transform.basis = rotate_by_gyro(Vector3.DOWN, head.transform.basis, delta).orthonormalized()
	
	# DEBUG : Simulate screen touch for debugging on PC
#	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
#		_capture()

	if is_capturing:
		_capture()
	
	_update_breathing()


func _physics_process(_delta):
	if not can_aim:
		return
	# DEBUG : Change RayCastDebug color based on whether RayCast3D is colliding
	if _target_wraith() != null:
		raycast_debug.mesh.material.albedo_color = Color.WHITE
		emit_signal("wraith_locked_on")
		if not vibrated:
			vibrated = true
			if OS.has_feature("mobile"):
				vibration_end_ms = Time.get_ticks_msec() + LOCK_ON_VIBRATION_MS
				Input.vibrate_handheld(LOCK_ON_VIBRATION_MS)
			else:
				$VibrateSound.play()
	else:
		vibrated = false
		raycast_debug.mesh.material.albedo_color = Color.YELLOW_GREEN


func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# RoomControls handles native touch, including the practice room.
		if room_controls != null and (OS.has_feature("mobile") or event.device == -1):
			return
		if event.pressed:
			start_capture()
		else:
			end_capture()
	elif event.is_action_pressed("ui_select") and not event.is_echo():
		start_capture()
	elif event.is_action_released("ui_select"):
		end_capture()


func start_capture():
	if can_capture:
		is_capturing = true
		new_touch = true


func end_capture():
	is_capturing = false
	if $CapturingSound.playing:
		_stop_capturing_fade_out()
		fade_out_tween = create_tween().set_parallel(true)
		fade_out_tween.tween_property($CapturingSound, "volume_db", -100.0, 3)
		fade_out_tween.tween_property($CapturingSound, "pitch_scale", 0.1, 3)


func suspend_capture():
	is_capturing = false
	_stop_capturing_fade_out()
	$CapturingSound.stop()
	$MissSound.stop()
	$VibrateSound.stop()
	# Godot 4.0.2's Android template ignores a zero-duration vibration.
	if OS.has_feature("android") and Time.get_ticks_msec() < vibration_end_ms:
		Input.vibrate_handheld(1)
	vibration_end_ms = 0


func _capture():
	var ghost = _target_wraith()
	if ghost != null:
		ghost.capture(capture_rate)
		if not ghost.dying:
			_stop_capturing_fade_out()
			$CapturingSound.volume_db = capturing_original_db
			$CapturingSound.pitch_scale = 1.0
			if not $CapturingSound.playing:
				$CapturingSound.play()
		else:
			# The controller keeps ownership of this press until release.
			is_capturing = false
			$CapturingSound.stop()
	else:
		if $CapturingSound.playing:
			$CapturingSound.stop()
		if (not $MissSound.playing or $MissSound.get_playback_position() >= 0.5) and new_touch:
			$MissSound.play()
			new_touch = false


func _target_wraith() -> Node:
	var collider := raycast.get_collider() as Area3D
	if not is_instance_valid(collider):
		return null
	var ghost = collider.get_parent()
	if ghost != null and ghost.has_method("can_be_captured") and ghost.can_be_captured():
		return ghost
	return null


func _stop_capturing_fade_out():
	if fade_out_tween != null:
		if fade_out_tween.is_running():
			fade_out_tween.stop()
			$CapturingSound.stop()


func rotate_by_gyro(p_gyro, p_basis, p_delta) -> Basis:
	var _rotate = Basis()

	_rotate = _rotate.rotated(p_basis.y, p_gyro.y * p_delta) # yaw
	
	return _rotate * p_basis


func receive_wraith_attack(ghost: Node) -> bool:
	if fainting or get_tree().paused:
		return false
	var before := health
	health = maxf(0.0, health - ATTACK_DAMAGE)
	print_debug("[hunt] attack reason=contact ghost=%s ghost_health=%s capturing=%s player_health=%s->%s" % [
		ghost.get_instance_id(), ghost.health, ghost.being_captured, before, health,
	])
	_update_breathing()
	if health == 0.0:
		fainting = true
		can_aim = false
		can_capture = false
		suspend_capture()
		print_debug("[hunt] fainting ghost=%s; waiting for attack feedback" % ghost.get_instance_id())
	return true


func finish_fainting():
	if fainting:
		print_debug("[hunt] entering recovery")
		Global.goto_scene(RECOVER_SEQUENCE, "player_fainted")


func _update_breathing():
	var low_health := health > 0.0 and health <= LOW_HEALTH
	if low_health and $BreathingSound.stream != null and not $BreathingSound.playing:
		$BreathingSound.play()
		print_debug("[hunt] breathing started health=%s gain=%s" % [health, $BreathingSound.volume_db])
	elif not low_health and $BreathingSound.playing:
		$BreathingSound.stop()
		print_debug("[hunt] breathing stopped health=%s" % health)
