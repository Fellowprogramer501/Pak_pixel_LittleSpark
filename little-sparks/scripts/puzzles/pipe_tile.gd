class_name PipeTile
extends Control
## One square of the circuit puzzle (scenes/ui/pipe_tile.tscn). All the shapes are child nodes
## (Line2D arms, Polygon2D hub, ...); the board tells the tile what to show.
## Direction bits: N=1 E=2 S=4 W=8.

const T := 30.0
const DIR_NAMES := {1: "N", 2: "E", 4: "S", 8: "W"}
const DIR_VEC := {1: Vector2(0, -1), 2: Vector2(1, 0), 4: Vector2(0, 1), 8: Vector2(-1, 0)}
const LIT_ARM := Color(0.2, 0.7, 0.85)
const DARK_ARM := Color(0.5, 0.47, 0.66)
const LIT_HUB := Color(0.95, 1.0, 1.0)

var type: String = "."

@onready var _fill: ColorRect = $Fill
@onready var _border: Panel = $Border
@onready var _blocked: Node2D = $Blocked
@onready var _hub: Polygon2D = $Hub
@onready var _goal_box: ColorRect = $GoalBox
@onready var _flash: ColorRect = $Flash


## Called once by the board right after the tile is added.
func setup(tile_type: String, fixed: bool) -> void:
	type = tile_type
	if type == ".":
		_fill.color = Color(0.1, 0.08, 0.18)
		_border.visible = false
		_blocked.visible = true
		for n in ["Arms", "Cores", "Sparks", "Hub", "Flash"]:
			get_node(n).visible = false
		return
	$SourceRing.visible = type == "S"
	$GoalBox.visible = type == "G"
	$GoalBorder.visible = type == "G"
	$TagLabel.visible = type == "S" or type == "G"
	$TagLabel.text = "IN" if type == "S" else "OUT"
	$FixedMark.visible = fixed


## mask = open sides (after rotation); lit = energy reaches this tile.
func refresh(mask: int, is_lit: bool, solved: bool, flow: float, t: float) -> void:
	if type == ".":
		return
	for bit in DIR_NAMES:
		var n: String = DIR_NAMES[bit]
		var open: bool = (int(mask) & int(bit)) != 0
		var arm: Line2D = get_node("Arms/Arm" + n)
		arm.visible = open
		arm.width = 6.0 if is_lit else 4.0
		arm.default_color = LIT_ARM if is_lit else DARK_ARM
		get_node("Cores/Core" + n).visible = open and is_lit
		var spark: Polygon2D = get_node("Sparks/Spark" + n)
		spark.visible = open and is_lit
		if spark.visible:
			spark.position = Vector2(T / 2.0, T / 2.0) + (DIR_VEC[bit] as Vector2) * (T * 0.3 + fmod(t * 14.0, T * 0.4))
	_hub.color = LIT_HUB if is_lit else DARK_ARM
	_hub.scale = Vector2.ONE if is_lit else Vector2(0.75, 0.75)
	if type == "G":
		_goal_box.color = Color(1.0, 0.92, 0.5) if is_lit else Color(0.2, 0.17, 0.35)
	_flash.color.a = 0.3 * sin(flow * PI) if (solved and is_lit) else 0.0
