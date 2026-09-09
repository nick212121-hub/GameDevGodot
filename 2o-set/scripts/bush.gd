extends Node2D
@onready var main_character: CharacterBody2D = $"../MainCharacter"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	main_character.slow_down()


func _on_area_2d_body_exited(body: Node2D) -> void:
	await get_tree().create_timer(0.3).timeout
	main_character.normal_speed()
