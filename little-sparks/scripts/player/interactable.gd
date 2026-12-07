class_name Interactable
extends Area2D
## Something the player can press E on. Shows a small prompt while focused.
## The collision circle and the prompt label are child nodes of interactable.tscn; `radius` here
## only resizes the circle (and lifts the label) when the level starts.

signal interacted

## Used by levels to tell interactables apart in _on_interact(id).
@export var id: String = ""
@export var prompt: String = "Interact"
@export var radius: float = 14.0
@export var enabled: bool = true

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _label: Label = $PromptLabel


func _ready() -> void:
	add_to_group("interactables")
	(_shape.shape as CircleShape2D).radius = radius
	_label.text = "E  " + prompt
	_label.position = Vector2(-45, -radius - 16)
	_label.visible = false


func set_focus(on: bool) -> void:
	if _label:
		_label.visible = on and enabled


func interact() -> void:
	if not enabled:
		return
	AudioManager.play_sfx("click", -6.0)
	interacted.emit()
