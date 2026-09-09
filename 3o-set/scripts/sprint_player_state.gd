class_name SprintPlayerState extends State

var SPEED = 10


func update(delta) -> void:
	
	Global.player.update_gravity(delta)
	Global.player.update_input(SPEED,delta)
	Global.player.update_velocity()
	
	if Input.is_action_just_released("sprint"):
		transition.emit("WalkingPlayerState")

	if Input.is_action_just_pressed("crouch"):
		Global.player.toggle_crouch()
		transition.emit("CrouchPlayerState")
	
	if not Global.player.is_on_floor():
		transition.emit("AirPlayerState")
