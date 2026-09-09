extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var vision_ray_cast: RayCast2D = $VisionRayCast
@onready var main_character: CharacterBody2D = $"../MainCharacter"
@onready var animation_player: AnimationPlayer = $AnimationPlayer


var SPEED:= 80.0
var direction:= 1
var head_triggered := false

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
	if head_triggered:
		return
	
	GameManager.decrease_lives()


func _on_head_2_body_entered(body: Node2D) -> void:
	if not body is CharacterBody2D:
		return
	if body.velocity.y <= 0 :
		return
	
	
	head_triggered=true
	
	main_character.bounce() 
	Autoload.kills += 1
	animation_player.play("death")
	
	get_tree().create_timer(0.2).timeout.connect(func(): head_triggered = false)
	
	
