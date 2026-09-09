class_name AirPlayerState extends State

const SPEED := 6.0

func update(delta: float) -> void:
	Global.player.update_gravity(delta)
	Global.player.update_input(SPEED, delta)
	Global.player.update_velocity()

	if Global.player.is_on_floor():
		if Input.is_action_pressed("crouch"):
			transition.emit("CrouchPlayerState")
		elif Input.is_action_pressed("sprint"):
			transition.emit("SprintPlayerState")
		else:
			transition.emit("WalkingPlayerState")
