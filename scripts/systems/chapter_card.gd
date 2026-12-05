extends Control
## Simple title card shown between chapters (chapter_card.tscn). Reads GameState.card; Space returns to the menu.

@onready var _title: Label = $Center/Box/Title
@onready var _body: Label = $Center/Box/Body


func _ready() -> void:
	GameState.in_game = false
	_title.text = str(GameState.card.get("title", ""))
	_body.text = str(GameState.card.get("text", ""))
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("advance"):
		set_process_unhandled_input(false)
		SceneTransition.change_scene("res://scenes/main/main_menu.tscn")
