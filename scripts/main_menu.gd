extends Node2D

@export var focus_button: Button

func _ready() -> void:
	focus_button.grab_focus()

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/multiplayer_arena_640.tscn"
	)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
