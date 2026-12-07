extends CanvasLayer
## Autoload (scenes/ui/pause_menu.tscn): Esc pause menu (resume / settings / save & quit to menu).

const MENU_SCENE := "res://scenes/main/main_menu.tscn"

var _open: bool = false

@onready var _root: Control = $Root
@onready var _box: VBoxContainer = $Root/Center/Holder/Buttons
@onready var _settings: SettingsPanel = $Root/Center/Holder/Settings
@onready var _resume_btn: Button = $Root/Center/Holder/Buttons/ResumeButton


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and GameState.in_game:
		if _open:
			close()
		elif not GameState.is_locked():
			open()
		get_viewport().set_input_as_handled()


func open() -> void:
	_open = true
	_root.visible = true
	get_tree().paused = true
	_resume_btn.grab_focus()


func close() -> void:
	_open = false
	_root.visible = false
	_settings.visible = false
	_box.visible = true
	get_tree().paused = false


func _show_settings() -> void:
	_box.visible = false
	_settings.visible = true
	_settings.focus_first()


func _hide_settings() -> void:
	_settings.visible = false
	_box.visible = true
	_resume_btn.grab_focus()


func _quit_to_menu() -> void:
	GameState.save_game()
	GameState.in_game = false
	_open = false
	_root.visible = false
	get_tree().paused = false
	AudioManager.stop_all_loops()
	SceneTransition.change_scene(MENU_SCENE)
