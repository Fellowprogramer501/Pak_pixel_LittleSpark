extends CanvasLayer
## Autoload (scenes/ui/dialogue.tscn): custom dialogue box (swappable for Dialogic 2 later; keep the say() API).
## Usage:  await Dialogue.say(["Luna|Hello.", "A narration line with no speaker."])
## Speakers listed in PORTRAITS get a face on the left of the box.

signal line_advanced

const PORTRAITS := {
	"Luna": "res://assets/ui/luna_face.png",
}

var _typing: bool = false
var _tween: Tween
var _opened_at: int = 0
var _tex_cache: Dictionary = {}

@onready var _panel: PanelContainer = $Panel
@onready var _portrait: TextureRect = $Panel/Row/Portrait
@onready var _name: Label = $Panel/Row/Column/Name
@onready var _text: Label = $Panel/Row/Column/Text
@onready var _arrow: Label = $Panel/Row/Column/Arrow


func say(lines: Array) -> void:
	GameState.lock_input()
	_panel.visible = true
	for entry in lines:
		var speaker := ""
		var text := str(entry)
		if text.contains("|"):
			var parts := text.split("|", true, 1)
			speaker = parts[0]
			text = parts[1]
		await _show_line(speaker, text)
	_panel.visible = false
	GameState.unlock_input()


func _get_portrait(speaker: String) -> Texture2D:
	if not PORTRAITS.has(speaker):
		return null
	var path: String = PORTRAITS[speaker]
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[path]


func _show_line(speaker: String, text: String) -> void:
	_name.text = speaker
	_name.visible = speaker != ""
	var face := _get_portrait(speaker)
	_portrait.texture = face
	_portrait.visible = face != null
	_text.custom_minimum_size.x = 278.0 if face != null else 330.0
	_text.add_theme_color_override("font_color", UIStyle.CREAM if speaker != "" else Color(0.78, 0.74, 0.95))
	_text.text = text
	_text.visible_ratio = 0.0
	_arrow.modulate.a = 0.0
	_typing = true
	_opened_at = Time.get_ticks_msec()
	AudioManager.play_sfx("blip", -8.0)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_text, "visible_ratio", 1.0, maxf(0.3, text.length() * 0.022))
	_tween.finished.connect(_finish_typing)
	await line_advanced


func _finish_typing() -> void:
	_typing = false
	_text.visible_ratio = 1.0
	_arrow.modulate.a = 1.0


func _unhandled_input(event: InputEvent) -> void:
	if not _panel.visible:
		return
	if event.is_action_pressed("advance") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if Time.get_ticks_msec() - _opened_at < 150:
			return
		if _typing:
			if _tween:
				_tween.kill()
			_finish_typing()
		else:
			line_advanced.emit()
