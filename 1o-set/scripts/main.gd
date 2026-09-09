extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Autoload.score= 0
	
	
 
func _process(delta: float) -> void:
	$CanvasLayer4/Panel/HBoxContainer/Label.text =str(Autoload.score)
