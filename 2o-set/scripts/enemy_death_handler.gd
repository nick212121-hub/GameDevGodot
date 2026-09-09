extends Node

@onready var enemy_death: AudioStreamPlayer = $enemy_death


func _ready():
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.died.connect(_on_enemy_died)

func _on_enemy_died(enemy: Node2D) -> void:
	# 1. Απενεργοποίηση gameplay
	enemy.set_process(false)
	enemy.set_physics_process(false)

	# 2. Απενεργοποίηση collisions
	for child in enemy.get_children():
		if child is CollisionObject2D:
			child.set_deferred("disabled", true)

	# 3. Κρύψε τον enemy
	if enemy.has_node("AnimatedSprite2D"):
		enemy.get_node("AnimatedSprite2D").visible = false

	# 4. Παίξε ήχο (GLOBAL, όχι από enemy)
	enemy_death.play()

	# 5. Καθάρισε ΑΣΥΓΧΡΟΝΑ (χωρίς await)
	get_tree().create_timer(0.25).timeout.connect(
		func(): enemy.queue_free()
	)
