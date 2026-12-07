extends Control
## Ending lines + credits (ending.tscn). Space skips ahead; on the last card Space returns to the menu.

var _skip: bool = false
var _end: bool = false

@onready var _label: Label = $Center/Card


func _ready() -> void:
	GameState.in_game = false
	_run()


func _wait(seconds: float) -> void:
	var t := 0.0
	while t < seconds and not _skip:
		await get_tree().process_frame
		t += get_process_delta_time()
	_skip = false


func _card(text: String, size: int, color: Color, hold: float) -> void:
	_label.text = text
	_label.add_theme_font_size_override("font_size", size)
	_label.add_theme_color_override("font_color", color)
	var tw := create_tween()
	tw.tween_property(_label, "modulate:a", 1.0, 1.5)
	await tw.finished
	await _wait(hold)
	var tw2 := create_tween()
	tw2.tween_property(_label, "modulate:a", 0.0, 1.2)
	await tw2.finished


func _run() -> void:
	await get_tree().create_timer(1.0).timeout
	await _card("The world hasn't necessarily changed.", 12, UIStyle.CREAM, 3.0)
	await _card("Luna has simply started noticing it again.", 12, UIStyle.PINK, 3.5)
	await _card("LITTLE SPARKS - By Team Bombocat", 28, UIStyle.CYAN, 3.0)
	await _card("Thank you for playing.", 10, UIStyle.CREAM, 5.0)
	_label.text = "Press Space to return to the menu"
	_label.add_theme_font_size_override("font_size", 9)
	_label.add_theme_color_override("font_color", UIStyle.DIM)
	_end = true
	create_tween().tween_property(_label, "modulate:a", 1.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("advance"):
		if _end:
			set_process_unhandled_input(false)
			SceneTransition.change_scene("res://scenes/main/main_menu.tscn")
		else:
			_skip = true
