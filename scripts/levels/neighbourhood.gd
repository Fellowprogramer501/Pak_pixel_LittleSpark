extends LevelBase
## Chapter 2 - The Little Things. A 768x216 street. Luna walks; the bird draws her attention to
## small details; the player (the spirit) "sparks" each one. Stops: flower, puddle, streetlight, chime, shop.
## The street is built as nodes in scenes/levels/neighbourhood.tscn (ground TileMapLayers, houses, trees, props,
## Interactables, falling leaves, the spirit's camera). This script is the story only.

const CARD := "res://scenes/cutscenes/chapter_card.tscn"
const W := 768
const LUNA_POS := [Vector2(166, 104), Vector2(336, 122), Vector2(452, 106), Vector2(584, 106), Vector2(726, 100)]
const BIRD_POS := [Vector2(190, 104), Vector2(358, 144), Vector2(470, 56), Vector2(602, 64), Vector2(728, 38)]
const DONE_FLAGS := ["flower_done", "puddle_done", "lamp_done", "chime_done"]
const STOP_IDS := ["flower", "puddle", "lamp", "chime"]
const OBJECTIVES := [
	"The bird keeps looking at the ground.",
	"Luna has stopped. Something on the road holds the sky.",
	"The streetlight is dead. Maybe a spark can help.",
	"A sound with no wind to make it.",
]

var _stop: int = 0

@onready var street_lamp: Sprite2D = $Props/StreetLamp
@onready var lamp_glow: Sprite2D = $Effects/LampGlow
@onready var puddle: Sprite2D = $Props/Puddle
@onready var flower: Sprite2D = $Props/Flower
@onready var chime: Sprite2D = $Props/Chime
@onready var spirit: Actor = $Actors/Spirit
@onready var luna: Actor = $Actors/Luna
@onready var bird: Bird = $Actors/Bird


func _ready() -> void:
	_begin_level()
	GameState.chapter = "ch2"
	if GameState.checkpoint != "ch2_progress":
		GameState.checkpoint = "ch2_start"
	AudioManager.play_loop("street", -22.0)
	AudioManager.play_music("music_home", -10.0)
	GameState.save_game()
	if GameState.has_flag("ch2_intro_done"):
		_resume()
	else:
		_intro()


# ============================== STORY ==============================
func _progress_index() -> int:
	var i := 0
	for f in DONE_FLAGS:
		if GameState.has_flag(f):
			i += 1
		else:
			break
	return i


func _intro() -> void:
	GameState.lock_input()
	luna.visible = true
	_show_title("Chapter 2 - The Little Things")
	await get_tree().create_timer(2.0).timeout
	await Dialogue.say([
		"The street is quiet. Too quiet - no hum from the lamps, no buzz from the shop signs. The outage reached further than one kitchen.",
		"Luna|...It's out everywhere?",
		"Luna|Huh.",
	])
	GameState.set_flag("ch2_intro_done")
	GameState.checkpoint = "ch2_progress"
	GameState.save_game()
	GameState.unlock_input()
	_enable_optionals()
	set_objective("Stay near Luna. Spark anything that catches your eye.")
	await get_tree().create_timer(2.0).timeout
	await bird.fly_to(Vector2(140, 60), 2.2)
	await Dialogue.say([
		"A small bird lands on a branch. Brown, plain, ordinary. It tilts its head at Luna.",
		"Luna|...Hi.",
	])
	bird.fly_to(BIRD_POS[0], 1.4)
	await luna.walk_to(LUNA_POS[0], 35.0)
	luna.facing = 2
	_arm_stop(0)


func _resume() -> void:
	_stop = _progress_index()
	if GameState.has_flag("lamp_done"):
		_light_lamp(true)
	luna.visible = true
	luna.position = LUNA_POS[mini(_stop, 4)]
	luna.facing = 2
	bird.position = BIRD_POS[mini(_stop, 4)]
	_enable_optionals()
	if _stop >= 4:
		_finale()
	else:
		_arm_stop(_stop)


func _enable_optionals() -> void:
	_set_item("leaves", true)
	_set_item("hopscotch", true)


func _arm_stop(i: int) -> void:
	_stop = i
	for id in STOP_IDS:
		_set_item(id, false)
	if i < 4:
		_set_item(STOP_IDS[i], true)
		set_objective(OBJECTIVES[i])


func _go_next() -> void:
	_stop = _progress_index()
	GameState.checkpoint = "ch2_progress"
	GameState.save_game()
	for id in STOP_IDS:
		_set_item(id, false)
	set_objective("Follow Luna.")
	bird.fly_to(BIRD_POS[_stop], 1.6)
	await luna.walk_to(LUNA_POS[_stop], 38.0)
	luna.facing = 2
	if _stop >= 4:
		_finale()
	else:
		_arm_stop(_stop)


func _on_interact(id: String) -> void:
	match id:
		"flower": _do_flower()
		"puddle": _do_puddle()
		"lamp": _do_lamp()
		"chime": _do_chime()
		"leaves": _do_leaves()
		"hopscotch": _do_hopscotch()


