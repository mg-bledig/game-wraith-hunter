extends Control

## Constructs and manages menus from dictionaries.
##
## Menus are stored in the [member menus] [Dictionary]. Each menu is an [Array]
## of [Dictionary] elements describing each menu item. A menu item contains the
## following key values :
## [br]- string : The text used by the [Label]s : LeftLabel, CenterLabel, and
## RightLabel.
## [br]- audio : The path to the audio used to describe the menu item. The
## [code]%s[/code] is replaced by the language setting (e.g. "en", "fr").
## [br]- sound : See [enum MenuItemSound].
## [br]- action : A [Dictionary] with the following key values :
## [br]    - type : See [enum MenuActionType].
## [br]    - args : A simple value or an [Array] containing the arguments for 
## the method called by the behavior defined by the [enum MenuActionType].


## Menu items can emit different sounds.
enum MenuItemSound {
	CONFIRM, ## Plays the confirm sound effect on action.
	CANCEL, ## Plays the cancel sound effect on action.
	SLIDER, ## Plays a sound when the slider is moved.
}

## The action that will be executed by interacting with the button. 
enum MenuActionType {
	START_HUNT, ## Starts a new hunt and runs the tutorial on the first visit.
	CHANGE_MENU, ## Changes to a different menu.
	CHANGE_SCENE, ## Changes to another scene.
	CHANGE_LANGUAGE, ## Changes the language of the game.
	CHANGE_DIFFICULTY, ## Changes the difficulty of the game.
	VOLUME_SLIDE, ## Changes the volume of a specific sound.
	PAUSE_OPTION, ## Signals the hunting room's pause controller.
	RECALIBRATE, ## Runs audio calibration again.
}

signal pause_option_selected(return_to_menu: bool)

var is_pause_menu := false
var pause_options: Array[Dictionary] = [
	{
		"string": "RESUME_HUNTING",
		"audio": "res://audio/menu/%s/PAUSE_PLAY.wav",
		"sound": MenuItemSound.CONFIRM,
		"action": {"type": MenuActionType.PAUSE_OPTION, "args": false},
	},
	{
		"string": "RETURN_MAIN_MENU",
		"audio": "res://audio/menu/%s/PAUSE_MENU.wav",
		"sound": MenuItemSound.CANCEL,
		"action": {"type": MenuActionType.PAUSE_OPTION, "args": true},
	},
]

## The tutorial sequence teaches the player how to play.
const TUTORIAL_SEQUENCE = "res://sequences/tutorial/tutorial_sequence.tscn"
const SETUP_SEQUENCE = "res://sequences/setup/setup_sequence.tscn"

var main_menu:Array[Dictionary] = [
	{
		"string" : "PLAY",
		"audio" : "res://audio/menu/%s/MENU_STARTGAME.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.START_HUNT,
		}
	},
	{
		"string" : "SETTINGS",
		"audio" : "res://audio/menu/%s/MENU_SETTINGS_Prise2.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "settings",
		},
	},
]

var settings:Array[Dictionary] = [
	{
		"string" : "TUTORIAL",
		"audio" : "res://audio/menu/%s/MENU_RESTART_TUTORIAL.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_SCENE,
			"args" : TUTORIAL_SEQUENCE,
		}
	},
	{
		"string" : "LANGUAGE",
		"audio" : "res://audio/menu/%s/LANGUAGE_MENU.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "language",
		}
	},
	{
		"string" : "SOUNDS",
		"audio" : "res://audio/menu/%s/MENU_SOUNDS.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "sounds",
		}
	},
	{
		"string" : "DIFFICULTY",
		"audio" : "res://audio/menu/%s/MENU_DIFFICULTY.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "difficulty",
		}
	},
	{
		"string": "RECALIBRATE",
		"audio": "res://audio/menu/%s/MENU_RECALIBRATE.wav",
		"sound": MenuItemSound.CONFIRM,
		"action": {"type": MenuActionType.RECALIBRATE},
	},
	{
		"string" : "BACK",
		"audio" : "res://audio/menu/%s/BACK_PREVIOUS_MENU.wav",
		"sound" : MenuItemSound.CANCEL,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "main_menu",
		},
	}
]

var language:Array[Dictionary] = [
	{
		"string" : "FRENCH",
		"audio" : "res://audio/menu/%s/FRENCH.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_LANGUAGE,
			"args" : "fr",
		},
	},
	{
		"string" : "ENGLISH",
		"audio" : "res://audio/menu/%s/ENGLISH.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_LANGUAGE,
			"args" : "en",
		},
	},
	{
		"string" : "BACK",
		"audio" : "res://audio/menu/%s/BACK_PREVIOUS_MENU.wav",
		"sound" : MenuItemSound.CANCEL,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "settings",
		},
	},
]

