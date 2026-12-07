extends Control
## Main menu (scenes/main/main_menu.tscn). The layout, buttons, icons and panels are all nodes in the scene;
## this script only wires up behaviour.

const APARTMENT := "res://scenes/levels/apartment.tscn"
const NEIGHBOURHOOD := "res://scenes/levels/neighbourhood.tscn"

@onready var _spark: Sprite2D = $Spark
@onready var _menu: VBoxContainer = $Menu
@onready var _new_btn: Button = $Menu/NewGameButton
@onready var _continue_btn: Button = $Menu/ContinueButton
@onready var _overlay: CenterContainer = $Overlay
@onready var _settings: SettingsPanel = $Overlay/SettingsPanel
@onready var _credits: PanelContainer = $Overlay/CreditsPanel
@onready var _credits_back: Button = $Overlay/CreditsPanel/Content/BackButton

var _first: Button


func _ready() -> void:
	GameState.in_game = false
	GameState.reset_locks()
	get_tree().paused = false
	ColorManager.refresh_instant()
	# floating spark, left of the buttons
	var tw := create_tween().set_loops()
	tw.tween_property(_spark, "position:y", 96.0, 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_spark, "position:y", 104.0, 1.2).set_trans(Tween.TRANS_SINE)
	# Continue is only available with a save file
	_continue_btn.disabled = not GameState.has_save()
	_continue_btn.get_node("Icon").modulate.a = 0.4 if _continue_btn.disabled else 1.0
	_first = _new_btn if _continue_btn.disabled else _continue_btn
	AudioManager.play_music("music_home")
	_first.grab_focus()


# ============================== PANELS ==============================
func _on_settings_pressed() -> void:
	_open_panel(_settings)


func _on_credits_pressed() -> void:
	_open_panel(_credits)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _open_panel(panel: Control) -> void:
	_menu.visible = false
	_overlay.visible = true
	_settings.visible = false
	_credits.visible = false
	panel.visible = true
	if panel == _settings:
		_settings.focus_first()
	else:
		_credits_back.grab_focus()


func _close_panels() -> void:
	_overlay.visible = false
	_menu.visible = true
	_first.grab_focus()


# ============================== START / CONTINUE ==============================
func _on_new() -> void:
	GameState.new_game()
	GameState.save_game()
	AudioManager.stop_all_loops()
	SceneTransition.change_scene(APARTMENT)


func _on_continue() -> void:
	if not GameState.load_game():
		return
	AudioManager.stop_all_loops()
	if GameState.checkpoint == "ch5_end":
		SceneTransition.change_scene("res://scenes/cutscenes/ending.tscn")
	elif GameState.checkpoint in ["ch5_start", "ch5_progress"]:
		SceneTransition.change_scene("res://scenes/levels/home.tscn")
	elif GameState.checkpoint in ["ch4_start", "ch4_progress"]:
		SceneTransition.change_scene("res://scenes/levels/backstreets.tscn")
	elif GameState.checkpoint == "ch3_front":
		SceneTransition.change_scene("res://scenes/levels/shop_front.tscn")
	elif GameState.checkpoint in ["ch3_start", "ch3_progress"]:
		SceneTransition.change_scene("res://scenes/levels/shop.tscn")
	elif GameState.checkpoint in ["ch2_start", "ch2_progress"]:
		SceneTransition.change_scene(NEIGHBOURHOOD)
	else:
		SceneTransition.change_scene(APARTMENT)
