class_name StateMachine extends Node

@export var CURRENT_STATE : State
var states : Dictionary = {}



func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name] = child 
			print(child.name)
			child.transition.connect(on_child_trasition)
		else:
			push_warning("State incompatible")
	await  owner.ready

func  _process(delta: float) -> void:
	CURRENT_STATE.update(delta)
	CURRENT_STATE.physics_update(delta)
	


func on_child_trasition(new_state_name : StringName) -> void:
	var new_state : State = states.get(new_state_name)
	if new_state_name != null:
		if new_state != CURRENT_STATE:
			CURRENT_STATE.exit()
			new_state.enter(CURRENT_STATE)
			CURRENT_STATE = new_state
			print(CURRENT_STATE.name)
