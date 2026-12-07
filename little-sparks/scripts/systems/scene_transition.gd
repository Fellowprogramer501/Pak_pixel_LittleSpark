extends CanvasLayer
## Autoload (scenes/ui/scene_transition.tscn): fade-to-colour scene changes.

@onready var _rect: ColorRect = $Fade


func fade_out(duration: float = 0.5) -> void:
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 1.0, duration)
	await tw.finished


func fade_in(duration: float = 0.5) -> void:
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 0.0, duration)
	await tw.finished


func change_scene(path: String) -> void:
	await fade_out()
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_in()
