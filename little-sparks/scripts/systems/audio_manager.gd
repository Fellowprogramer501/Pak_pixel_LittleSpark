extends Node
## Autoload (scenes/ui/audio_manager.tscn, which holds the Music player): buses (Music/SFX), one-shot SFX, named loops, music. Missing files are skipped silently.

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"

@onready var _music: AudioStreamPlayer = $Music
var _music_name: String = ""
var _loops: Dictionary = {}
var _cache: Dictionary = {}


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _ensure_bus("Music")
    _ensure_bus("SFX")
    _music.bus = "Music"
    apply_volumes()


func _ensure_bus(bus_name: String) -> void:
    if AudioServer.get_bus_index(bus_name) != -1:
        return
    AudioServer.add_bus()
    var i := AudioServer.bus_count - 1
    AudioServer.set_bus_name(i, bus_name)
    AudioServer.set_bus_send(i, "Master")


func apply_volumes() -> void:
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(GameState.music_volume, 0.0001)))
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(maxf(GameState.sfx_volume, 0.0001)))


func _load(path: String, loop: bool = false) -> AudioStream:
    if not _cache.has(path):
        if not ResourceLoader.exists(path):
            return null
        _cache[path] = load(path)
    var s: AudioStream = _cache[path]
    if loop and s is AudioStreamWAV:
        var w := s as AudioStreamWAV
        w.loop_mode = AudioStreamWAV.LOOP_FORWARD
        w.loop_begin = 0
        w.loop_end = w.data.size() / 2   # 16-bit mono
    return s


func play_sfx(sfx_name: String, volume_db: float = 0.0) -> void:
    var s := _load(SFX_DIR + sfx_name + ".wav")
    if s == null:
        return
    var p := AudioStreamPlayer.new()
    p.stream = s
    p.bus = "SFX"
    p.volume_db = volume_db
    add_child(p)
    p.finished.connect(p.queue_free)
    p.play()


func play_loop(sfx_name: String, volume_db: float = 0.0) -> void:
    if _loops.has(sfx_name):
        return
    var s := _load(SFX_DIR + sfx_name + ".wav", true)
    if s == null:
        return
    var p := AudioStreamPlayer.new()
    p.stream = s
    p.bus = "SFX"
    p.volume_db = volume_db
    add_child(p)
    p.play()
    _loops[sfx_name] = p


func stop_loop(sfx_name: String) -> void:
    if _loops.has(sfx_name):
        (_loops[sfx_name] as AudioStreamPlayer).queue_free()
        _loops.erase(sfx_name)


func stop_all_loops() -> void:
    for k in _loops.keys():
        stop_loop(k)


func play_music(music_name: String, volume_db: float = -4.0) -> void:
    if _music_name == music_name and _music.playing:
        return
    var s := _load(MUSIC_DIR + music_name + ".wav", true)
    if s == null:
        return
    _music_name = music_name
    _music.stream = s
    _music.volume_db = volume_db
    _music.play()


func stop_music() -> void:
    _music.stop()
    _music_name = ""
