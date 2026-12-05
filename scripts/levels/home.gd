extends LevelBase
## Chapter 5 - A Little Spark. Luna and the cat come home. The cat leads Luna to the forgotten pencil and
## sketchbook; she draws; the world reaches full colour; a quiet scene by the window; ending + credits.
## The flat is built as nodes in scenes/levels/home.tscn (TileMapLayers, props with collision, Interactables,
## Luna / Cat / Bird instances). This script is the story only.
## Flags: home_intro_done -> bowl_done -> called -> arrived -> pencil_done -> sketch_done -> drawing_done.
## Layout (px): bedroom x16-152 | door x152-168 | hallway x168-216 | door x216-232 | kitchen x232-368 (floors y32-200).
## Bathroom: x168-216 / y144-200, below the hallway (door gap x184-200).

const ENDING := "res://scenes/cutscenes/ending.tscn"
const MEW_LINES := ["Luna|Mm?", "Luna|...I'm here.", "Luna|You're very chatty today."]

## Kitchen counter. The bowl is moved onto its top edge at the end of the bowl scene.
const COUNTER_POS := Vector2(268, 20)
const COUNTER_LIP := 6.0

## Study desk: top-left of its footprint on the left wall, turned -90 degrees so its front faces the bedroom door.
const DESK_POS := Vector2(18, 92)
const DESK_W := 48.0
## Luna's facing when she looks at the desk. 0 = down, 1 = left, 2 = right, 3 = up (change if she looks the wrong way).
const DESK_FACE := 1

var _follow: bool = false
var _radio_on: bool = false

@onready var dark: CanvasModulate = $Dark
@onready var lamp: Sprite2D = $Props/Lamp
@onready var desk: Sprite2D = $Props/Desk
@onready var bowl: Sprite2D = $Props/Bowl
@onready var carton: Sprite2D = $Props/Carton
@onready var pencil_floor: Sprite2D = $Props/PencilFloor
@onready var lamp_glow: Sprite2D = $Effects/LampGlow
@onready var vignette: ColorRect = $VignetteLayer/Vignette
@onready var luna: Actor = $Actors/Luna
@onready var cat: Actor = $Actors/Cat
@onready var bird: Bird = $Actors/Bird


func _ready() -> void:
	_begin_level()
	GameState.chapter = "ch5"
	if GameState.checkpoint != "ch5_progress":
		GameState.checkpoint = "ch5_start"
	AudioManager.play_music("music_home", -10.0)
	GameState.save_game()
	if GameState.has_flag("home_intro_done"):
		_resume()
	else:
		_intro()


## Converts a point on the un-rotated desk sprite (px from its top-left) to a view position on the rotated desk.
func _desk_pt(local: Vector2) -> Vector2:
	return DESK_POS + Vector2(local.y, DESK_W - local.x)


func _power(on: bool, instant: bool) -> void:
	lamp.texture = SpriteUtil.tex(ENV + ("env_lamp_on.png" if on else "env_lamp_off.png"))
	if instant:
		dark.color = Color.WHITE if on else Color(0.45, 0.43, 0.62)
		lamp_glow.modulate.a = 0.5 if on else 0.0
		_set_vignette(on, 0.0)
	else:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(dark, "color", Color.WHITE, 1.6)
		tw.tween_property(lamp_glow, "modulate:a", 0.5, 1.6)
		_set_vignette(true, 1.6)
	if on:
		AudioManager.play_loop("hum", -18.0)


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
	_power(false, true)
	_show_title("Chapter 5 - A Little Spark")
	GameState.lock_input()
	await get_tree().create_timer(2.0).timeout
	luna.visible = true
	cat.visible = true
	cat.set_controlled(false)
	luna.walk_to(Vector2(252, 150), 40.0)
	await get_tree().create_timer(0.8).timeout
	await cat.walk_to(Vector2(244, 156), 40.0)
	luna.facing = 3
	await Dialogue.say([
		"Luna|...Home.",
		"The apartment is exactly as she left it: dim, still, a little sad. But it's different now, because she isn't alone in it.",
	])
	AudioManager.play_sfx("zap", -10.0)
	_power(true, false)
	await get_tree().create_timer(1.8).timeout
	await Dialogue.say([
		"Somewhere in the walls, a hum starts up again. The fridge. The lamp. The power is back.",
		"Luna|Oh. There it is.",
	])
	await luna.walk_to(Vector2(252, 60), 40.0)
	luna.facing = 3
	await Dialogue.say(["She puts the milk in the fridge. It looks small and bright and ordinary in there."])
	await luna.walk_to(Vector2(262, 140), 40.0)
	luna.facing = 0
	GameState.set_flag("home_intro_done")
	GameState.checkpoint = "ch5_progress"
	GameState.save_game()
	cat.set_controlled(true)
	GameState.unlock_input()
	_set_item("bowl", true)
	set_objective("The bowl is still on the table. Nudge it.")


