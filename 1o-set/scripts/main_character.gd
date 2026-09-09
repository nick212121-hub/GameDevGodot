extends CharacterBody2D 

var jump_count = 0
var SPEED = 400.0
const JUMP_VELOCITY = -800.0
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func slow_down():
	SPEED = 100

func speed_up():
	SPEED = 700

func slip():
	if is_on_floor():
		speed_up()

func normal_speed():
	SPEED = 400

func bounce():
	velocity.y = -300  

func bounce2():
	velocity.y = -1000  

func _physics_process(delta: float) -> void:
	if is_on_floor():
		jump_count = 0  
	# Add the gravity.
	if not is_on_floor() and velocity.y<=0 :
		velocity += get_gravity() * delta
		animated_sprite_2d.play("jump")
	elif not is_on_floor() and velocity.y>0 and jump_count==2:
		velocity += get_gravity() * delta
		animated_sprite_2d.play("double_jump")
	elif not is_on_floor() and velocity.y>0 :
		velocity += get_gravity() * delta
		animated_sprite_2d.play("fall")
	elif velocity.x>1 or velocity.x<-1:
		animated_sprite_2d.play("run")
	else:
		animated_sprite_2d.play("idle")

	if Input.is_action_just_pressed("jump") and jump_count<2:
		velocity.y = JUMP_VELOCITY
		jump_count += 1
		
		
		
	var direction := Input.get_axis("left", "right")

	

	if direction == -1 :
		animated_sprite_2d.flip_h = true
	elif direction == 1 :
		animated_sprite_2d.flip_h = false
	
	
	
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED/40)
	
	
	
	move_and_slide()
