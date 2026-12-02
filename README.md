<p align="center">
<img src="https://raw.githubusercontent.com/pkostic-dev/game-wraith-hunter/main/Wraith_Hunter/icon.png" style="display:block; margin:auto; width:256px">
</p>
<h1 align="center">Wraith Hunter</h1>
<p align="center"><i>An audio-only ghost hunting game </i></p>

## About

Made in [Godot 4](https://www.godotengine.org) using GDScript. This game uses 
binaural audio, haptic feedback, and the gyroscope sensor for gameplay. It also 
uses the touchscreen for controls. Debug controls allow testing on a computer by simulating touch controls and the gyroscope using the mouse and 
keyboard.

### Playable English campaign

The complete English campaign, corrected capture controls, returning-player
startup, and gyroscope aiming were tested on an Oppo Android phone.

The first launch introduces the Reaper and guides the player through audio
calibration. After that sequence completes, the game saves progress and opens
the spoken main menu directly on later launches. Tutorial completion is saved
separately. Settings offers **Recalibrate audio** and **Tutorial** for voluntary
replay, along with saved language and difficulty preferences. Swipe left or
right to move between announced options and tap to select.

The project includes 47 English recordings (7 game, 9 setup, 20 menu and 11
tutorial), including a dedicated recalibration menu label. The original French
recordings and French language selection are preserved. Campaign announcements
without a French recording are skipped in French.

### Hunting and pausing

The campaign progresses through the hallway, kitchen, bedroom and bathroom.
Each room starts with 100 health and three wraiths. The room entry announcement
finishes before the first wraith spawns. The room-clear announcement plays
after the third capture effect finishes. Clearing the bathroom plays the
campaign completion announcement and returns to the main menu.

Aim by turning the phone and use the lock-on vibration to line up a capture.
A wraith attack on contact deals 10 damage and plays an attack sound. Capturing
a wraith leaves player health unchanged. Heavy breathing warns at 50 health
or below. Fainting plays its own recovery sequence and restarts the current
room at full health with three wraiths again.

- Press and hold one finger in the game area to capture. The first press waits
  up to 120 ms for a second finger before starting a hold. A finger added
  after the hold starts does not interrupt capture or pause the hunt.
  Vaporizing a wraith ends the attempt. Lift and press again for the next
  capture. A genuine missed attempt still plays its spark.
- Tap with two fingers to pause or resume. The contacts must overlap, the second
  must start within 120 ms of the first, and both must lift within 260 ms of the
  first contact. Each finger may move up to 3.5% of the viewport's shorter side
  (at least 14 pixels). The action occurs once, when the last finger lifts.
- In the pause menu, swipe left for the next option or right for the previous
  one. A horizontal swipe needs 10% of the viewport's shorter side (at least
  40 pixels). Tap the announced option to activate it.
- On desktop, Escape pauses or resumes. Arrow keys move between pause options.
  Enter or Space activates the selected option.

### Known issues and follow-up work

- Saves from the earlier milestone have no setup or tutorial completion flags.
  Players upgrading from that build run each sequence once.
- Sound volume controls are unfinished.
- Distinct room-transition and victory sound effects are pending.
- Environmental audio improvements are pending.
- Ghost distance announcements are a possible accessibility addition.
- The standalone `tests/test_ghost.tscn` scene still references the missing
  `metalClick.ogg`, which produces an import/export diagnostic.

## Documentation

### Using
[Installing Godot (video)](https://youtu.be/Mt1cMyVeKFI)  
[Exporting for Android](Wraith_Hunter/docs/exporting_for_android.md)  

### Contributing
[Style guide](Wraith_Hunter/docs/style_guide.md)  
[Project Architecture](Wraith_Hunter/docs/project_architecture.md)  
[Credits](Wraith_Hunter/docs/credits.md)  

## Licensing

If you make use of the code or any of the assets, please respect this license, 
thank you.

```markdown
MIT License

Copyright (c) 2022 Predrag Kostic

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
