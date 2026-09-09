class_name WalkingPlayerState extends State

var SPEED = 6.0

func update(delta) -> void:
	
	Global.player.update_gravity(delta)
	Global.player.update_input(SPEED,delta)
	Global.player.update_velocity()
	
	if is_zero_approx(Global.player.velocity.length()) :
		transition.emit("IdlePlayerState")
	
	if Input.is_action_pressed("sprint") and Global.player.is_on_floor():
		transition.emit("SprintPlayerState")

	if Input.is_action_just_pressed("crouch") and Global.player.velocity.length()>0:
		Global.player.toggle_crouch()
		transition.emit("CrouchPlayerState")
	
	if not Global.player.is_on_floor():
		transition.emit("AirPlayerState")