func _resume() -> void:
	_power(true, true)
	luna.visible = true
	cat.visible = true
	var f := GameState
	if f.has_flag("bowl_done"):
		_bowl_to_counter()
	if f.has_flag("drawing_done"):
		luna.position = Vector2(56, 112)
		cat.position = Vector2(62, 128)
		_finale()
	elif f.has_flag("arrived"):
		luna.position = Vector2(60, 112)
		cat.position = Vector2(58, 132)
		pencil_floor.visible = false
		_items["luna"].enabled = true
		_after_arrived_state()
	elif f.has_flag("called"):
		luna.position = Vector2(250, 120)
		cat.position = Vector2(270, 124)
		_follow = true
		_items["luna"].enabled = true
		set_objective("Lead Luna to the bedroom.")
	elif f.has_flag("bowl_done"):
		luna.position = Vector2(316, 140)
		cat.position = Vector2(294, 150)
		carton.visible = false
		_items["luna"].enabled = true
		set_objective("Luna is quiet. Meow at her (E) and lead her somewhere.")
	else:
		luna.position = Vector2(262, 140)
		cat.position = Vector2(244, 156)
		_set_item("bowl", true)
		set_objective("The bowl is still on the table. Nudge it.")


func _bowl_to_counter() -> void:
	bowl.texture = SpriteUtil.tex(ENV + "env_bowl.png")
	bowl.rotation = 0.0
	bowl.position = Vector2(298, COUNTER_POS.y + COUNTER_LIP - bowl.texture.get_size().y)
	bowl.z_index = 42
	carton.visible = false


func _after_arrived_state() -> void:
	if not GameState.has_flag("pencil_done"):
		desk.texture = SpriteUtil.tex(ENV + "env_desk.png")
		_set_item("pencil", true)
		set_objective("Show Luna the desk.")
	else:
		desk.texture = SpriteUtil.tex(ENV + "env_desk_nopencil.png")
		_set_item("sketchbook", true)
		set_objective("The sketchbook is still open.")


func _on_interact(id: String) -> void:
	match id:
		"bowl": _do_bowl()
		"radio": _do_radio()
		"pencil": _do_pencil()
		"sketchbook": _do_sketch()
		"luna": _do_mew()


func _do_radio() -> void:
	_radio_on = not _radio_on
	if _radio_on:
		AudioManager.play_loop("radio", -10.0)
	else:
		AudioManager.stop_loop("radio")


func _do_bowl() -> void:
	_set_item("bowl", false)
	GameState.lock_input()
	var wob := create_tween()
	wob.tween_property(bowl, "rotation", 0.2, 0.12)
	wob.tween_property(bowl, "rotation", -0.2, 0.12)
	wob.tween_property(bowl, "rotation", 0.0, 0.12)
	AudioManager.play_sfx("click")
	await Dialogue.say([
		"You nudge the bowl with your nose. It scrapes across the table. Luna looks up.",
		"Luna|...Okay. Okay, I get it. Breakfast. A very late breakfast.",
	])
	await luna.walk_to(Vector2(316, 140), 40.0)
	luna.facing = 3
	bowl.texture = SpriteUtil.tex(ENV + "env_bowl_milk.png")
	AudioManager.play_sfx("pop", -6.0)
	await Dialogue.say([
		"She pours cereal, then milk - real milk, from the carton she carried all this way.",
		"It's just cereal. She eats all of it.",
	])
	_bowl_to_counter()
	await Dialogue.say(["Afterwards she rinses the bowl, and puts the empty carton in the recycling, without being asked."])
	GameState.set_flag("bowl_done")
	GameState.save_game()
	_items["luna"].enabled = true
	GameState.unlock_input()
	set_objective("Luna is quiet. Meow at her (E) and lead her somewhere.")


func _do_mew() -> void:
	AudioManager.play_sfx("meow", -4.0)
	if GameState.has_flag("bowl_done") and not GameState.has_flag("called"):
		GameState.set_flag("called")
		GameState.save_game()
		GameState.lock_input()
		await Dialogue.say(["Luna|...Hm? You want to show me something?", "Luna|Okay. Go on."])
		GameState.unlock_input()
		_follow = true
		set_objective("Lead Luna to the bedroom.")
	else:
		Dialogue.say([MEW_LINES[randi() % MEW_LINES.size()]])


