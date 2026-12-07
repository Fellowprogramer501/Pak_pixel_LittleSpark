extends LevelBase
## Prologue + Chapter 1 (first half): Luna's bedroom, hallway, kitchen and bathroom.
## The rooms are built as nodes in scenes/levels/apartment.tscn: TileMapLayers for walls and floors, Sprite2D props
## (each with its own collision child), Interactable nodes, and instanced character scenes. This script is the story only.
## Layout (px, 384x216 view):
##   bedroom  x16-152   | door x152-168 / y96-128
##   hallway  x168-216  | door x216-232 / y96-128   (bathroom below it: x168-216 / y144-200, door gap x184-200)
##   kitchen  x232-368
## Rooms: floor y32-200.

const NEXT_LEVEL := "res://scenes/levels/neighbourhood.tscn"

var _fan_on: bool = false
var _fan_t: float = 0.0
var _radio_on: bool = false
var _fan_tex: Array = []

@onready var dark: CanvasModulate = $Dark
@onready var bed: Sprite2D = $Props/Bed
@onready var lamp: Sprite2D = $Props/Lamp
@onready var fan: Sprite2D = $Props/Fan
@onready var lamp_glow: Sprite2D = $Effects/LampGlow
@onready var vignette: ColorRect = $VignetteLayer/Vignette
@onready var spirit: Actor = $Actors/Spirit
@onready var luna: Actor = $Actors/Luna


func _ready() -> void:
	_begin_level()
	_fan_tex = [SpriteUtil.tex(ENV + "env_fan_a.png"), SpriteUtil.tex(ENV + "env_fan_b.png")]
	AudioManager.play_loop("hum", -18.0)
	AudioManager.play_music("music_home", -10.0)
	if GameState.checkpoint == "kitchen_start":
		_resume_kitchen()
	else:
		_intro()


func _process(delta: float) -> void:
	if _fan_on:
		_fan_t += delta
		fan.texture = _fan_tex[int(_fan_t * 12.0) % 2]


## Fades the lamp vignette in (on = true) or out. duration <= 0 sets it instantly.
func _set_vignette(on: bool, duration: float = 1.2) -> void:
	var target := 1.0 if on else 0.0
	var mat := vignette.material as ShaderMaterial
	if duration <= 0.0:
		mat.set_shader_parameter("strength", target)
		return
	var start: float = mat.get_shader_parameter("strength")
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("strength", v), start, target, duration)


# ============================== STORY ==============================
func _intro() -> void:
	GameState.lock_input()
	$FadeBlack.set_alpha(1.0)
	AudioManager.play_loop("alarm", -4.0)
	await get_tree().create_timer(1.2).timeout
	await Dialogue.say(["BZZZT. BZZZT. BZZZT.", "Seems the alarms back at it"])
	await $FadeBlack.fade_to(0.0, 2.0)
	await Dialogue.say([
		"A grey girl-shaped lump lays in the corner of the room.",
		"Great Fylgia - be a thread of electricity through the wires within these walls",
		"Move with WASD or the arrow keys. Press E near things to touch them.",
		"That noise... make.. it stop...",
	])
	GameState.unlock_input()
	set_objective("Silence the alarm")


func _resume_kitchen() -> void:
	bed.texture = SpriteUtil.tex(ENV + "env_bed_empty.png")
	lamp.texture = SpriteUtil.tex(ENV + "env_lamp_on.png")
	lamp_glow.modulate.a = 0.5
	_set_vignette(true, 0.0)
	_items["alarm"].enabled = false
	luna.visible = true
	luna.position = Vector2(256, 140)
	spirit.position = Vector2(224, 112)
	set_objective("A wierd hum comes from the fridge")


func _on_interact(id: String) -> void:
	match id:
		"alarm": _do_alarm()
		"notebook": _do_notebook()
		"pencil": _do_pencil()
		"lamp": _do_lamp()
		"fridge": _do_fridge()
		"radio": _do_radio()
		"fan": _do_fan()
		"bowl": Dialogue.say(["A cereal bowl. Looks a day old, maybe more."])
		"carton": Dialogue.say(["An empty milk carton."])


func _do_alarm() -> void:
	if GameState.has_flag("alarm_off"):
		return
	GameState.set_flag("alarm_off")
	_items["alarm"].enabled = false
	_items["alarm"].set_focus(false)
	GameState.lock_input()
	AudioManager.stop_loop("alarm")
	AudioManager.play_sfx("zap")
	await Dialogue.say(["The alarm crackled and fizzled out.", "Silence filled the room"])
	await get_tree().create_timer(0.8).timeout
	bed.texture = SpriteUtil.tex(ENV + "env_bed_empty.png")
	luna.position = Vector2(44, 98)
	luna.facing = 0
	luna.visible = true
	await get_tree().create_timer(0.9).timeout
	await Dialogue.say(["Luna|...", "Luna|uuuuugh... already?"])
	await luna.walk_to(Vector2(88, 70), 30.0)
	luna.facing = 3
	await Dialogue.say([
		"Luna|...",
		"Luna looks through the window. Staring",
	])
	GameState.unlock_input()
	set_objective("Look around. The lamp in the corner is dark.")


