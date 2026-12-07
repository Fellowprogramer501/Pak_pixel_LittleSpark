# Little Sparks
A hopeful 2D top-down narrative adventure about noticing the little things. (Godot 4.7.x, GDScript, 384x216 pixel view.)

## Run
1. Open the folder in Godot (first open imports PNG/WAV assets and registers `class_name` scripts - required once).
2. Press F5. Main scene: `scenes/main/main_menu.tscn`. Command-line users: `godot --headless --import` once first.
3. `project.godot` lists feature tag 4.4; Godot may offer to convert it - accept.

## Controls
WASD/Arrows move - E interact - Space/Enter advance dialogue - Esc pause - R reset puzzle - H puzzle hint.

## Current build (0.5): the complete story - Prologue, Chapters 1-5 + ending/credits
Bedroom + kitchen, alarm, sketchbook/pencil, lamp puzzle (3x3), colour stage 2, fridge puzzle (4x4), blackout, then Chapter 2: the street, the bird, flower/puddle/streetlight puzzle/wind chime, then Chapter 3: the shop, the stray cat, the spirit-cat bond and the cat movement tutorial, then Chapter 4: you are the cat, following the bird through the back lanes (gap squeeze, crate-and-plate puzzle, crawl under a van, small discoveries), then Chapter 5: home, the sketchbook, Luna draws again, full colour, the window, credits.
See DEVELOPMENT_STATUS.md for everything else.

## Regenerating placeholder assets
`python3 tools/gen_assets.py` and `python3 tools/gen_audio.py` (needs Pillow). Artists replace files per ART_GUIDE.md.

## Limitations
See DEVELOPMENT_STATUS.md -> Known issues / Unfinished work. This build has NOT been run in Godot yet.
