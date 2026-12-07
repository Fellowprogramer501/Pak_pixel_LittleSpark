class_name PipeBoard
extends CanvasLayer
## Abstract electrical-routing puzzle (scenes/ui/pipe_board.tscn). Rotate conductor pieces until energy flows from IN to OUT.
## Lit pieces are shown with thicker lines, a white core and spark dots (not colour alone).
## Keys: arrows/WASD select, E/Space/Enter/click rotate, R reset, H hint, Esc leave.
## The board's frame, labels, cursor and hint box are nodes in the scene; each square is a pipe_tile.tscn instance
## (instanced here because the grid size depends on the puzzle).

signal finished(success: bool)

const T := 30
const BASE := {"S": 2, "G": 1, "L": 5, "C": 3, "T": 7, "X": 15, ".": 0}   # bits: N1 E2 S4 W8
const TILE_SCENE := "res://scenes/ui/pipe_tile.tscn"

var def: Dictionary = {}
var cols: int = 0
var rows: int = 0
var cells: Array = []
var origin: Vector2 = Vector2.ZERO
var cursor: Vector2i = Vector2i.ZERO
var lit: Dictionary = {}
var solved: bool = false
var hint_cell: Vector2i = Vector2i(-1, -1)
var flow: float = 0.0
var _t: float = 0.0
var _tiles: Array = []

@onready var _board: Control = $Board
@onready var _grid: Control = $Board/Grid
@onready var _cursor_box: Panel = $Board/Cursor
@onready var _hint_box: Panel = $Board/HintFrame
@onready var _status: Label = $Board/Status
@onready var _hint_text: Label = $Board/HintText


static func launch(host: Node, puzzle_def: Dictionary) -> PipeBoard:
	var board: PipeBoard = load("res://scenes/ui/pipe_board.tscn").instantiate()
	board.def = puzzle_def
	host.add_child(board)
	return board


func _ready() -> void:
	$Board/Title.text = str(def.get("title", "Circuit"))
	$Board/Subtitle.text = str(def.get("subtitle", ""))
	var grid: Array = def["grid"]
	rows = grid.size()
	for r in rows:
		var toks: PackedStringArray = (grid[r] as String).split(" ", false)
		cols = toks.size()
		var row: Array = []
		for c in cols:
			var tok: String = toks[c]
			var t := tok.substr(0, 1)
			var rot := int(tok.substr(1, 1))
			row.append({"type": t, "rot": rot, "init": rot, "fixed": t in ["S", "G", "."]})
		cells.append(row)
	origin = Vector2((384.0 - cols * T) / 2.0, 52.0)
	_grid.position = origin
	_build_tiles()
	for r in rows:
		for c in cols:
			if not cells[r][c]["fixed"] and cursor == Vector2i.ZERO:
				cursor = Vector2i(c, r)
	GameState.lock_input()
	_recompute()
	_refresh_view()


func _build_tiles() -> void:
	var tile_scene: PackedScene = load(TILE_SCENE)
	for r in rows:
		var row: Array = []
		for c in cols:
			var tile: PipeTile = tile_scene.instantiate()
			tile.position = Vector2(c * T, r * T)
			_grid.add_child(tile)
			tile.setup(cells[r][c]["type"], cells[r][c]["fixed"])
			row.append(tile)
		_tiles.append(row)


static func rot_mask(m: int, r: int) -> int:
	for i in r:
		m = ((m << 1) & 15) | ((m >> 3) & 1)
	return m


func _mask(p: Vector2i) -> int:
	var cell: Dictionary = cells[p.y][p.x]
	return rot_mask(BASE[cell["type"]], cell["rot"])


func _dir(bit: int) -> Vector2i:
	match bit:
		1: return Vector2i(0, -1)
		2: return Vector2i(1, 0)
		4: return Vector2i(0, 1)
		_: return Vector2i(-1, 0)


