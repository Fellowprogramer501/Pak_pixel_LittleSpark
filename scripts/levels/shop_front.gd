extends LevelBase
## Chapter 3 (part 2) - outside the shop. Luna feeds the stray; the spirit bonds with the cat;
## the player learns cat movement: squeeze through a gap, crawl under the bench, push a crate.
## The street is built as nodes in scenes/levels/shop_front.tscn (the under-bench Area2D is wired to
## _on_under_enter / _on_under_exit there). This script is the story only.

const CARD := "res://scenes/cutscenes/chapter_card.tscn"
const CAT_START := Vector2(228, 122)
const TUTORIAL_FLAGS := ["squeeze_done", "under_done", "push_done"]

var _crate_start: Vector2
var _tutorial: bool = false

@onready var bench: Sprite2D = $Props/Bench
@onready var crate: Crate = $Props/LooseCrate
@onready var spirit: Actor = $Actors/Spirit
@onready var luna: Actor = $Actors/Luna
@onready var cat: Actor = $Actors/Cat
@onready var bird: Bird = $Actors/Bird


func _ready() -> void:
	_begin_level()
	GameState.chapter = "ch3"
	GameState.checkpoint = "ch3_front"
	_crate_start = crate.position
	AudioManager.play_music("music_home", -10.0)
	GameState.save_game()
	if GameState.has_flag("bond_done"):
		_resume()
	else:
		_intro()


func _on_under_enter(body: Node) -> void:
	if body != cat:
		return
	cat.z_force = bench.z_index - 1
	cat.sprite.modulate = Color(0.72, 0.72, 0.88)
	if _tutorial:
		_step("under_done", "Under the bench the world turns to slats of grey light. Nobody can see you here - and you can see everything small.")


func _on_under_exit(body: Node) -> void:
	if body != cat:
		return
	cat.z_force = -99999
	cat.sprite.modulate = Color.WHITE


# ============================== STORY ==============================
func _intro() -> void:
	luna.visible = true
	luna.facing = 0
	await get_tree().create_timer(1.0).timeout
	await Dialogue.say([
		"Luna|...Okay.",
		
		"Something small shifts beside the crates. A cat - brown and grey, ribs a little too visible - watches Luna. It does not run.",
	])
	await luna.walk_to(Vector2(206, 118), 35.0)
	luna.facing = 2
	await Dialogue.say(["Luna|...Oh. Hello.", "Luna|You look hungry. Hang on."])
	GameState.set_flag("front_intro_done")
	set_objective("Luna is struggling with the tin. She could do it with some help.")
	_set_item("tin", true)


func _on_interact(id: String) -> void:
	match id:
		"tin": _do_tin()
		"cat": _bond()
		"nook": _do_nook()


func _do_tin() -> void:
	_set_item("tin", false)
	set_objective("")
	GameState.lock_input()
	AudioManager.play_sfx("pop")
	_burst(Vector2(206, 124))
	await get_tree().create_timer(0.6).timeout
	await Dialogue.say([
		"The sparks help makes it open effortlessly",
		"Luna|...How",
		"Luna| ...",
		"Luna| nevermind",
		"She sets it down on the pavement and steps back.",
	])
	await cat.walk_to(Vector2(214, 126), 25.0)
	cat.facing = 0
	await get_tree().create_timer(1.6).timeout
	await Dialogue.say([
		"The cat stops eating. It looks past Luna's hands, past the tin - straight at you.",
		
	])
	GameState.set_flag("tin_done")
	GameState.unlock_input()
	_set_item("cat", true)
	set_objective("Drift closer to the cat.")


func _bond() -> void:
	_set_item("cat", false)
	set_objective("")
	GameState.lock_input()
	var tw := create_tween()
	tw.tween_property(spirit, "position", cat.position + Vector2(0, -6), 0.9)
	await tw.finished
	AudioManager.play_sfx("zap")
	AudioManager.play_sfx("chime", -4.0)
	await $FlashWhite.fade_to(1.0, 0.5)
	_retire_spirit()
	cat.set_controlled(true)
	ColorManager.set_stage(4, 4.0)
	AudioManager.play_sfx("meow")
	_burst(cat.position + Vector2(0, -6))
	await $FlashWhite.fade_to(0.0, 1.4)
	GameState.set_flag("bond_done")
	GameState.save_game()
	await Dialogue.say([
		"Warmth. Fur. Four paws on cold pavement.",
		"The world is closer now, and louder.",
		"Luna|...Huh. You okay?",
	])
	GameState.unlock_input()
	_start_tutorial()


func _retire_spirit() -> void:
	spirit.set_controlled(false)
	spirit.visible = false
	spirit.position = Vector2(-200, -200)
	spirit.process_mode = Node.PROCESS_MODE_DISABLED


func _resume() -> void:
	_retire_spirit()
	luna.visible = true
	luna.position = Vector2(206, 118)
	luna.facing = 2
	cat.position = Vector2(214, 126)
	cat.facing = 0
	cat.set_controlled(true)
	_start_tutorial()


func _start_tutorial() -> void:
	_tutorial = true
	_set_item("nook", true)
	_update_objective()


func _update_objective() -> void:
	var parts := [
		["squeeze_done", "squeeze through the gap in the crates"],
		["under_done", "crawl under the bench"],
		["push_done", "push the loose crate"],
	]
	var lines := "Try out your new body:"
	for p in parts:
		lines += "\n[" + ("x" if GameState.has_flag(p[0]) else " ") + "] " + p[1]
	set_objective(lines)


func _process(_delta: float) -> void:
	if not _tutorial:
		return
	if cat.position.x > 268:
		_step("squeeze_done", "A tight squeeze. Whiskers brush crates on both sides - and you fit.")
	if crate.position.distance_to(_crate_start) > 14.0:
		_step("push_done", "The crate grinds across the pavement. For something so small, you're surprisingly strong.")


func _done_count() -> int:
	var n := 0
	for f in TUTORIAL_FLAGS:
		if GameState.has_flag(f):
			n += 1
	return n


func _step(flag: String, text: String) -> void:
	if GameState.has_flag(flag):
		return
	GameState.set_flag(flag)
	GameState.save_game()
	AudioManager.play_sfx("meow", -6.0)
	_update_objective()
	if _done_count() >= 3:
		_finish()
	else:
		Dialogue.say([text])


func _do_nook() -> void:
	if GameState.has_flag("nook_seen"):
		return
	GameState.set_flag("nook_seen")
	_set_item("nook", false)
	Dialogue.say(["A dandelion, stubbornly growing behind the crates. People step over it. Cats don't."])


func _finish() -> void:
	_tutorial = false
	set_objective("")
	GameState.lock_input()
	await Dialogue.say([
		"Up on the sign, the bird chirps twice, impatient. Then it's off - over the roofs, towards the rest of the street.",
		"Luna|...Hey. Wait.",
		"Luna|You coming? ...Come on, then.",
	])
	bird.fly_to(Vector2(120, 20), 2.0)
	await _fade_black(1.4)
	GameState.chapter = "ch4"
	GameState.checkpoint = "ch4_start"
	GameState.card = {"title": "Chapter 4 - Through New Eyes", "text": "The cat follows the bird.\n\n(Build 0.3 ends here.)"}
	GameState.save_game()
	GameState.unlock_input()
	SceneTransition.change_scene("res://scenes/levels/backstreets.tscn")
