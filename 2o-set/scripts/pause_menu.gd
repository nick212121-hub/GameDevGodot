extends CanvasLayer

@onready var main_menu: Control = $MainMenu
@onready var help_menu: Control = $HelpMenu

@onready var music_slider: HSlider = $MainMenu/Panel/VBoxContainer/Music/HSlider
@onready var sfx_slider: HSlider = $MainMenu/Panel/VBoxContainer/SFX/HSlider

@onready var animation_player: AnimationPlayer = $MainMenu/Panel/AnimationPlayer
@onready var animation_player_help: AnimationPlayer = $HelpMenu/AnimationPlayer

@onready var kills_label: Label = $MainMenu/Panel/VBoxContainer/MarginContainer2/KillContainer/Kills
@onready var deaths_label: Label = $MainMenu/Panel/VBoxContainer/MarginContainer2/DeathContainer/Deaths

@onready var click_sound: AudioStreamPlayer = $ClickSound

@export var level_2: PackedScene


var main_menu_open := false
var help_menu_open := false
var anim_lock := false


func _ready() -> void:
	help_menu.visible = false
	main_menu.visible = true

	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)


func _process(_delta: float) -> void:
	kills_label.text = str(Autoload.kills)
	deaths_label.text = str(Autoload.deaths)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if anim_lock:
			return

		if help_menu_open:
			close_help_menu()
		else:
			toggle_main_menu()



# MAIN MENU
func toggle_main_menu() -> void:
	if main_menu_open:
		close_main_menu()
	else:
		open_main_menu()


func open_main_menu() -> void:
	anim_lock = true
	main_menu_open = true
	get_tree().paused = true
	click_sound.play()
	animation_player.play("open")
	await animation_player.animation_finished

	anim_lock = false


func close_main_menu() -> void:
	anim_lock = true
	main_menu_open = false
	click_sound.play()
	animation_player.play("close")
	await animation_player.animation_finished

	get_tree().paused = false
	anim_lock = false



# HELP MENU
func open_help_menu() -> void:
	if anim_lock:
		return

	anim_lock = true
	help_menu_open = true
	click_sound.play()
	animation_player.play("close")
	await animation_player.animation_finished

	help_menu.visible = true
	animation_player_help.play("open_help")
	await animation_player_help.animation_finished

	anim_lock = false


func close_help_menu() -> void:
	if anim_lock:
		return

	anim_lock = true
	help_menu_open = false
	click_sound.play()
	animation_player_help.play("close_help")
	await animation_player_help.animation_finished

	help_menu.visible = false
	animation_player.play("open")
	await animation_player.animation_finished

	anim_lock = false



# BUTTONS
func _on_help_menu_button_pressed() -> void:
	open_help_menu()


func _on_exit_help_menu_button_pressed() -> void:
	close_help_menu()


func _on_button_pressed() -> void:
	click_sound.play()
	get_tree().paused = false
	main_menu_open = false

	if level_2:
		get_tree().change_scene_to_packed(level_2)

	close_main_menu()



# AUDIO
func _on_music_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))


func _on_sfx_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