func _do_flower() -> void:
	_set_item("flower", false)
	GameState.lock_input()
	AudioManager.play_sfx("zap", -8.0)
	_burst(Vector2(186, 104))
	await get_tree().create_timer(0.6).timeout
	ColorManager.set_stage(3, 3.5)
	var sway := create_tween()
	sway.tween_property(flower, "rotation", 0.12, 0.4)
	sway.tween_property(flower, "rotation", -0.08, 0.4)
	sway.tween_property(flower, "rotation", 0.0, 0.4)
	bird.chirp()
	await Dialogue.say([
		"A flower, pushing up through a crack in the pavement. Nobody planted it. It just decided to.",
		"Luna|...How long has that been there?",
		"She crouches. For a moment she only looks.",
	])
	GameState.set_flag("flower_done")
	GameState.unlock_input()
	_go_next()


func _do_puddle() -> void:
	_set_item("puddle", false)
	GameState.lock_input()
	AudioManager.play_sfx("zap", -10.0)
	_burst(Vector2(360, 150))
	var rip := create_tween()
	rip.tween_property(puddle, "scale", Vector2(1.12, 1.12), 0.25)
	rip.tween_property(puddle, "scale", Vector2(1.0, 1.0), 0.5)
	await get_tree().create_timer(0.8).timeout
	await Dialogue.say([
		"The puddle holds a small piece of sky: a branch, a wire, a slow cloud.",
		"Luna|It's upside down.",
		"She tilts her head. The reflection tilts with her.",
	])
	GameState.set_flag("puddle_done")
	GameState.unlock_input()
	_go_next()


func _light_lamp(instant: bool) -> void:
	street_lamp.texture = SpriteUtil.tex(ENV + "env_streetlamp_on.png")
	if instant:
		lamp_glow.modulate.a = 0.5
	else:
		create_tween().tween_property(lamp_glow, "modulate:a", 0.5, 1.2)


func _do_lamp() -> void:
	var board := PipeBoard.launch(self, PuzzleDefs.get_def("street"))
	var ok: bool = await board.finished
	if not ok:
		return
	_set_item("lamp", false)
	GameState.lock_input()
	GameState.puzzles_done.append("street")
	AudioManager.play_sfx("zap")
	_light_lamp(false)
	bird.chirp()
	await get_tree().create_timer(1.4).timeout
	await Dialogue.say([
		"Down the wire, up the pole - the streetlight stutters, then settles into a steady amber.",
		"Luna|Oh. That one's back.",
		"Luna|...Good.",
	])
	GameState.set_flag("lamp_done")
	GameState.unlock_input()
	_go_next()


func _do_chime() -> void:
	_set_item("chime", false)
	GameState.lock_input()
	AudioManager.play_sfx("zap", -12.0)
	_burst(Vector2(600, 72))
	await get_tree().create_timer(0.4).timeout
	AudioManager.play_sfx("chime", -4.0)
	var sw := create_tween()
	sw.tween_property(chime, "rotation", 0.2, 0.3)
	sw.tween_property(chime, "rotation", -0.15, 0.4)
	sw.tween_property(chime, "rotation", 0.0, 0.6)
	await get_tree().create_timer(1.2).timeout
	await Dialogue.say([
		"A wind chime on a porch, ringing though there is no wind. Luna turns toward the sound.",
		"Luna|I've walked past that a hundred times.",
		"It's the first time she has heard it.",
	])
	GameState.set_flag("chime_done")
	GameState.unlock_input()
	_go_next()


func _do_leaves() -> void:
	if GameState.has_flag("leaves_seen"):
		return
	GameState.set_flag("leaves_seen")
	_set_item("leaves", false)
	_burst(Vector2(250, 114), true)
	Dialogue.say(["The leaves lift and spin, as if they remembered they used to be wings."])


func _do_hopscotch() -> void:
	if GameState.has_flag("hopscotch_seen"):
		return
	GameState.set_flag("hopscotch_seen")
	_set_item("hopscotch", false)
	_burst(Vector2(520, 150))
	Dialogue.say(["Faded chalk squares, half washed away. Someone hopped here once, and laughed."])


func _finale() -> void:
	set_objective("")
	GameState.lock_input()
	await Dialogue.say([
		"The shop is just ahead. Its sign is dark, but there's a faint warm glow behind the glass.",
		"Luna|...Milk. Right.",
		"The bird chirps once from the roof above the door, and stays.",
		"Luna|...Okay. Come on, then.",
	])
	await _fade_black(1.2)
	GameState.set_flag("ch2_done")
	GameState.chapter = "ch3"
	GameState.checkpoint = "ch3_start"
	GameState.card = {"title": "Chapter 3 - An Unexpected Friend", "text": "The shop is just ahead.\n\n(Build 0.2 ends here.)"}
	GameState.save_game()
	AudioManager.stop_all_loops()
	GameState.unlock_input()
	SceneTransition.change_scene("res://scenes/levels/shop.tscn")
