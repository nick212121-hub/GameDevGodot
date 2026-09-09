extends Node
@export var hearts:Array[Node]
@onready var audio1: AudioStreamPlayer = $"1st_2nd_death"
@onready var audio2: AudioStreamPlayer = $final_death





func update_hearts():
	for idx in len(hearts):
		if idx< Autoload.lives :
			hearts[idx].show()
		else:
			hearts[idx].hide()
			

func _process(delta: float) -> void:
		$CanvasLayer4/Panel/HBoxContainer/Label.text =str(Autoload.score)

func _ready() -> void:
	update_hearts()

func decrease_lives():
	Autoload.lives -= 1 
	Autoload.deaths += 1
	if Autoload.lives >= 1 :
		audio1.play()
	elif Autoload.lives == 0 :
		audio2.play()
	update_hearts()
	
	if Autoload.lives==0:
		init_vars()
		Engine.time_scale=0.15
		await get_tree().create_timer(0.3).timeout
		Engine.time_scale=1
		get_tree().reload_current_scene()
		update_hearts()
	else:
		Engine.time_scale=0.3
		await get_tree().create_timer(0.3).timeout
		Engine.time_scale=1
		get_tree().reload_current_scene()
		

func init_vars():
	Autoload.lives = 3
	Autoload.kills = 0
	Autoload.score = 0
	
