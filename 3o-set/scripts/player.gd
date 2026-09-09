extends CharacterBody3D

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var animator: AnimationPlayer = $AnimationPlayer
@onready var shape_cast: ShapeCast3D = $ShapeCast3D
@onready var grenade_throw: Marker3D = $Head/GrenadeThrow
@onready var can_throw_timer: Timer = $CanThrowTimer
@onready var gun_anim: AnimationPlayer = $Head/Camera3D/Weapon/Sketchfab_Scene/AnimationPlayer
@onready var c_4_sound: AudioStreamPlayer3D = $c4_sound
@onready var jump_crouch: AudioStreamPlayer3D = $"jump&crouch"



@export var c4_radius := 10.0
@export var c4_damage := 40
var c4_placed := false
var c4_instance: Node3D = null

@export var c4_scene: PackedScene = preload("res://scenes/c4.tscn")
@export var explosion_scene: PackedScene = preload("res://scenes/explosion.tscn")


@export var ammo_label_path: NodePath
@onready var ammo_label: Label = get_node(ammo_label_path) as Label

const ENEMY = preload("uid://qks0lcmq5gny")
var bullet_hole = preload("res://scenes/bullet_hole.tscn")
var grenade = preload("res://scenes/grenade.tscn")

@export var mag_size := 12
var ammo_in_mag := 12
var is_reloading = false

var can_shoot = true
var can_throw = true
const JUMP_VELOCITY = 5
const SENSITIVITY: = 0.005
const CROUCH_ANIM_SPEED = 7
const BOB_AMPL = 0.1
const BOB_FREQ = 2
const BASE_FOV = 75
const FOV_CHANGE = 2
const GROUND_ACCEL = 18.0      # πόσο γρήγορα πιάνει ταχύτητα στο έδαφος
const AIR_ACCEL = 6.0          # πόσο έλεγχο έχει στον αέρα
const GROUND_FRICTION = 10.0   # πόσο γρήγορα σταματάει στο έδαφος (μικρότερο = περισσότερο slide)
const AIR_FRICTION = 1.5       # πόσο “κρατάει” στον αέρα (μικρότερο = κρατάει momentum)


var t_bob = 0
var is_crouching: bool = false


func _ready() -> void:
	Global.player = self
	shape_cast.add_exception($".")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)



func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-40), deg_to_rad(60))
	

func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("c4"):
		handle_c4()
	
	if Input.is_action_just_pressed("fire") and can_shoot :
		attack()
		
	if Input.is_action_pressed("reload"):
		reload()
		
	if Input.is_action_just_pressed("throw") && can_throw == true : 
		grenadethrow() 

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		jump_crouch.play()
		velocity.y = JUMP_VELOCITY
	t_bob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(t_bob)


func toggle_crouch():
	if not is_crouching :
		is_crouching = not is_crouching
		animator.play("crouch",-1,CROUCH_ANIM_SPEED)
	elif is_crouching and not shape_cast.is_colliding():
		is_crouching = not is_crouching
		animator.play("crouch",-1,-CROUCH_ANIM_SPEED,true)
	
func _headbob(t_bob : float) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(t_bob * BOB_FREQ ) * BOB_AMPL
	pos.x = cos(t_bob * BOB_FREQ/2 ) * BOB_AMPL
	return pos


func update_gravity(delta : float) -> void : 
	if not is_on_floor():
		velocity += get_gravity() * delta


func update_input(speed : float, delta : float) -> void :
	var input_dir := Input.get_vector("move_left", "move_right", "move up", "move_down")
	var wish_dir := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var target_vel: Vector3 = wish_dir * speed
	var horiz := Vector3(velocity.x, 0, velocity.z)

	if is_on_floor():
		if wish_dir != Vector3.ZERO:
			horiz = horiz.move_toward(target_vel, GROUND_ACCEL * delta * speed)
		else:
			horiz = horiz.move_toward(Vector3.ZERO, GROUND_FRICTION * delta * speed)
	else:
		if wish_dir != Vector3.ZERO:
			horiz = horiz.move_toward(target_vel, AIR_ACCEL * delta * speed)
		else:
			horiz = horiz.move_toward(Vector3.ZERO, AIR_FRICTION * delta * speed)
	
	velocity.x = horiz.x
	velocity.z = horiz.z

func update_velocity() -> void :
	move_and_slide()
	

@export var damage := 10

