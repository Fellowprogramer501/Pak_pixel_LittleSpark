extends LevelBase
## Chapter 4 - Through New Eyes. The player is the cat. A 1152px strip of back lanes in three parts:
## 1) the alley (follow the bird, small discoveries)  2) the courtyard behind a fence gap: push two crates
## onto two plates to open the gate for Luna  3) the lot: crawl under a van to reach the end of the lane.
## The lanes are built as nodes in scenes/levels/backstreets.tscn (ground layers, fence, gate with its blocking body,
## van, plates, crates, ants, the under-van Area2D wired to _on_under_enter / _on_under_exit, the cat's camera).
## This script is the story only.

const W := 1152
const CARD := "res://scenes/cutscenes/chapter_card.tscn"
const BIRD_WP := [Vector2(70, 78), Vector2(250, 80), Vector2(392, 150), Vector2(560, 80), Vector2(720, 100), Vector2(932, 108), Vector2(1100, 70)]
const LUNA_GATE_X := 364.0
const LUNA_VAN_X := 856.0
const CRATE_STARTS := [Vector2(590, 140), Vector2(620, 172)]
const PLATE_POS := [Vector2(704, 112), Vector2(712, 164)]
const CALLOUTS := ["Luna|I'm still here! Did you find a way yet?", "Luna|Still here! Any luck with that gate?", "Luna|I'm right on this side! Find a way through?"]
const MEW_LINES := ["Luna|I'm coming.", "Luna|...You're a bossy one.", "Luna|Okay, okay. Lead on.", "Luna|One second."]
const DISCOVERIES := {
	"ants": {
		"lines": ["Ants. A whole road of them, each carrying a piece of something much bigger than itself, all in step."],
		"luna": ["Luna|...Look at them go.", "Luna|Where are they all going?", "She watches them for longer than she means to."],
	},
	"cap": {
		"lines": ["A bottle cap lying in a patch of light. From down here it's a small gold coin."],
		"luna": ["Luna|Huh. It's pretty."],
	},
	"sunflowers": {
		"lines": ["Sunflowers, taller than anyone from where you stand. Every face is turned the same way, towards the light."],
		"luna": ["Luna|I didn't know these grew back here."],
	},
	"laundry": {
		"lines": ["Sheets on a line, breathing in and out like sleeping giants. Their shadows ripple across the grass."],
		"luna": ["Luna|Someone lives here. Someone hangs washing out and watches it dry.", "Luna|...That's nice, actually."],
	},
	"barrel": {
		"lines": ["A rain barrel. You lean over the edge. A cat looks back at you - with a faint blue-white glint in its eyes.", "You aren't entirely sure who is looking at whom."],
		"luna": ["Luna|Your eyes caught the light just then. Like a little spark.", "Luna|...Weird.", "Luna| but cool."],
	},
}

var plates: Array[Sprite2D] = []
var crates: Array[Crate] = []
var _plate_on_state: Array = [false, false]
var _plate_off: Texture2D
var _plate_on: Texture2D
var _bird_i: int = 0
var _bird_flying: bool = false
var _follow: bool = true
var _final_started: bool = false

@onready var gate_sprite: Sprite2D = $Props/Gate
@onready var gate_shape: CollisionShape2D = $Props/Gate/Body/Shape
@onready var van: Sprite2D = $Props/Van
@onready var luna: Actor = $Actors/Luna
@onready var cat: Actor = $Actors/Cat
@onready var bird: Bird = $Actors/Bird


func _ready() -> void:
	_begin_level()
	GameState.chapter = "ch4"
	if GameState.checkpoint != "ch4_progress":
		GameState.checkpoint = "ch4_start"
	_plate_off = SpriteUtil.tex(ENV + "env_plate_off.png")
	_plate_on = SpriteUtil.tex(ENV + "env_plate_on.png")
	for p in $Props/Plates.get_children():
		plates.append(p as Sprite2D)
	for c in $Props/Crates.get_children():
		crates.append(c as Crate)
	_start_ants()
	AudioManager.play_music("music_home", -10.0)
	GameState.save_game()
	if GameState.has_flag("gate_open"):
		_resume_open()
	elif GameState.has_flag("ch4_intro_done"):
		_resume_start()
	else:
		_intro()


## The ants march along the alley forever (the six Ant sprites are nodes under Props/Ants).
func _start_ants() -> void:
	var i := 0
	for ant in $Props/Ants.get_children():
		var x0: float = ant.position.x
		create_tween().set_loops().tween_property(ant, "position:x", 200.0, 6.0 + i * 0.4).from(x0)
		i += 1


func _on_under_enter(body: Node) -> void:
	if body != cat:
		return
	cat.z_force = van.z_index - 1
	cat.sprite.modulate = Color(0.72, 0.72, 0.88)