func _do_notebook() -> void:
	GameState.set_flag("saw_notebook")
	Dialogue.say([
		"A sketchbook. Most of the pages are blank.",
		"The last drawing is a small bird, half finished.",
	])


func _do_pencil() -> void:
	GameState.set_flag("saw_pencil")
	Dialogue.say(["A pencil worn down to a stub."])


func _do_lamp() -> void:
	if not GameState.has_flag("alarm_off"):
		Dialogue.say(["The lamp is off. First turn off that alarm."])
		return
	if GameState.has_flag("lamp_on"):
		Dialogue.say(["The lamp glows softly filling the room with light"])
		return
	var board := PipeBoard.launch(self, PuzzleDefs.get_def("lamp"))
	var ok: bool = await board.finished
	if not ok:
		return
	GameState.set_flag("lamp_on")
	GameState.puzzles_done.append("lamp")
	GameState.lock_input()
	lamp.texture = SpriteUtil.tex(ENV + "env_lamp_on.png")
	AudioManager.play_sfx("zap")
	create_tween().tween_property(lamp_glow, "modulate:a", 0.5, 1.2)
	_set_vignette(true, 1.2)
	ColorManager.set_stage(2)
	await get_tree().create_timer(1.8).timeout
	luna.facing = 2
	await Dialogue.say([
		"Luna|...Oh.",
		"Luna|Its warm.",

		"Luna|Its time for breakfast, I guess.",
	])
	await luna.walk_path([Vector2(88, 112), Vector2(160, 112), Vector2(192, 112), Vector2(224, 112), Vector2(256, 140)], 45.0)
	luna.facing = 0
	GameState.chapter = "ch1"
	GameState.checkpoint = "kitchen_start"
	GameState.save_game()
	GameState.unlock_input()
	set_objective("Follow Luna to the kitchen.")


func _do_radio() -> void:
	_radio_on = not _radio_on
	if _radio_on:
		AudioManager.play_loop("radio", -8.0)
		if not GameState.has_flag("radio_seen"):
			GameState.set_flag("radio_seen")
			Dialogue.say(["Just pure static"])
	else:
		AudioManager.stop_loop("radio")


func _do_fan() -> void:
	_fan_on = not _fan_on
	if _fan_on and not GameState.has_flag("fan_seen"):
		GameState.set_flag("fan_seen")
		Dialogue.say(["The fan starts up"])


func _do_fridge() -> void:
	if GameState.has_flag("fridge_done"):
		return
	if not GameState.has_flag("lamp_on"):
		Dialogue.say(["The fridge hums. First things first - the lamp."])
		return
	var board := PipeBoard.launch(self, PuzzleDefs.get_def("fridge"))
	var ok: bool = await board.finished
	if not ok:
		return
	GameState.set_flag("fridge_done")
	GameState.puzzles_done.append("fridge")
	_blackout_scene()


func _blackout_scene() -> void:
	GameState.lock_input()
	AudioManager.play_sfx("zap")
	await Dialogue.say(["The fridge shudders. Too much electricity, too fast - it short circuits"])
	AudioManager.stop_loop("hum")
	AudioManager.stop_loop("radio")
	_fan_on = false
	AudioManager.play_sfx("powerdown")
	var tw := create_tween().set_parallel(true)
	tw.tween_property(dark, "color", Color(0.2, 0.18, 0.34), 0.6)
	tw.tween_property(lamp_glow, "modulate:a", 0.0, 0.6)
	_set_vignette(false, 0.6)
	await tw.finished
	lamp.texture = SpriteUtil.tex(ENV + "env_lamp_off.png")
	await Dialogue.say(["Luna|...", "Luna|Power's out."])
	await luna.walk_to(Vector2(252, 58), 40.0)
	luna.facing = 3
	await Dialogue.say([
		"Luna|No milk, either.","whyyy does this always happen to me!",
		"Her belly growls in hunger",
		"Luna|I should see if it's the whole street. And the shop's not far.",
		"Luna|...Fine. Outside, then.",
		"You can't stay behind. You drift after her",
	])
	await _fade_black(1.2)
	GameState.chapter = "ch2"
	GameState.checkpoint = "ch2_start"
	GameState.card = {"title": "Chapter 2 - The Little Things", "text": "Luna steps outside.\n\n(Build 0.1 ends here.\nSee DEVELOPMENT_STATUS.md for what comes next.)"}
	GameState.save_game()
	AudioManager.stop_all_loops()
	GameState.unlock_input()
	SceneTransition.change_scene(NEXT_LEVEL)
