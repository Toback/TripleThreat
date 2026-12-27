extends Control

@export var game_end_sound: AudioStream

func _ready() -> void:
	$CenterContainer/VBoxContainer/Label.text = "%s Team Won!" % Global.winning_team
	$CenterContainer/VBoxContainer/MainMenuButton.grab_focus()
	AudioManager.play_sound(game_end_sound, -7.0)

func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/main_menu.tscn"
	)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
