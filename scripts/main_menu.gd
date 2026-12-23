extends Node2D

@export var focus_button: Button
@export var scroll_screen_effect: ScreenScrollEffect

func _ready() -> void:
	scroll_screen_effect.scroll_continuous(Vector2(1.0, 1.0), 0.1)
	focus_button.grab_focus()

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/multiplayer_arena_640.tscn"
	)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
