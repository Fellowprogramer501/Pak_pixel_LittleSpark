# DEVELOPMENT STATUS
**Phase:** 3 complete (all story content written), moving to Phase 4/5 (polish + full playtest). Builds 0.1-0.4 were run by the user with no errors. **Build 0.5 (adds Ch5 + ending) is NOT yet run in Godot.**

## Completed (written, untested in-engine)
- Autoloads: GameState (flags, locks, save/load JSON, settings, input actions registered in code), ColorManager (per-group saturation shader, 6 stages), AudioManager (Music/SFX buses, loops), SceneTransition (fade), Dialogue (custom box, `await Dialogue.say([...])`, "Speaker|text"), PauseMenu.
- UI: main menu (New/Continue/Settings/Credits/Quit), settings (volumes, fullscreen), pause menu, chapter card.
- Gameplay: Actor (player/NPC, sprite-sheet anim, scripted walk), Interactable (E prompt), PipeBoard puzzle UI + PuzzleDefs ("lamp" 3x3, "fridge" 4x4).
- Level: apartment.gd = bedroom + kitchen, full Prologue and first half of Ch1: alarm -> sketchbook/pencil -> lamp puzzle (colour stage 2, Luna walks to kitchen, checkpoint `kitchen_start`) -> radio/fan/bowl/carton -> fridge puzzle -> blackout -> Luna decides to go out -> card, checkpoint `ch2_start`.
- Placeholder art + audio generators (tools/), docs.

## Chapter 2 (build 0.2, untested)
- `scripts/levels/neighbourhood.gd` + `scenes/levels/neighbourhood.tscn`: 768x216 scrolling street (Camera2D follows spirit). Apartment blackout scene now loads it directly (checkpoint `ch2_start`).
- Flow: title -> Luna steps out -> bird arrives -> stops in order: flower (stage 3 colour) -> puddle -> streetlight puzzle ("street" 5x4 with dead squares) -> wind chime -> shop finale -> Chapter 3 title card (checkpoint `ch3_start`). Each stop's detail is only interactable once Luna has walked there and the bird has landed. Optional: leaf pile, chalk hopscotch.
- Progress is derived from flags (`flower_done`, `puddle_done`, `lamp_done`, `chime_done`, `ch2_intro_done`); checkpoint `ch2_progress`; Continue resumes at the current stop.
- New: `scripts/player/bird.gd` (ordinary bird: hop/chirp/fly_to), assets env_house_a/b, shop, tree, pavement/road/grass, flower_crack, puddle, chime, streetlamp on/off, leaves, hopscotch, char_bird, fx_spark/leaf; audio chirp, chime, street ambience; `tools/` scripts regenerate all.

## Chapter 3 (build 0.3, untested)
- `scripts/levels/level_base.gd` (LevelBase: shared tile/wall/prop/item/particle/fade helpers; new levels extend it), `shop.gd` (interior), `shop_front.gd` (exterior + cat bond + cat tutorial), `scripts/player/crate.gd` (pushable). Neighbourhood now loads `shop.tscn`.
- Shop flow: Luna enters -> cooler puzzle ("store" 3x4, spirit) -> milk -> tuna shelf spark -> register bell/coins -> exit (checkpoint `ch3_front`). Optional: lucky cat, notice board (foreshadows the stray).
- Front flow: Luna meets the stray -> spirit pops the tin -> cat looks at the spirit -> player drifts to cat -> BOND (white flash, colour stage 4, spirit retired, control passes to the cat via `Actor.set_controlled`) -> cat tutorial: squeeze through 16px crate gap (cat collision radius 3), crawl under bench (`Actor.z_force` draws the cat beneath the bench), push loose crate (`Crate.push`) -> bird flies off -> Chapter 4 card (checkpoint `ch4_start`). Optional: dandelion nook.
- Actor additions: `radius`, `z_force`, `set_controlled()`, crate pushing. Bird: `z_extra`.
- New art: shelf, cooler on/off, register, lucky cat, board, mat, crate, bench, `char_cat` (3x4 frames of 16x16, rows down/left/right/up). New audio: meow, pop, bell.

