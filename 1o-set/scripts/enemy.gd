extends Node2D

@onready var game_manager: Node = %GameManager
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var vision_ray_cast: RayCast2D = $VisionRayCast
@onready var main_character: CharacterBody2D = $"../MainCharacter"

var SPEED:= 80.0
var direction:= 1

func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	animated_sprite_2d.play("run")
	if ray_cast_2d.is_colliding():
		direction *= -1
		animated_sprite_2d.flip_h = not animated_sprite_2d.flip_h
		ray_cast_2d.scale.x *= -1
		vision_ray_cast.scale.x *= -1
	position.x += direction * delta * SPEED
	
	if vision_ray_cast.is_colliding():
		SPEED = 120
	else:
		SPEED =  40
		


func _on_area_2d_body_entered(body: Node2D) -> void:
	game_manager.decrease_lives()


func _on_head_2_body_entered(body: Node2D) -> void:
	main_character.bounce()  
	queue_free()
