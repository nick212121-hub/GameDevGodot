class_name CrouchPlayerState extends State

var SPEED = 3

func update(delta) -> void:
	
	Global.player.update_gravity(delta)
	Global.player.update_input(SPEED,delta)
	Global.player.update_velocity()
	
	if Input.is_action_just_pressed("crouch") and  not Global.player.shape_cast.is_colliding() :
		Global.player.toggle_crouch()
		transition.emit("IdlePlayerState")
