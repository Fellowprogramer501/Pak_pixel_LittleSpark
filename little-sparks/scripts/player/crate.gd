class_name Crate
extends CharacterBody2D
## A lightweight crate the cat can push (Actor calls push() when it slides into it).
## Collision shape and sprite are children in crate.tscn.


func _process(_delta: float) -> void:
	z_index = int(position.y) + 8


func push(vec: Vector2, delta: float, _pusher: Node) -> void:
	# Move the crate without permanently disabling collision between the crate and the cat.
	move_and_collide(vec * delta)
