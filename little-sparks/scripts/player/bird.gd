class_name Bird
extends Node2D
## An ordinary bird. No powers - it only hops, chirps, flies and perches.
## The AnimatedSprite2D (idle / peck / fly animations) lives in bird.tscn.

@export var z_extra: int = 0

var _t: float = 0.0
var _flying: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite


func _process(delta: float) -> void:
	_t += delta
	z_index = int(position.y) + 1 + z_extra
	var anim := "idle"
	if _flying:
		anim = "fly"
	elif int(_t * 0.7) % 5 == 0 and fmod(_t, 1.0) < 0.15:
		anim = "peck"     # occasional peck / head tilt
	if sprite.animation != anim:
		sprite.play(anim)


func face_toward(x: float) -> void:
	sprite.flip_h = x < position.x


func chirp() -> void:
	AudioManager.play_sfx("chirp", -8.0)
	hop()


func hop() -> void:
	var tw := create_tween()
	tw.tween_property(sprite, "position:y", -4.0, 0.1)
	tw.tween_property(sprite, "position:y", 0.0, 0.1)


## Fly in an arc to `target`. Await it.
func fly_to(target: Vector2, duration: float = 1.5) -> void:
	face_toward(target.x)
	_flying = true
	AudioManager.play_sfx("chirp", -10.0)
	var start := position
	var tw := create_tween()
	tw.tween_method(_fly_step.bind(start, target), 0.0, 1.0, duration)
	await tw.finished
	sprite.position.y = 0.0
	_flying = false
	chirp()


func _fly_step(p: float, start: Vector2, target: Vector2) -> void:
	position = start.lerp(target, p)
	sprite.position.y = -sin(p * PI) * 20.0
