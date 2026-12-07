class_name SettingsPanel
extends PanelContainer
## Volume + fullscreen (settings_panel.tscn). Emits `closed` when the Back button is pressed.

signal closed

@onready var _music: HSlider = $Content/MusicRow/MusicSlider
@onready var _sfx: HSlider = $Content/SfxRow/SfxSlider
@onready var _fullscreen: CheckBox = $Content/FullscreenCheck


func _ready() -> void:
	# set the starting values first; the scene's signal connections are made already, so block them briefly
	_music.set_value_no_signal(GameState.music_volume)
	_sfx.set_value_no_signal(GameState.sfx_volume)
	_fullscreen.set_pressed_no_signal(GameState.fullscreen)


func _on_music_changed(value: float) -> void:
	GameState.music_volume = value
	AudioManager.apply_volumes()


func _on_sfx_changed(value: float) -> void:
	GameState.sfx_volume = value
	AudioManager.apply_volumes()
	AudioManager.play_sfx("click")


func _on_fullscreen_toggled(on: bool) -> void:
	GameState.fullscreen = on
	GameState.apply_fullscreen()


func _on_back_pressed() -> void:
	GameState.save_settings()
	closed.emit()


func focus_first() -> void:
	_music.grab_focus()