func _process(delta: float) -> void:
	if not _follow or not luna.visible:
		return
	if GameState.is_locked():
		luna.stop_moving()
		return
	if luna.position.distance_to(cat.position) > 44.0:
		luna.step_toward(_route_target(), 40.0, delta)
	else:
		luna.stop_moving()
	if luna.position.x < 116.0 and not GameState.has_flag("arrived"):
		_arrived()


## 0 = bedroom (and its door), 1 = hallway, 2 = kitchen (and its door).
func _room(x: float) -> int:
	if x < 168.0:
		return 0
	if x > 216.0:
		return 2
	return 1


## Luna walks via the doorways when she and the cat are in different rooms (no walking through walls).
## Door centres: left (160,112), right (224,112); hallway middle x=192.
func _route_target() -> Vector2:
	var lroom := _room(luna.position.x)
	var croom := _room(cat.position.x)
	if lroom == croom:
		return cat.position
	if lroom == 2:
		return Vector2(224, 112) if luna.position.x > 228.0 else Vector2(192, 112)
	if lroom == 0:
		return Vector2(160, 112) if luna.position.x < 156.0 else Vector2(192, 112)
	return Vector2(160, 112) if croom == 0 else Vector2(224, 112)


func _arrived() -> void:
	GameState.set_flag("arrived")
	_follow = false
	GameState.lock_input()
	luna.stop_moving()
	await Dialogue.say([
		"Luna|...Why here?",
		"You sit beside the desk and look at it meaningfully. Cats are very good at looking at things meaningfully.",
	])
	GameState.save_game()
	GameState.unlock_input()
	_after_arrived_state()


func _do_pencil() -> void:
	_set_item("pencil", false)
	GameState.lock_input()
	AudioManager.play_sfx("click")
	desk.texture = SpriteUtil.tex(ENV + "env_desk_nopencil.png")
	pencil_floor.position = _desk_pt(Vector2(35, 8)) - Vector2(4, 2)
	pencil_floor.visible = true
	var roll := create_tween()
	roll.tween_property(pencil_floor, "position", Vector2(52, 116), 0.5)
	await luna.walk_to(Vector2(58, 118), 40.0)
	luna.facing = DESK_FACE
	await Dialogue.say([
		"You bat the pencil off the desk. It rolls across the floor and stops against Luna's foot.",
		"Luna|...Hey.",
		"She picks it up and turns it in her fingers.",
		"Luna|I forgot I had this.",
	])
	pencil_floor.visible = false
	GameState.set_flag("pencil_done")
	GameState.save_game()
	GameState.unlock_input()
	_set_item("sketchbook", true)
	set_objective("The sketchbook is still open.")


func _do_sketch() -> void:
	_set_item("sketchbook", false)
	set_objective("")
	GameState.lock_input()
	await Dialogue.say([
		"You put a paw on the open page. Luna looks at the blank paper, at you, at the pencil.",
		"Luna|...I don't remember how.",
		"Luna|It's just a bird. A cat. A flower. I could try.",
	])
	await luna.walk_to(Vector2(56, 112), 40.0)
	luna.facing = DESK_FACE
	GameState.set_flag("sketch_done")
	var sketch := SketchOverlay.launch(self)
	await sketch.finished
	GameState.unlock_input()
	GameState.set_flag("drawing_done")
	GameState.save_game()
	_finale()


func _finale() -> void:
	GameState.lock_input()
	set_objective("")
	ColorManager.set_stage(6, 6.0)
	await Dialogue.say([
		"Luna|...It's not very good.",
		"Luna|But it's mine. I think.",
		"Luna|Maybe I'll try another one tomorrow.",
	])
	await luna.walk_path([Vector2(80, 100), Vector2(88, 56)], 40.0)
	luna.facing = 3
	await cat.walk_to(Vector2(102, 60), 40.0)
	cat.facing = 3
	bird.position = Vector2(300, -20)
	await bird.fly_to(Vector2(84, 12), 2.0)
	await get_tree().create_timer(1.0).timeout
	await Dialogue.say([
		"Light spills through the window. The same room as this morning. The same street outside.",
		"Nothing has changed - except the way she's looking at it.",
		"A small brown bird tilts its head at her from the ledge.",
		"Luna|...Hi again.",
	])
	AudioManager.play_loop("radio", -12.0)
	await get_tree().create_timer(3.5).timeout
	await _fade_black(2.5)
	GameState.chapter = "ending"
	GameState.checkpoint = "ch5_end"
	GameState.save_game()
	AudioManager.stop_loop("hum")
	GameState.unlock_input()
	SceneTransition.change_scene(ENDING)
