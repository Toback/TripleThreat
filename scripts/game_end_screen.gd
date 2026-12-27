extends Control

var focus_button: Button
@export var winning_team_label: Label
@export var main_menu_button: Button
@export var quit_button: Button
@export var scroll_screen_effect: ScreenScrollEffect
@export var focus_color: Color
@export var unfocus_color: Color
@export var game_end_sound: AudioStream
@export var winning_team_color_blue: Color
@export var winning_team_color_gold: Color

func _ready() -> void:
	if Global.winning_team == "Blue":
		winning_team_label.add_theme_color_override("font_color", winning_team_color_blue)
	else:
		winning_team_label.add_theme_color_override("font_color", winning_team_color_gold)
	winning_team_label.text = "%s Team Won!" % Global.winning_team
	scroll_screen_effect.scroll_continuous(Vector2(0.5, -1.0), 0.1)
	
	main_menu_button.mouse_entered.connect(_on_button_mouse_entered.bind(main_menu_button))
	main_menu_button.focus_entered.connect(_on_button_focus_entered.bind(main_menu_button))
	main_menu_button.focus_exited.connect(_on_button_focus_exited.bind(main_menu_button))

	quit_button.mouse_entered.connect(_on_button_mouse_entered.bind(quit_button))	
	quit_button.focus_entered.connect(_on_button_focus_entered.bind(quit_button))
	quit_button.focus_exited.connect(_on_button_focus_exited.bind(quit_button))
	
	focus_button = main_menu_button 
	focus_button.grab_focus.call_deferred()
	
	focus_button.grab_focus()
	AudioManager.play_sound(game_end_sound, -7.0)

func _on_main_menu_button_pressed() -> void:
	get_viewport().gui_release_focus()
	get_tree().change_scene_to_file(
        "res://scenes/main_menu.tscn"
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
