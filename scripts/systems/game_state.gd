extends Node
## Autoload: global story state, save/load, settings, input registration, input locks.

signal flag_changed(flag: String)

const SAVE_PATH := "user://little_sparks_save.json"
const SETTINGS_PATH := "user://settings.cfg"
const SAVE_VERSION := 1

var chapter: String = "prologue"
var checkpoint: String = "bedroom_start"
var flags: Dictionary = {}
var color_stage: int = 1
var puzzles_done: Array = []
var in_game: bool = false
var card: Dictionary = {"title": "", "text": ""}

var music_volume: float = 0.7
var sfx_volume: float = 0.8
var fullscreen: bool = false

var _locks: int = 0


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _register_inputs()
    load_settings()


# ---------- input ----------
func _register_inputs() -> void:
    _add_action(&"move_left", [KEY_A, KEY_LEFT])
    _add_action(&"move_right", [KEY_D, KEY_RIGHT])
    _add_action(&"move_up", [KEY_W, KEY_UP])
    _add_action(&"move_down", [KEY_S, KEY_DOWN])
    _add_action(&"interact", [KEY_E])
    _add_action(&"advance", [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER])
    _add_action(&"pause", [KEY_ESCAPE])
    _add_action(&"reset_puzzle", [KEY_R])
    _add_action(&"hint", [KEY_H])


func _add_action(action: StringName, keys: Array) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    for k in keys:
        var ev := InputEventKey.new()
        ev.physical_keycode = k
        InputMap.action_add_event(action, ev)


func lock_input() -> void:
    _locks += 1

func unlock_input() -> void:
    _locks = maxi(0, _locks - 1)

func reset_locks() -> void:
    _locks = 0

func is_locked() -> bool:
    return _locks > 0


# ---------- story flags ----------
func set_flag(flag: String, value: bool = true) -> void:
    flags[flag] = value
    flag_changed.emit(flag)

func has_flag(flag: String) -> bool:
    return bool(flags.get(flag, false))


# ---------- save / load ----------
func new_game() -> void:
    chapter = "prologue"
    checkpoint = "bedroom_start"
    flags = {}
    color_stage = 1
    puzzles_done = []

func has_save() -> bool:
    return FileAccess.file_exists(SAVE_PATH)

func save_game() -> void:
    var data := {
        "version": SAVE_VERSION,
        "chapter": chapter,
        "checkpoint": checkpoint,
        "flags": flags,
        "color_stage": color_stage,
        "puzzles_done": puzzles_done,
    }
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f == null:
        push_warning("Could not write save file.")
        return
    f.store_string(JSON.stringify(data, "  "))

## Returns false (and leaves state untouched) if the save is missing or corrupted.
func load_game() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        return false
    var data = JSON.parse_string(f.get_as_text())
    if typeof(data) != TYPE_DICTIONARY:
        push_warning("Save file corrupted; ignoring.")
        return false
    chapter = str(data.get("chapter", "prologue"))
    checkpoint = str(data.get("checkpoint", "bedroom_start"))
    var fl = data.get("flags", {})
    flags = fl if typeof(fl) == TYPE_DICTIONARY else {}
    color_stage = clampi(int(data.get("color_stage", 1)), 1, 6)
    var pd = data.get("puzzles_done", [])
    puzzles_done = pd if typeof(pd) == TYPE_ARRAY else []
    return true


# ---------- settings ----------
func load_settings() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SETTINGS_PATH) == OK:
        music_volume = clampf(float(cfg.get_value("audio", "music", 0.7)), 0.0, 1.0)
        sfx_volume = clampf(float(cfg.get_value("audio", "sfx", 0.8)), 0.0, 1.0)
        fullscreen = bool(cfg.get_value("video", "fullscreen", false))
    apply_fullscreen()

func save_settings() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("audio", "music", music_volume)
    cfg.set_value("audio", "sfx", sfx_volume)
    cfg.set_value("video", "fullscreen", fullscreen)
    cfg.save(SETTINGS_PATH)

func apply_fullscreen() -> void:
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
