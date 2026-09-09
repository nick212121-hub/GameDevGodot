extends CharacterBody3D
@onready var death_anim: AnimationPlayer = $AnimationPlayer

var health = 25 

func enemy_hit(damage):
	health -= damage
	if health <= 0 :
		death_anim.play("death")
		await  get_tree().create_timer(3).timeout
		queue_free()
