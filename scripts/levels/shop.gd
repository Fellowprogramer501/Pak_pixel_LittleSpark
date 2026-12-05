extends LevelBase
## Chapter 3 (part 1) - the convenience store interior. Luna needs milk and tuna; the spirit helps.
## The shop is built as nodes in scenes/levels/shop.tscn. This script is the story only.
## Steps (flags): milk_taken -> tuna_taken -> paid -> shop_front level.

const NEXT := "res://scenes/levels/shop_front.tscn"
const OBJECTIVES := [
	"The cooler is dead. Spark it back to life.",
	"Luna is searching the shelves. Help her notice something.",
	"Luna is at the register. Help her pay.",
]

@onready var cooler: Sprite2D = $Props/Cooler
@onready var lucky: Sprite2D = $Props/LuckyCat
@onready var spirit: Actor = $Actors/Spirit
@onready var luna: Actor = $Actors/Luna


func _ready() -> void:
	_begin_level()
	GameState.chapter = "ch3"
	if GameState.checkpoint != "ch3_progress":
		GameState.checkpoint = "ch3_start"
	AudioManager.play_music("music_home", -10.0)
	GameState.save_game()
	if GameState.has_flag("shop_intro_done"):
		_resume()
	else:
		_intro()


func _progress() -> int:
	if GameState.has_flag("paid"):
		return 3
	if GameState.has_flag("tuna_taken"):
		return 2
	if GameState.has_flag("milk_taken"):
		return 1
	return 0


func _arm(i: int) -> void:
	for id in ["cooler", "tuna", "register"]:
		_set_item(id, false)
	if i == 0:
		_set_item("cooler", true)
	elif i == 1:
		_set_item("tuna", true)
	elif i == 2:
		_set_item("register", true)
	set_objective(OBJECTIVES[i] if i < 3 else "")


func _intro() -> void:
	luna.visible = true
	luna.facing = 3
	_show_title("Chapter 3 - An Unexpected Friend")
	await get_tree().create_timer(1.2).timeout
	await luna.walk_to(Vector2(192, 168), 40.0)
	luna.facing = 3
	await Dialogue.say([
		"The shop is lit only by light from the windows. A handwritten card leans against the register: POWER OUT. TAKE WHAT YOU NEED. LEAVE COINS.",
		"Luna|...Milk.",
	])
	GameState.set_flag("shop_intro_done")
	GameState.checkpoint = "ch3_progress"
	GameState.save_game()
	await luna.walk_path([Vector2(192, 98), Vector2(320, 98), Vector2(320, 84)], 45.0)
	luna.facing = 3
	_arm(0)


func _resume() -> void:
	luna.visible = true
	var i := _progress()
	if i >= 1:
		cooler.texture = SpriteUtil.tex(ENV + "env_cooler_on.png")
	if i >= 3:
		_leave()
		return
	luna.position = [Vector2(320, 84), Vector2(256, 98), Vector2(86, 142)][i]
	luna.facing = 3
	_arm(i)


func _on_interact(id: String) -> void:
	match id:
		"cooler": _do_cooler()
		"tuna": _do_tuna()
		"register": _do_register()
		"luckycat": _do_lucky()
		"board": _do_board()


func _do_cooler() -> void:
	var board := PipeBoard.launch(self, PuzzleDefs.get_def("store"))
	var ok: bool = await board.finished
	if not ok:
		return
	_set_item("cooler", false)
	GameState.lock_input()
	GameState.puzzles_done.append("store")
	AudioManager.play_sfx("zap")
	cooler.texture = SpriteUtil.tex(ENV + "env_cooler_on.png")
	await get_tree().create_timer(1.2).timeout
	await Dialogue.say([
		"The cooler shudders, hums, and lights up. Cold air spills across the floor.",
		"Luna|...Oh. Cold.",
		"She grabs a carton of milk.",
	])
	GameState.set_flag("milk_taken")
	GameState.unlock_input()
	_next()


func _do_tuna() -> void:
	_set_item("tuna", false)
	GameState.lock_input()
	AudioManager.play_sfx("zap", -8.0)
	_burst(Vector2(256, 76))
	await get_tree().create_timer(0.6).timeout
	await Dialogue.say([
		"A flicker of spark runs along the shelf. A small tin of tuna rolls forward",
		"Luna|...Tuna. Okay.",
		"Luna|That's dinner.",
	])
	GameState.set_flag("tuna_taken")
	GameState.unlock_input()
	_next()


func _do_register() -> void:
	_set_item("register", false)
	GameState.lock_input()
	AudioManager.play_sfx("bell")
	await get_tree().create_timer(0.4).timeout
	await Dialogue.say([
		"A little spark taps the counter bell. Luna jumps - then almost laughs.",
		"She leaves a few coins beside the register, carefully, one at a time.",
		
	])
	GameState.set_flag("paid")
	GameState.unlock_input()
	_next()


func _do_lucky() -> void:
	if GameState.has_flag("lucky_seen"):
		return
	GameState.set_flag("lucky_seen")
	_burst(Vector2(101, 142))
	var tw := create_tween().set_loops(4)
	tw.tween_property(lucky, "rotation", 0.15, 0.2)
	tw.tween_property(lucky, "rotation", -0.15, 0.2)
	Dialogue.say([
		"The little ceramic cat on the counter begins to wave.",
		"Luna doesn't see it. But from somewhere outside, something small answers.",
	])


func _do_board() -> void:
	Dialogue.say([
		"A cork board of faded flyers. One is handwritten: STRAY BEHIND THE SHOP. FEED IF YOU CAN.",
		"Underneath, in different handwriting: HE'S STUBBORN. BE PATIENT.",
	])


func _next() -> void:
	var i := _progress()
	GameState.checkpoint = "ch3_progress"
	GameState.save_game()
	for id in ["cooler", "tuna", "register"]:
		_set_item(id, false)
	set_objective("Follow Luna.")
	if i == 1:
		await luna.walk_to(Vector2(256, 98), 45.0)
		luna.facing = 3
		await Dialogue.say(["Luna|...And something for dinner."])
		_arm(1)
	elif i == 2:
		await luna.walk_path([Vector2(200, 98), Vector2(120, 130), Vector2(86, 142)], 45.0)
		luna.facing = 3
		_arm(2)
	else:
		_leave()


func _leave() -> void:
	set_objective("")
	luna.position = Vector2(86, 142) if luna.position.y < 100 else luna.position
	await luna.walk_path([Vector2(192, 150), Vector2(192, 214)], 45.0)
	GameState.checkpoint = "ch3_front"
	GameState.save_game()
	await _fade_black(0.8)
	SceneTransition.change_scene(NEXT)
