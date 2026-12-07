class_name LevelBase
extends Node2D
## Shared helpers for the story levels. Every level is a real scene (scenes/levels/*.tscn) holding its tiles,
## props, collision, interactables and characters as nodes; the level scripts only run the story.
##
## Level scenes are expected to contain:
##   HUD            (scenes/ui/hud.tscn)          - objective text
##   FadeBlack      (scenes/ui/screen_fade.tscn)  - fade to black
##   LevelTitle     (scenes/ui/level_title.tscn)  - optional chapter title
##   any number of Interactable nodes (each has an `id`; _on_interact(id) is called when used)

const ENV := "res://assets/environments/"
const CHAR := "res://assets/characters/"
const SPARK_BURST: PackedScene = preload("res://scenes/fx/spark_burst.tscn")
const LEAF_BURST: PackedScene = preload("res://scenes/fx/leaf_burst.tscn")

var _items: Dictionary = {}


## Call first thing in a level's _ready(): resets global state and hooks up every Interactable in the scene.
func _begin_level() -> void:
	GameState.in_game = true
	ColorManager.refresh_instant()
	GameState.reset_locks()
	get_tree().paused = false
	for node in get_tree().get_nodes_in_group("interactables"):
		var it := node as Interactable
		if it == null or not is_ancestor_of(it):
			continue
		it.interacted.connect(_on_interact.bind(it.id))
		_items[it.id] = it


func _set_item(id: String, on: bool) -> void:
	var it: Interactable = _items[id]
	it.enabled = on
	if not on:
		it.set_focus(false)


func _on_interact(_id: String) -> void:
	pass


func set_objective(text: String) -> void:
	$HUD.set_text(text)


## One-shot spark (or falling leaves) burst at a position.
func _burst(pos: Vector2, leaves: bool = false) -> void:
	var p: CPUParticles2D = (LEAF_BURST if leaves else SPARK_BURST).instantiate()
	p.position = pos
	add_child(p)


func _show_title(text: String) -> void:
	$LevelTitle.show_title(text)


## Fades the screen to black and leaves the cover in place. Await it.
func _fade_black(duration: float = 1.2) -> void:
	await $FadeBlack.fade_to(1.0, duration)
