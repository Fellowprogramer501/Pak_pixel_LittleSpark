extends CanvasLayer
## Chapter title that fades in, holds, fades out (see level_title.tscn).

@onready var title: Label = $Title


func show_title(text: String) -> void:
	title.text = text
	var tw := create_tween()
	tw.tween_property(title, "modulate:a", 1.0, 0.8)
	tw.tween_interval(2.0)
	tw.tween_property(title, "modulate:a", 0.0, 0.8)