## Chapter 4 (build 0.4, untested)
- `scripts/levels/backstreets.gd` + `scenes/levels/backstreets.tscn`: 1152x216 scrolling back lanes, player = cat from the start (Camera2D on cat). Shop front now loads it (checkpoint `ch4_start`, then `ch4_progress`).
- Mechanics: bird as guide (flies to next waypoint when the cat gets near; gated by flags/position), Luna follows the cat at a distance (`Actor.step_toward`) and gets blocked at the fence; cat squeezes through a 16px fence gap; **crate + plate puzzle** (2 crates, 2 plates, R resets crates; opens gate -> colour stage 5, Luna reunites); crawl under a van (UnderZone via `z_force`) while Luna "goes around"; "Mew" interaction on Luna (random lines).
- Discoveries (optional, flags `disc_*`): ants, bottle cap, sunflowers, laundry, rain barrel (cat's glinting reflection). Luna walks over and reacts if close.
- Ending: cat reaches lane end with `gate_open` + `van_passed` -> Luna reappears -> "I think I forgot to look." -> Chapter 5 card (checkpoint `ch5_start`).
- New art: fence, plank, gate open/closed, plates, van, barrel, sunflower, laundry, cap, ant. New audio: gate, plate.

## Chapter 5 + ending (build 0.5, untested)
- `scripts/levels/home.gd` + `scenes/levels/home.tscn`: apartment revisited (bedroom + kitchen + front-door gap). Power returns, Luna puts the milk away. Cat tasks: nudge the bowl (Luna eats, rinses bowl, recycles empty carton) -> Mew at Luna (E) so she follows to the bedroom -> bat the pencil off the desk -> pat the sketchbook -> `scripts/utilities/sketch_overlay.gd` (pencil drawing of flower/bird/cat appears stroke by stroke, then colour wash; Space hurries) -> colour stage 6 (full pastel) -> Luna + cat by the window, bird on the ledge -> fade.
- `scripts/systems/ending.gd` + `scenes/cutscenes/ending.tscn`: closing lines ("The world hasn't necessarily changed...") then title + credits; Space returns to menu. Checkpoint `ch5_end`; Continue after finishing replays the ending.
- Flags: home_intro_done, bowl_done, called, arrived, pencil_done, sketch_done, drawing_done. Backstreets now loads home.tscn.
- New art: desk without pencil, floor pencil, bowl with milk.

## Fixes in build 0.5.1 (from user playtest of 0.3-0.5)
- Crate pushing: removed the per-push collision exception (crate.gd) so the cat no longer passes through it.
- Bench (Ch3): seat and legs are solid; only the gap between the legs, entered from the front, is walkable/under.
- Ch4: Luna calls "too narrow for me" when the cat is through the gap and she is still a distance away; she no longer walks through the fence for discoveries (she calls out "I'm still here!" instead); Luna visibly walks off to go around the van and later walks in from the side of the lane; the cat walks up and bumps its head against her hand at the end.
- Ch5: the bowl ends up on the kitchen counter; Luna routes through the doorway when following (no walking through table/walls).
- HUD: the objective text moved to the bottom-left (grows upward) so it no longer covers interaction prompts/posters.
- Still to verify in-engine: Luna follow in Ch5 around the table, bench pocket entry, Ch4 callouts.

## Files
project.godot - scenes/main/main_menu.tscn - scenes/levels/apartment.tscn - scenes/cutscenes/chapter_card.tscn (all are 1-node scenes that attach a script; UI/levels are built in code) - scripts/systems/{game_state,color_manager,audio_manager,scene_transition,pause_menu,settings_panel,main_menu,chapter_card}.gd - scripts/dialogue/dialogue.gd - scripts/player/{actor,interactable}.gd - scripts/puzzles/{pipe_board,puzzle_defs}.gd - scripts/utilities/{sprite_util,ui_style}.gd - scripts/levels/apartment.gd - assets/{characters,environments,ui,audio,shaders} - tools/gen_*.py - documentation/*.

## Known issues / risks (verify first!)
1. Never launched in Godot: expect small GDScript/typing errors on first open. Check the Output/Debugger panel; fix before building further.
2. Feature tag is "4.4" while the target is 4.7.2 - accept Godot's upgrade prompt.
3. Default (vector) font is used - not pixel-perfect; a pixel font is on the art list.
4. Luna "up" frames show only the back of the head (placeholder).
5. Dialogic 2 not installed -> custom dialogue used; API is small so swapping later is easy.
6. Bathroom and living area from the brief are not built yet (apartment = bedroom + kitchen).
7. Audio is synthesized placeholder (alarm, zap, click, step, hum, radio, music, chirp, chime, street). No cat sounds yet.
8. Luna walks Ch2 in straight lines (no pathfinding) and may pass through trees/props.

## Unfinished work (in order)
1. Run + fix Phase 2 (see Next steps).
2. Add bathroom + living area, Luna routine beats (optional extras).
3. (DONE, untested) Ch2 neighbourhood.
4. (DONE, untested) Ch3 convenience store + bond + cat tutorial.
5. (DONE, untested) Ch4 cat gameplay.
6. (DONE, untested) Ch5 home return, drawing scene, stage 6, window ending, ending/credits.
7. Art/audio/lighting polish pass; softlock + save-reload testing; full playthrough from menu.

## Next steps (exact)
1. Open build 0.5 in Godot, F5, play Ch5 (Continue from `ch5_start`); fix any Output errors.
2. Full playthrough from New Game to the credits (30-45 min target): check every chapter transition, Continue from each checkpoint (`ch2_progress`, `ch3_start`, `ch3_front`, `ch4_progress`, `ch5_progress`, `ch5_end`), pause menu during puzzles/dialogue, softlocks (crates, gate, van), save corruption handling (delete/garble user://little_sparks_save.json).
3. Polish pass (Phase 4): replace placeholder art with the artist's (see ART_GUIDE.md), pixel font, lighting/particles, richer audio (bird/cat/footstep variety, real music), screen-shake-free transitions, tune pacing/playtime, optional bathroom/living-room beats in the apartment.
4. Consider swapping the custom dialogue for Dialogic 2 (keep `Dialogue.say()` API as an adapter).

## Remaining limitations (as of build 0.5)
- Never played end-to-end by the author; only builds 0.1-0.4 were user-tested piecemeal.
- All art/audio are generated placeholders; default vector font; no bathroom/living room; Luna uses straight-line scripted walks and pass-through followers; no gamepad bindings; no localisation; settings are volume + fullscreen only.

## Technical decisions
- Scenes are 1-node shells; levels/UI are constructed in code (robust without the editor; art is swapped by replacing PNGs).
- Colour: every sprite takes a group via SpriteUtil -> shared ShaderMaterial per group; ColorManager tweens uniform `saturation`. Spirit always 1.0. Stage only moves forward.
- Input locking is a counter (GameState.lock_input/unlock_input) used by dialogue, puzzles, cutscenes.
- Depth sorting: z_index = bottom y of sprite (actors: feet y).
- Save: user://little_sparks_save.json (chapter, checkpoint, flags, color_stage, puzzles_done); settings in user://settings.cfg. Corrupt save -> ignored.