func _on_under_exit(body: Node) -> void:
	if body != cat:
		return
	cat.z_force = -99999
	cat.sprite.modulate = Color.WHITE
	if cat.position.x > 960.0 and not GameState.has_flag("van_passed"):
		GameState.set_flag("van_passed")
		GameState.save_game()
		_refresh_objective()


# ============================== STORY ==============================
func _intro() -> void:
	_show_title("Chapter 4 - Through New Eyes")
	GameState.lock_input()
	await get_tree().create_timer(2.0).timeout
	await Dialogue.say([
		"Everything is bigger now. Everything is nearer.",
		"On the fence, the bird chirps once and looks at you as though you were late.",
		"Luna|You're really following that bird? ...Okay."," Okay. Lead the way.",
	])
	GameState.set_flag("ch4_intro_done")
	GameState.checkpoint = "ch4_progress"
	GameState.save_game()
	GameState.unlock_input()
	_refresh_objective()


func _resume_start() -> void:
	_refresh_objective()


func _resume_open() -> void:
	gate_sprite.texture = SpriteUtil.tex(ENV + "env_gate_open.png")
	gate_shape.set_deferred("disabled", true)
	for i in 2:
		crates[i].position = PLATE_POS[i]
		plates[i].texture = _plate_on
	cat.position = Vector2(800, 126)
	luna.position = Vector2(770, 126)
	_bird_i = 4
	bird.position = BIRD_WP[4]
	_refresh_objective()


func _refresh_objective() -> void:
	if not GameState.has_flag("gate_open"):
		if GameState.has_flag("luna_blocked"):
			set_objective("Luna is stuck behind the gate.\nTwo plates, two crates. (R resets the crates)")
		else:
			set_objective("Follow the bird. Look closely at things.")
	elif not GameState.has_flag("van_passed"):
		set_objective("The lane is blocked by a van. Look low.")
	else:
		set_objective("Follow the bird to the end of the lane.")


func _on_interact(id: String) -> void:
	if id == "luna":
		AudioManager.play_sfx("meow", -4.0)
		Dialogue.say([MEW_LINES[randi() % MEW_LINES.size()]])
	else:
		_discover(id)


func _discover(id: String) -> void:
	if GameState.has_flag("disc_" + id):
		return
	GameState.set_flag("disc_" + id)
	_set_item(id, false)
	GameState.lock_input()
	var data: Dictionary = DISCOVERIES[id]
	var lines: Array = (data["lines"] as Array).duplicate()
	var behind_fence := not GameState.has_flag("gate_open") and cat.position.x > 392.0
	if behind_fence and luna.visible:
		# Luna can't follow through the fence: she calls out from her side instead of walking through it
		lines.append(CALLOUTS[randi() % CALLOUTS.size()])
	elif _follow and luna.visible and luna.position.distance_to(cat.position) < 160.0:
		lines.append_array(data["luna"])
		var spot := cat.position + Vector2(-22, 0)
		if not GameState.has_flag("gate_open"):
			spot.x = minf(spot.x, LUNA_GATE_X)
		await luna.walk_to(spot, 40.0)
		luna.facing = 2
	AudioManager.play_sfx("meow", -8.0)
	await Dialogue.say(lines)
	GameState.save_game()
	GameState.unlock_input()


func _process(delta: float) -> void:
	_update_follow(delta)
	_update_bird()
	_update_plates()
	_check_luna_events()
	if not _final_started and cat.position.x > 1086.0 and GameState.has_flag("gate_open") and GameState.has_flag("van_passed"):
		_final()


func _update_follow(delta: float) -> void:
	if not _follow or not luna.visible:
		return
	if GameState.is_locked():
		luna.stop_moving()
		return
	var target := cat.position
	target.x = minf(target.x, LUNA_VAN_X if GameState.has_flag("gate_open") else LUNA_GATE_X)
	if luna.position.distance_to(target) > 46.0:
		luna.step_toward(target, 38.0, delta)
	else:
		luna.stop_moving()


func _update_bird() -> void:
	if _bird_flying or _bird_i >= BIRD_WP.size() - 1:
		return
	if cat.position.distance_to(bird.position) > 56.0:
		return
	var nxt := _bird_i + 1
	if nxt == 3 and cat.position.x < 404.0:
		return
	if nxt == 5 and not GameState.has_flag("gate_open"):
		return
	if nxt == 6 and not GameState.has_flag("van_passed"):
		return
	_bird_next()


func _bird_next() -> void:
	_bird_flying = true
	_bird_i += 1
	await bird.fly_to(BIRD_WP[_bird_i], 1.3)
	_bird_flying = false


