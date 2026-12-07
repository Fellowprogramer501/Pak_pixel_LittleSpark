extends CanvasLayer
## Level HUD: the objective line in the bottom-left corner (see hud.tscn).

@onready var objective: Label = $Objective


func set_text(text: String) -> void:
	objective.text = text