var sounds:Array[Dictionary] = [
	{
		"string" : "ENVIRONMENT",
		"audio" : "res://audio/menu/%s/MENU_SOUNDS_ENVIRONMENT.wav",
		"sound" : MenuItemSound.SLIDER,
		"action" : {
			"type" : MenuActionType.VOLUME_SLIDE,
			"args" : "environment"
		},
	},
	{
		"string" : "VOICE",
		"audio" : "res://audio/menu/%s/MENU_SOUNDS_VOICE.wav",
		"sound" : MenuItemSound.SLIDER,
		"action" : {
			"type" : MenuActionType.VOLUME_SLIDE,
			"args" : "voice"
		},
	},
	{
		"string" : "MUSIC",
		"audio" : "res://audio/menu/%s/MENU_SOUNDS_MUSIC.wav",
		"sound" : MenuItemSound.SLIDER,
		"action" : {
			"type" : MenuActionType.VOLUME_SLIDE,
			"args" : "music"
		},
	},
	{
		"string" : "ENEMIES",
		"audio" : "res://audio/menu/%s/MENU_SOUNDS_GHOST.wav",
		"sound" : MenuItemSound.SLIDER,
		"action" : {
			"type" : MenuActionType.VOLUME_SLIDE,
			"args" : "enemies"
		},
	},
	{
		"string" : "BACK",
		"audio" : "res://audio/menu/%s/BACK_PREVIOUS_MENU.wav",
		"sound" : MenuItemSound.CANCEL,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "settings",
		},
	},
]

var difficulty:Array[Dictionary] = [
	{
		"string" : "EASY",
		"audio" : "res://audio/menu/%s/MENU_DIFFICULTY_EASY.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_DIFFICULTY,
			"args" : "easy",
		},
	},
	{
		"string" : "NORMAL",
		"audio" : "res://audio/menu/%s/MENU_DIFFICULTY_NORMAL.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_DIFFICULTY,
			"args" : "normal",
		},
	},
	{
		"string" : "HARD",
		"audio" : "res://audio/menu/%s/MENU_DIFFICULTY_HARD.wav",
		"sound" : MenuItemSound.CONFIRM,
		"action" : {
			"type" : MenuActionType.CHANGE_DIFFICULTY,
			"args" : "hard",
		},
	},
	{
		"string" : "BACK",
		"audio" : "res://audio/menu/%s/BACK_PREVIOUS_MENU.wav",
		"sound" : MenuItemSound.CANCEL,
		"action" : {
			"type" : MenuActionType.CHANGE_MENU,
			"args" : "settings",
		},
	},
]

## Dictionary of all the menus.
var menus:Dictionary = {
	"main_menu" : main_menu,
	"settings" : settings, 
	"language" : language, 
	"sounds" : sounds, 
	"difficulty" : difficulty,
}

## The current menu.
var current_menu:Array[Dictionary] = main_menu
## The current selection.
var current_selection:int = 0
var input_locked := false
var announcement_revision := 0

## The label representing the currently selected item.
@onready var center_label:Label = %CenterLabel
## The label representing the item on the left of the currently selected item.
@onready var left_label:Label = %LeftLabel
## The label representing the item on the right of the currently selected item.
@onready var right_label:Label = %RightLabel


func _ready():
	if is_pause_menu:
		current_menu = pause_options
	_set_labels()
	if not is_pause_menu and Game.menu_intro_pending:
		Game.menu_intro_pending = false
		input_locked = true
		await _play_menu_instructions()
		input_locked = false
	_play_audio()


func _play_menu_instructions():
	if Config.config.language == "en":
		var instructions := Config.load_voice("res://audio/menu/%s/MENU_NAVIGATION_TUTORIAL.wav", false)
		if instructions != null:
			await Config.play_and_wait($Audio, instructions)
			return
	# The older French menu recording teaches different gestures.
	await Config.play_and_wait($Audio, preload("res://audio/tutorial/fr/TEL_TUTORIAL_NAVIGATION_MENU_SWIPE.wav"))
	await Config.play_and_wait($Audio, preload("res://audio/tutorial/fr/TEL_TUTORIAL_NAVIGATION_MENU_CLIC.wav"))