func _update_plates() -> void:
	if GameState.has_flag("gate_open"):
		return
	var pressed := 0
	for i in 2:
		var on := false
		for c in crates:
			if c.position.distance_to(PLATE_POS[i]) < 8.0:
				on = true
		if on != _plate_on_state[i]:
			_plate_on_state[i] = on
			plates[i].texture = _plate_on if on else _plate_off
			AudioManager.play_sfx("plate", -4.0)
		if on:
			pressed += 1
	if pressed == 2:
		_open_gate()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset_puzzle") and not GameState.is_locked() and not GameState.has_flag("gate_open"):
		for i in 2:
			crates[i].position = CRATE_STARTS[i]
		AudioManager.play_sfx("powerdown", -14.0)


func _open_gate() -> void:
	GameState.set_flag("gate_open")
	GameState.checkpoint = "ch4_progress"
	GameState.save_game()
	GameState.lock_input()
	AudioManager.play_sfx("gate")
	gate_sprite.texture = SpriteUtil.tex(ENV + "env_gate_open.png")
	gate_shape.set_deferred("disabled", true)
	ColorManager.set_stage(5, 4.0)
	await get_tree().create_timer(1.0).timeout
	await Dialogue.say(["Far away, a latch clicks. A gate swings open - you feel it more than hear it."])
	if luna.visible:
		await Dialogue.say(["Luna|Oh! It's open. ...Hold on, I'm coming."])
		await luna.walk_to(Vector2(430, 128), 40.0)
	GameState.unlock_input()
	_refresh_objective()


func _check_luna_events() -> void:
	if not _follow or not luna.visible or GameState.is_locked():
		return
	if not GameState.has_flag("gate_open"):
		# the cat has squeezed into the courtyard while Luna is still on the far side of the fence
		if cat.position.x > 410.0 and luna.position.x > 310.0 and not GameState.has_flag("luna_blocked"):
			_luna_blocked()
	elif not GameState.has_flag("luna_around") and luna.position.x > LUNA_VAN_X - 6.0 and cat.position.x > 890.0:
		_luna_around()


func _luna_blocked() -> void:
	GameState.set_flag("luna_blocked")
	GameState.lock_input()
	luna.stop_moving()
	await Dialogue.say([
		"Luna|Hey - that's too narrow for me.",
		"She grips the fence. The gate has a latch on the far side, and you are on the wrong side of it to matter.",
		"Luna|Go on. See if there's a way to open it. I'll wait here.",
	])
	GameState.unlock_input()
	_refresh_objective()


func _luna_around() -> void:
	GameState.set_flag("luna_around")
	GameState.lock_input()
	luna.stop_moving()
	await Dialogue.say([
		"Luna|...That's a van. I'm not crawling under a van.",
		"Luna|I'll go around. There has to be a way - the lane must come out somewhere.",
	])
	_set_item("luna", false)
	_follow = false
	await luna.walk_path([Vector2(LUNA_VAN_X - 30.0, 190), Vector2(LUNA_VAN_X - 30.0, 236)], 45.0)
	luna.visible = false
	GameState.unlock_input()


func _final() -> void:
	_final_started = true
	set_objective("")
	GameState.lock_input()
	cat.set_controlled(false)
	cat.facing = 2
	luna.position = Vector2(W + 40, cat.position.y)   # arrives from the side street at the end of the lane
	luna.visible = true
	bird.fly_to(Vector2(1120, 22), 2.0)
	await luna.walk_to(cat.position + Vector2(30, 0), 40.0)
	luna.facing = 1
	await Dialogue.say([
		"Luna|...There you are. You scared me.",
		"She is out of breath. She must have gone all the way round the block - there is a whole street on the other side of those buildings.",
		"She crouches, and looks at where you've brought her: a quiet corner of the neighbourhood she has never once seen.",
		"Luna|I didn't know the back lanes went this way. I've lived here for... a long time.",
		"Luna|I think I forgot to look.",
	])
	await cat.walk_to(luna.position + Vector2(-9, 0), 30.0)
	cat.facing = 2
	AudioManager.play_sfx("meow", -6.0)
	var bump := create_tween()
	bump.tween_property(cat, "position:x", cat.position.x + 3.0, 0.12)
	bump.tween_property(cat, "position:x", cat.position.x, 0.12)
	bump.tween_property(cat, "position:x", cat.position.x + 3.0, 0.12)
	bump.tween_property(cat, "position:x", cat.position.x, 0.12)
	await bump.finished
	_burst(cat.position + Vector2(5, -10))
	await Dialogue.say([
		"You press your head into her hand. She lets you.",
		"The bird chirps from the roof.",
		"Luna|...Okay. Let's go home.",
	])
	await _fade_black(1.4)
	GameState.chapter = "ch5"
	GameState.checkpoint = "ch5_start"
	GameState.card = {"title": "Chapter 5 - A Little Spark", "text": "Luna and the cat head home.\n\n(Build 0.4 ends here.)"}
	GameState.save_game()
	GameState.unlock_input()
	SceneTransition.change_scene("res://scenes/levels/home.tscn")
