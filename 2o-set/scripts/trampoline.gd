extends Node2D
@onready var main_character: CharacterBody2D = $"../MainCharacter"
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var boing: AudioStreamPlayer = $AudioStreamPlayer

func _process(delta: float) -> void:
	pass

func _on_area_2d_body_entered(body: Node2D) -> void:
	main_character.bounce2()  
	boing.play()
	animated_sprite_2d.play("default")
	await get_tree().create_timer(0.5).timeout
	animated_sprite_2d.stop()
