extends CPUParticles2D
## One-shot particle burst (spark_burst.tscn / leaf_burst.tscn). Frees itself when finished.


func _ready() -> void:
	emitting = true
	get_tree().create_timer(2.5).timeout.connect(queue_free)