func _recompute() -> void:
	lit.clear()
	var start := Vector2i(-1, -1)
	var goal := Vector2i(-1, -1)
	for r in rows:
		for c in cols:
			if cells[r][c]["type"] == "S":
				start = Vector2i(c, r)
			elif cells[r][c]["type"] == "G":
				goal = Vector2i(c, r)
	if start.x < 0:
		return
	var stack: Array = [start]
	lit[start] = true
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		var m := _mask(p)
		for bit in [1, 2, 4, 8]:
			if (m & bit) == 0:
				continue
			var q: Vector2i = p + _dir(bit)
			if q.x < 0 or q.y < 0 or q.x >= cols or q.y >= rows or lit.has(q):
				continue
			var opp: int = ((bit << 2) | (bit >> 2)) & 15
			if (_mask(q) & opp) != 0:
				lit[q] = true
				stack.append(q)
	if lit.has(goal) and not solved:
		_on_solved()


func _on_solved() -> void:
	solved = true
	hint_cell = Vector2i(-1, -1)
	AudioManager.play_sfx("zap")
	var tw := create_tween()
	tw.tween_property(self, "flow", 1.0, 0.9)
	tw.tween_interval(0.7)
	tw.tween_callback(_close.bind(true))


func _close(success: bool) -> void:
	GameState.unlock_input()
	finished.emit(success)
	queue_free()


func _input(event: InputEvent) -> void:
	if solved:
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		_close(false)
	elif event.is_action_pressed("move_left"):
		_move(-1, 0)
	elif event.is_action_pressed("move_right"):
		_move(1, 0)
	elif event.is_action_pressed("move_up"):
		_move(0, -1)
	elif event.is_action_pressed("move_down"):
		_move(0, 1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("advance"):
		_rotate(cursor)
	elif event.is_action_pressed("reset_puzzle"):
		_reset()
	elif event.is_action_pressed("hint"):
		_hint()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p := (_board.get_local_mouse_position() - origin) / float(T)
		var cell := Vector2i(floori(p.x), floori(p.y))
		if cell.x >= 0 and cell.y >= 0 and cell.x < cols and cell.y < rows:
			cursor = cell
			_rotate(cell)
	else:
		return
	get_viewport().set_input_as_handled()


func _move(dx: int, dy: int) -> void:
	cursor = Vector2i(clampi(cursor.x + dx, 0, cols - 1), clampi(cursor.y + dy, 0, rows - 1))
	AudioManager.play_sfx("blip", -10.0)


func _rotate(p: Vector2i) -> void:
	var cell: Dictionary = cells[p.y][p.x]
	if cell["fixed"]:
		AudioManager.play_sfx("blip", -14.0)
		return
	cell["rot"] = (int(cell["rot"]) + 1) % 4
	hint_cell = Vector2i(-1, -1)
	AudioManager.play_sfx("click")
	_recompute()


func _reset() -> void:
	for r in rows:
		for c in cols:
			cells[r][c]["rot"] = cells[r][c]["init"]
	hint_cell = Vector2i(-1, -1)
	AudioManager.play_sfx("powerdown", -14.0)
	_recompute()


func _hint() -> void:
	for pc in def.get("path", []):
		var p := Vector2i(pc[0], pc[1])
		if _mask(p) != rot_mask(BASE[cells[p.y][p.x]["type"]], pc[2]):
			hint_cell = p
			cursor = p
			return
	hint_cell = Vector2i(-1, -1)


func _process(delta: float) -> void:
	_t += delta
	_refresh_view()


func _refresh_view() -> void:
	for r in rows:
		for c in cols:
			var p := Vector2i(c, r)
			(_tiles[r][c] as PipeTile).refresh(_mask(p), lit.has(p), solved, flow, _t)
	_cursor_box.position = origin + Vector2(cursor.x * T, cursor.y * T) - Vector2(1, 1)
	_hint_box.visible = hint_cell.x >= 0
	if _hint_box.visible:
		var hr := Rect2(origin + Vector2(hint_cell.x * T, hint_cell.y * T), Vector2(T, T)).grow(2.0 + sin(_t * 8.0) * 1.5)
		_hint_box.position = hr.position - Vector2(1, 1)
		_hint_box.size = hr.size + Vector2(2, 2)
	_hint_text.visible = hint_cell.x >= 0
	_status.text = "Connected!" if solved else ("Energy is flowing... keep going." if lit.size() > 1 else "Route the spark from IN to OUT.")
	_status.position.y = origin.y + rows * T + 6
	_hint_text.position.y = origin.y + rows * T + 18