## Called when there is an input event.[br]
## Keyboard controls include :[br]
##   - ui_left : calls the _previous function.[br]
##   - ui_right : calls the _next function.[br]
##   - ui_select or ui_accept : interpret the action for the currently selected item.
func _input(event) -> void:
	for action in ["ui_left", "ui_right", "ui_select", "ui_accept"]:
		if event.is_action_pressed(action):
			handle_menu_action(action)
			get_viewport().set_input_as_handled()
			return


func handle_menu_action(action: String) -> void:
	if input_locked:
		return
	if action == "ui_left" or action == "ui_right":
		_move_selection(action == "ui_right")
	elif action == "ui_select" or action == "ui_accept":
		_activate_selection()


func _move_selection(next: bool):
	current_selection = _next(current_menu, current_selection) if next else _previous(current_menu, current_selection)
	_set_labels()
	announcement_revision += 1
	var revision := announcement_revision
	$Audio.stop()
	if not is_pause_menu:
		await Config.play_and_wait($PointerSound, $PointerSound.stream)
	if revision == announcement_revision:
		_play_audio()


func _activate_selection():
	var item = current_menu[current_selection]
	if item.action.type == MenuActionType.PAUSE_OPTION:
		pause_option_selected.emit(item.action.args)
		return

	input_locked = true
	announcement_revision += 1
	$Audio.stop()
	$PointerSound.stop()
	match item.sound:
		MenuItemSound.CONFIRM:
			await Config.play_and_wait($ConfirmSound, $ConfirmSound.stream)
		MenuItemSound.CANCEL:
			await Config.play_and_wait($CancelSound, $CancelSound.stream)

	match item.action.type:
		MenuActionType.START_HUNT:
			Game.current_level = Game.HALLWAY
			Game.tutorial_from_menu = false
			Global.goto_scene(TUTORIAL_SEQUENCE if Global.first_playthrough else Game.HALLWAY, "menu_play")
			return
		MenuActionType.CHANGE_SCENE:
			Game.tutorial_from_menu = true
			Global.goto_scene(item.action.args, "menu_restart_tutorial")
			return
		MenuActionType.RECALIBRATE:
			Global.goto_scene(SETUP_SEQUENCE, "menu_recalibrate")
			return
		MenuActionType.CHANGE_MENU:
			current_menu = menus.get(item.action.args)
			current_selection = 0
		MenuActionType.CHANGE_LANGUAGE:
			Config.config.language = item.action.args
			Config.config.language_selected = true
			TranslationServer.set_locale(item.action.args)
			Config.save_config()
		MenuActionType.CHANGE_DIFFICULTY:
			Config.config.difficulty = item.action.args
			Config.save_config()
	_set_labels()
	_play_audio()
	input_locked = false


## Returns the next index of an array given an index. If the given index is the
## last index of the array, returns the first index in the array.
func _next(array:Array, index:int) -> int:
	if index < (array.size() - 1):
		return index + 1
	return 0


## Returns the previous index of an array given an index. If the given index is 
## 0, returns the last index in the array.
func _previous(array:Array, index:int) -> int:
	if index > 0:
		return index - 1
	return (array.size() - 1)


## Updates the menu item labels based on the [member current_menu] and 
## [member current_selection].
func _set_labels() -> void:
	center_label.text = current_menu[current_selection].string
	var previous_index := _previous(current_menu, current_selection)
	left_label.text = current_menu[previous_index].string
	var next_index := _next(current_menu, current_selection)
	right_label.text = current_menu[next_index].string
	
	_fit_side_labels()


## Plays the audio associated with the current selection.
func _play_audio() -> void:
	var _current_item = current_menu[current_selection]
	var stream: AudioStream
	if _current_item.action.type == MenuActionType.RECALIBRATE:
		stream = Config.load_voice(_current_item.audio, false)
		if stream == null:
			stream = Config.load_voice("res://audio/setup/%s/SETUP_CALIBRATION.wav")
	else:
		stream = Config.load_voice(_current_item.audio)
	if stream != null:
		$Audio.stream = stream
		$Audio.play()


## Fits the side labels around the central label. Side labels are secondary, 
## thus they are fitted around the CenterLabel based on the free horizontal
## space calculated by windows width minus the width of the central label.
func _fit_side_labels() -> void:
	var window_width:int = DisplayServer.window_get_size().x
	var free_horizontal_space:float = window_width - center_label.size.x
	
	left_label.custom_minimum_size.x = free_horizontal_space / 2.0
	right_label.custom_minimum_size.x = free_horizontal_space / 2.0
