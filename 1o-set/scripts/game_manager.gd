extends Node
@onready var main_character: CharacterBody2D = $"../MainCharacter"
@export var hearts:Array[Node]
@export var target_level: PackedScene

func update_hearts():
	for idx in len(hearts):
		if idx< Autoload.lives :
			hearts[idx].show()
		else:
			hearts[idx].hide()
			

func _ready() -> void:
	update_hearts()

func decrease_lives():
	Autoload.lives-=1 
	print(Autoload.lives)
	update_hearts()
	
	if Autoload.lives==0:
		Autoload.lives=3
		Engine.time_scale=0.15
		await get_tree().create_timer(0.2).timeout
		Engine.time_scale=1
		get_tree().reload_current_scene()
	else:
		Engine.time_scale=0.4
		await get_tree().create_timer(0.2).timeout
		Engine.time_scale=1
		get_tree().reload_current_scene()
