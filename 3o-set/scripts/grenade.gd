extends RigidBody3D
const EXPLOSION = preload("uid://b13mei4exq026")

var damage = 25
@onready var blast_radius: Area3D = $Area3D
@onready var grenade: RigidBody3D = $"."
@onready var grenade_sound: AudioStreamPlayer3D = $GrenadeSound
@onready var fuse_sound: AudioStreamPlayer3D = $FuseSound

func _ready() -> void:
		fuse_sound.play()  


func _on_fuse_timer_timeout() -> void:
	var bodies =  blast_radius.get_overlapping_bodies()
	var explosion := EXPLOSION.instantiate() 
	get_tree().current_scene.add_child(explosion)
	explosion.global_transform = global_transform  
	explosion.explode()
	fuse_sound.stop()
	grenade_sound.play()
	Global.player.camera.trigger_shake(10,10)
	grenade.visible = false
	for obj in bodies:
		var query = PhysicsRayQueryParameters3D.create(global_transform.origin, obj.global_transform.origin)
		var result = get_world_3d().direct_space_state.intersect_ray(query)
		if result:
			if result.collider.is_in_group("enemy"):
				obj.enemy_hit(damage)
	await get_tree().create_timer(2).timeout
	queue_free()