func attack() -> void:
	if not can_shoot or is_reloading:
		return
	gun_anim.play("recoil")
	if ammo_in_mag <= 0:
		reload()
		return
	ammo_in_mag -= 1
	update_ammo_ui()
	can_shoot = false
	var space_state := camera.get_world_3d().direct_space_state
	var screen_center := get_viewport().get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(screen_center)
	var end := origin + camera.project_ray_normal(screen_center) * 1000.0

	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_bodies = true
	query.exclude = [self]

	var result := space_state.intersect_ray(query)
	if not result:
		return

	var hit_pos: Vector3 = result["position"]
	var hit_normal: Vector3 = result["normal"]
	var hit_node: Node = result["collider"]

	if hit_node.is_in_group("enemy"):
		if hit_node.has_method("take_damage"):
			hit_node.take_damage(damage)
		elif hit_node.has_method("enemy_hit"):
			hit_node.enemy_hit(damage)
			spawn_bullet_hole_on_enemy(hit_node, hit_pos, hit_normal)
		return
	spawn_bullet_hole(hit_pos, hit_normal)
	

func spawn_bullet_hole_on_enemy(enemy: Node, pos: Vector3, normal: Vector3) -> void:
	var bullet_hole_ins := bullet_hole.instantiate() as Node3D
	var anchor := enemy.get_node_or_null("BulletHoles")
	if anchor == null:
		anchor = enemy
	anchor.add_child(bullet_hole_ins)
	bullet_hole_ins.global_position = pos
	bullet_hole_ins.look_at(pos + normal, Vector3.UP)

func test_raycast(position : Vector3) -> void:
	gun_anim.play("recoil")
	var bullet_hole_ins = bullet_hole.instantiate()
	get_tree().root.add_child(bullet_hole_ins)
	bullet_hole_ins.global_position = position 
	await get_tree().create_timer(3).timeout
	bullet_hole_ins.queue_free()

func spawn_bullet_hole(pos: Vector3, normal: Vector3) -> void:
	var bullet_hole_ins := bullet_hole.instantiate() as Node3D
	get_tree().current_scene.add_child(bullet_hole_ins)
	bullet_hole_ins.global_position = pos
	bullet_hole_ins.look_at(pos + normal, Vector3.UP)
	await get_tree().create_timer(3).timeout
	bullet_hole_ins.queue_free()


func grenadethrow() -> void :
	var grenade_ins = grenade.instantiate()
	get_tree().root.add_child(grenade_ins)
	grenade_ins.position = grenade_throw.global_position
	
	var force = -10
	var upDirection = 3.5
	var PlayerRotation = camera.global_transform.basis.z.normalized()
	grenade_ins.apply_central_impulse(PlayerRotation * force + Vector3(0,upDirection,0))
	can_throw = false
	can_throw_timer.start()

func reload() -> void:
	if is_reloading:
		return
	if ammo_in_mag == mag_size:
		return  
	if not can_shoot:
		return

	is_reloading = true
	can_shoot = false
	gun_anim.play("reload")
	update_ammo_ui()


func update_ammo_ui() -> void:
	if ammo_label == null:
		return
	ammo_label.text = "%d / %d" % [ammo_in_mag, mag_size]



func _on_can_throw_timer_timeout() -> void:
	can_throw = true

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "recoil":
		if not is_reloading:
			can_shoot = true
	elif anim_name == "reload":
		ammo_in_mag = mag_size
		is_reloading = false
		can_shoot = true
		update_ammo_ui() 
		
func handle_c4() -> void:
	if not c4_placed:
		place_c4()
	else:
		detonate_c4()
		
func place_c4() -> void:
	var space := camera.get_world_3d().direct_space_state
	var center := get_viewport().get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(center)
	var end := origin + camera.project_ray_normal(center) * 6.0

	var q := PhysicsRayQueryParameters3D.create(origin, end)
	q.collide_with_bodies = true
	q.exclude = [self]
	var hit := space.intersect_ray(q)
	if not hit:
		return 

	var c4 := c4_scene.instantiate() as Node3D
	get_tree().current_scene.add_child(c4)

	c4.global_position = hit["position"]
	var normal: Vector3 = hit["normal"]
	c4.look_at(c4.global_position + normal, Vector3.UP)
	c4_instance = c4
	c4_placed = true

func detonate_c4() -> void:
	if c4_instance == null:
		c4_placed = false
		return

	var pos := c4_instance.global_position
	var explosion := explosion_scene.instantiate() as Node3D
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = pos
	if explosion.has_method("explode"):
		explosion.explode()
		c_4_sound.play()
	c4_instance.queue_free()
	c4_instance = null
	c4_placed = false
