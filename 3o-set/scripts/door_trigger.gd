extends Node3D
@onready var trigger2: Area3D = $Door_body/Trigger2
@onready var trigger: Area3D = $Door_body/Trigger
@onready var anim: AnimationPlayer = $Door_body/AnimationPlayer

func _ready() -> void:
	pass

func _on_trigger_2_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		anim.play("open")


func _on_trigger_2_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		anim.play("close")


func _on_trigger_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		anim.play("open")


func _on_trigger_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		anim.play("close")
