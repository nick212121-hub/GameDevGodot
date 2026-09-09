extends PathFollow2D

var direction := 1
var speed := 0.2 

func _ready() -> void:
	loop=false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	progress_ratio += delta * speed * direction
	
	if progress_ratio >= 1:
		direction = -1
	elif progress_ratio <= 0 :
		direction= 1
