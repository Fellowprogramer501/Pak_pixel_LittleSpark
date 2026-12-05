extends CanvasLayer
## Full-screen colour cover used for fades to black / white flashes (see screen_fade.tscn).
## Pick the colour and starting state on the instance in the level scene.

@export var color: Color = Color.BLACK
@export var start_opaque: bool = false

@onready var cover: ColorRect = $Cover


func _ready() -> void:
	cover.color = color
	cover.modulate.a = 1.0 if start_opaque else 0.0


func set_alpha(a: float) -> void:
	cover.modulate.a = a


## Tween the cover to `alpha`. Await it.
func fade_to(alpha: float, duration: float = 1.2) -> void:
	var tw := create_tween()
	tw.tween_property(cover, "modulate:a", alpha, duration)
	await tw.finished
