extends Node2D

var focus_button: Button
@export var play_button: Button
@export var quit_button: Button
@export var scroll_screen_effect: ScreenScrollEffect
@export var focus_color: Color
@export var unfocus_color: Color


func _ready() -> void:
	scroll_screen_effect.scroll_continuous(Vector2(1.0, 1.0), 0.1)
	
	play_button.mouse_entered.connect(_on_button_mouse_entered.bind(play_button))
	play_button.focus_entered.connect(_on_button_focus_entered.bind(play_button))
	play_button.focus_exited.connect(_on_button_focus_exited.bind(play_button))

	quit_button.mouse_entered.connect(_on_button_mouse_entered.bind(quit_button))	
	quit_button.focus_entered.connect(_on_button_focus_entered.bind(quit_button))
	quit_button.focus_exited.connect(_on_button_focus_exited.bind(quit_button))
	
	focus_button = play_button 
	focus_button.grab_focus.call_deferred()

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/multiplayer_arena_640.tscn"
	)
	
func _on_tutorial_button_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/arena_tutorial.tscn"
	)
	
func _on_button_focus_entered(button: Button) -> void:
	button.add_theme_color_override("font_color", focus_color)
	button.add_theme_color_override("font_hover_color", focus_color)

func _on_button_focus_exited(button: Button) -> void:
	button.add_theme_color_override("font_color", unfocus_color)
	button.add_theme_color_override("font_hover_color", unfocus_color)

func _on_button_mouse_entered(button: Button) -> void:
	button.grab_focus()

func _on_quit_button_pressed() -> void:
	get_tree().quit()
