# Project architecture

## Folders

- docs : Documentation
- materials : Materials (*.tres) for the 3D models (used for debugging)
- textures : Textures (*.png) for the 3D models (used for debugging)
- audio : Recordings and effects (WAV and Ogg)
	- sound_fx : Sound effects
- tests : Testing files (*.tscn, *.gd)
	- gyroscope : Files related to testing the gyroscope
	- sound : Files related to doing sound tests
- menu : Files related to the menu (*.tscn, *.gd)
- singleton : AutoLoad scripts (*.gd)

## Startup and settings

`main.gd` reads completion flags from the saved preferences in
`user://config.json`. Initial setup is saved after the interactive audio
calibration and its closing instruction finish. Returning players go directly
to the spoken menu. Tutorial completion is saved independently and controls
whether Play starts the tutorial or the hunt. Settings can rerun either
sequence voluntarily. Language and difficulty are stored in the same file.

Calibration checks left and right audio perception. The player scene reads
gyroscope data from Godot during gameplay, so skipping calibration on a later
launch does not affect sensor setup.

## Campaign and audio

The campaign moves through the hallway, kitchen, bedroom and bathroom. Each room
waits for its entry narration before spawning wraiths and for the third death
effect and room-clear announcement before advancing. The last room opens the
victory sequence, which announces completion and returns to the main menu.
Fainting follows a separate recovery sequence and restarts the current room.

`hunting/room_controls.gd` tracks native touches for capture and pause.
`hunting/player.gd` stops the capture as soon as a wraith is vaporized, while
the touch controller retains the press until release. The pause menu speaks
its options and resumes the current encounter.

Voice lookup uses the selected language. The English recalibration option
uses `audio/menu/en/MENU_RECALIBRATE.wav`, and the French option can use the
existing French setup calibration cue. Optional campaign cues play only when
available in the selected language.

## Files in root

- icon.png : Game icon
- export_presets.cfg : Configuration file for export presets
