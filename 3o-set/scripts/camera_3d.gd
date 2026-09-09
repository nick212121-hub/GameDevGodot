extends Camera3D

var shake_stregth := 0.0
var shake_fade := 0.0
var base_transform : Transform3D

func _ready() -> void:
	base_transform = transform
	
	

func trigger_shake(max_shake : float , fade : float) -> void:
	shake_stregth = max_shake
	shake_fade = fade
	
	

func _process(delta: float) -> void:
	if shake_stregth > 0 :
		shake_stregth = lerp(shake_stregth,0.0,shake_fade * delta)
		var offset = Vector3(
		randf_range(-shake_stregth,shake_stregth),
		randf_range(-shake_stregth,shake_stregth),
		0)
		
		transform.origin = base_transform.origin + offset 
