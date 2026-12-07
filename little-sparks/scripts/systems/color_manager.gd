extends Node
## Autoload: story-driven colour restoration.
## Every sprite in the scenes uses one of the shared per-group materials in res://resources/materials/
## (mat_base.tres, mat_luna.tres, ...). Each group is one ShaderMaterial whose saturation is tweened
## towards the current stage's target - so a prop's colour group is just which material you give it.

signal stage_changed(stage: int)

const SHADER: Shader = preload("res://assets/shaders/color_restore.gdshader")
const MATERIAL_DIR := "res://resources/materials/"
const GROUPS := ["base", "spirit", "lamp", "plant", "tree", "flower", "water", "window", "cat", "luna", "bird"]

# Stage 1 Monochrome ... 6 Ending. Unlisted groups fall back to "base".
const STAGE_SATURATION := {
    1: {"base": 0.0, "spirit": 1.0},
    2: {"base": 0.0, "spirit": 1.0, "lamp": 0.65, "plant": 0.45},
    3: {"base": 0.12, "spirit": 1.0, "lamp": 0.8, "plant": 0.7, "tree": 0.6, "flower": 0.8, "water": 0.5, "window": 0.3},
    4: {"base": 0.3, "spirit": 1.0, "lamp": 0.9, "plant": 0.8, "tree": 0.75, "flower": 0.9, "water": 0.7, "window": 0.5, "cat": 1.0, "luna": 0.3, "bird": 0.6},
    5: {"base": 0.55, "spirit": 1.0, "lamp": 1.0, "plant": 0.95, "tree": 0.9, "flower": 1.0, "water": 0.9, "window": 0.8, "cat": 1.0, "luna": 0.6, "bird": 0.9},
    6: {"base": 0.88, "spirit": 1.0, "cat": 1.0, "luna": 0.95, "bird": 1.0},
}

var _materials: Dictionary = {}
var _tweens: Dictionary = {}


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    for g in GROUPS:
        _materials[g] = load(MATERIAL_DIR + "mat_%s.tres" % g)
    refresh_instant()


func material_for(group: String) -> ShaderMaterial:
    if _materials.has(group):
        return _materials[group]
    var m := ShaderMaterial.new()
    m.shader = SHADER
    m.set_shader_parameter("saturation", _target_for(group))
    _materials[group] = m
    return m


func _target_for(group: String) -> float:
    var table: Dictionary = STAGE_SATURATION[clampi(GameState.color_stage, 1, 6)]
    return float(table.get(group, table["base"]))


## Smoothly moves to `stage` (only ever forwards unless force is true).
func set_stage(stage: int, duration: float = 2.5, force: bool = false) -> void:
    stage = clampi(stage, 1, 6)
    if stage <= GameState.color_stage and not force:
        return
    GameState.color_stage = stage
    for group in _materials.keys():
        var mat: ShaderMaterial = _materials[group]
        if _tweens.has(group) and _tweens[group] is Tween:
            (_tweens[group] as Tween).kill()
        var from_v: float = mat.get_shader_parameter("saturation")
        var tw := create_tween()
        tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("saturation", v), from_v, _target_for(group), duration)
        _tweens[group] = tw
    stage_changed.emit(stage)


## Snap every group to the current stage (call when a level loads or after New Game).
func refresh_instant() -> void:
    for group in _materials.keys():
        if _tweens.has(group) and _tweens[group] is Tween:
            (_tweens[group] as Tween).kill()
        (_materials[group] as ShaderMaterial).set_shader_parameter("saturation", _target_for(group))
