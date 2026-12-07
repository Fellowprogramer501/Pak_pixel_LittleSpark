class_name Actor
extends CharacterBody2D
## Top-down character: optional player control, scripted walking, animation picking.
## Everything visual lives in the character scene (luna.tscn / cat.tscn / spirit.tscn):
##   Sprite (AnimatedSprite2D + SpriteFrames), Shadow, Collision, Sensor (finds Interactables).
## Facing: 0 down, 1 left, 2 right, 3 up. Animations: idle_<dir>, walk_<dir>, or "float" for the spirit.

const DIRS := ["down", "left", "right", "up"]

@export var speed: float = 70.0
@export var controlled: bool = false
@export var floating: bool = false
@export_enum("Down", "Left", "Right", "Up") var facing: int = 0

var z_force: int = -99999
var current_target: Interactable = null

var _anim_t: float = 0.0
var _moving: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sensor: Area2D = $Sensor


func _ready() -> void:
	sensor.monitoring = controlled
	sprite.frame_changed.connect(_on_frame_changed)
	_update_animation()


func _physics_process(_delta: float) -> void:
	if not controlled:
		return
	var dir := Vector2.ZERO
	if not GameState.is_locked():
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var other := c.get_collider()
		if other is Crate:
			(other as Crate).push(-c.get_normal() * speed * 0.5, get_physics_process_delta_time(), self)
	_moving = dir.length() > 0.1
	if _moving:
		_face(dir)
	_update_focus()


func _process(delta: float) -> void:
	_anim_t += delta
	z_index = z_force if z_force != -99999 else int(global_position.y)
	if floating:
		sprite.position.y = sin(_anim_t * 4.0) * 2.0
		return
	_update_animation()


func _update_animation() -> void:
	if floating:
		return
	var anim: String = ("walk_" if _moving else "idle_") + DIRS[facing]
	if sprite.animation != anim:
		sprite.play(anim)


## Footstep sound on the two "step" frames of the walk cycle.
func _on_frame_changed() -> void:
	if _moving and not floating and (sprite.frame == 0 or sprite.frame == 2):
		AudioManager.play_sfx("step", -14.0)


func _face(dir: Vector2) -> void:
	if absf(dir.x) > absf(dir.y):
		facing = 2 if dir.x > 0.0 else 1
	else:
		facing = 0 if dir.y > 0.0 else 3


func _update_focus() -> void:
	var best: Interactable = null
	var best_d := INF
	if not GameState.is_locked():
		for a in sensor.get_overlapping_areas():
			if a is Interactable and (a as Interactable).enabled:
				var d := global_position.distance_to(a.global_position)
				if d < best_d:
					best_d = d
					best = a
	if best != current_target:
		if current_target:
			current_target.set_focus(false)
		current_target = best
		if current_target:
			current_target.set_focus(true)


func _unhandled_input(event: InputEvent) -> void:
	if controlled and event.is_action_pressed("interact") and not GameState.is_locked() and current_target:
		get_viewport().set_input_as_handled()
		var t := current_target
		t.set_focus(false)
		t.interact()


## Scripted walk (ignores collisions). Await it.
func walk_to(target: Vector2, spd: float = 45.0) -> void:
	var d := target - position
	if d.length() < 1.0:
		return
	_face(d)
	_moving = true
	var tw := create_tween()
	tw.tween_property(self, "position", target, d.length() / spd)
	await tw.finished
	_moving = false


func walk_path(points: Array, spd: float = 45.0) -> void:
	for p in points:
		await walk_to(p, spd)


## Hand player control to (or take it from) this actor.
func set_controlled(on: bool) -> void:
	controlled = on
	sensor.set_deferred("monitoring", on)
	if not on:
		_moving = false
		velocity = Vector2.ZERO
		if current_target:
			current_target.set_focus(false)
			current_target = null


## Move a little toward `target` without collisions (followers). Call every frame.
func step_toward(target: Vector2, spd: float, delta: float) -> void:
	var d := target - position
	if d.length() < 1.0:
		_moving = false
		return
	_face(d)
	_moving = true
	position += d.normalized() * minf(spd * delta, d.length())


func stop_moving() -> void:
	_moving = false
