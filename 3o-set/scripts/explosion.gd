extends Node3D
@onready var smoke: GPUParticles3D = $Smoke
@onready var fire: GPUParticles3D = $Fire
@onready var debris: GPUParticles3D = $Debris


# Called when the node enters the scene tree for the first time.
func explode():
	debris.emitting = true
	fire.emitting = true
	smoke.emitting = true
	await get_tree().create_timer(2.0).timeout
	queue_free()
	
