class_name SketchOverlay
extends CanvasLayer
## Luna's drawing (scenes/ui/sketch_overlay.tscn): pencil strokes appear one by one on a sketchbook page
## (a flower, the bird, the cat), then a soft colour wash fades in. Space hurries the drawing, then closes it.
## The strokes are Line2D nodes and the colour fills are Polygon2D nodes under Drawing/ in the scene -
## edit them in the editor; this script only reveals them over time.

signal finished

var progress: float = 0.0
var wash: float = 0.0

var _lines: Array[Line2D] = []
var _full_points: Array = []
var _total: int = 0
var _tw: Tween
var _drawn: bool = false
var _t: float = 0.0

@onready var _fills: Node2D = $Drawing/Fills
@onready var _hint: Label = $Hint


static func launch(host: Node) -> SketchOverlay:
	var overlay: SketchOverlay = load("res://scenes/ui/sketch_overlay.tscn").instantiate()
	host.add_child(overlay)
	return overlay


func _ready() -> void:
	GameState.lock_input()
	for node in $Drawing/Strokes.get_children():
		var line := node as Line2D
		_lines.append(line)
		_full_points.append(line.points)
		_total += line.points.size()
		line.points = PackedVector2Array()
	_tw = create_tween()
	_tw.tween_property(self, "progress", 1.0, 14.0)
	_tw.finished.connect(_on_drawn)


func _on_drawn() -> void:
	if _drawn:
		return
	_drawn = true
	progress = 1.0
	var tw := create_tween()
	tw.tween_property(self, "wash", 1.0, 3.0)


func _input(event: InputEvent) -> void:
	if not (event.is_action_pressed("advance") or event.is_action_pressed("interact")):
		return
	get_viewport().set_input_as_handled()
	if _t < 0.4:
		return
	if not _drawn:
		if _tw:
			_tw.kill()
		_on_drawn()
	elif wash >= 0.99:
		GameState.unlock_input()
		finished.emit()
		queue_free()


func _process(delta: float) -> void:
	_t += delta
	_fills.modulate.a = wash
	var remaining := int(progress * _total)
	for i in _lines.size():
		var pts: PackedVector2Array = _full_points[i]
		if remaining < 2:
			_lines[i].points = PackedVector2Array()
			continue
		var n := mini(remaining, pts.size())
		_lines[i].points = pts.slice(0, n)
		remaining -= pts.size()
	_hint.text = "Press Space to continue" if (_drawn and wash >= 0.99) else ("" if _drawn else "Space to hurry")
