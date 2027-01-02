extends Node

var wins_needed: int = 3
var current_round_number: int = 1
var blue_team_score: int = 0
var blue_team_current_berries: int
var blue_berries_needed_to_win: int
var gold_team_score: int = 0
var gold_team_current_berries: int
var gold_berries_needed_to_win: int
var player_id_of_pauser: int = -1
var default_zoom: Vector2 = Vector2(5,5)
var blue_team_current_players: int = 0
var gold_team_current_players: int = 0
@export var camera : Camera2D
@export var scroll_screen_effect: ScreenScrollEffect 
@export var round_win_sound: AudioStream 
@export var round_win_increment: AudioStream
@export var round_start_sound: AudioStream
@export var current_round : Round
@export var win_sound: AudioStream 
@onready var score_label: Label = $ScoreLabel
@onready var fade_to_black = $BetweenRoundsUI/FadeToBlackColorRect
@onready var fade_to_black_pause_menu = $PauseMenu/FadeToBlackColorRect2
@onready var round_end_ui = $BetweenRoundsUI/RoundEndUI
@onready var pause_menu_ui = $PauseMenu/CenterContainer

@onready var gold_win_bar = $BetweenRoundsUI/RoundEndUI/GoldWinBar/ActualWins
@onready var gold_win_icons = gold_win_bar.get_children()

@onready var blue_win_bar = $BetweenRoundsUI/RoundEndUI/BlueWinBar/ActualWins
@onready var blue_win_icons = blue_win_bar.get_children()

@onready var round_label = $BetweenRoundsUI/RoundStartUI/RoundNumberControl/RoundLabel
@onready var round_control = $BetweenRoundsUI/RoundStartUI/RoundNumberControl
@onready var go_label = $BetweenRoundsUI/RoundStartUI/GoWordControl/GoLabel
@onready var go_control = $BetweenRoundsUI/RoundStartUI/GoWordControl
@onready var round_circle = $BetweenRoundsUI/RoundStartUI/AnimatedSprite2D2
var round_control_pos
var go_control_pos

func _ready() -> void:
	round_end_ui.visible = false
	pause_menu_ui.visible = false
	fade_to_black_pause_menu.visible = false
	round_control_pos = round_control.position
	go_control_pos = go_control.position
	Global.snail_win.connect(round_win)
	Global.berry_win.connect(round_win)
	Global.military_win.connect(round_win)
	Global.replay_finished.connect(end_round)
	Global.snail_crossed_finish.connect(handle_score_snail)
	Global.score_berry.connect(handle_score_berry)
	Global.pause_game.connect(handle_pause)
	Global.kill_player.connect(handle_kill_player)
	#AudioManager.play_background(current_round.background_music, -30.0)
	start_round()
	Engine.time_scale = 0.8

func handle_pause(player_id: int):
	if Global.game_state == Global.GameState.PLAYING:
		Global.game_state = Global.GameState.PAUSED
		bring_up_pause_menu(player_id)
	elif Global.game_state == Global.GameState.PAUSED:
		close_pause_menu()
		Global.game_state = Global.GameState.PLAYING
		
func bring_up_pause_menu(player_id: int):
	pause_menu_ui.visible = true
	fade_to_black_pause_menu.visible = true
	$PauseMenu/CenterContainer/VBoxContainer/ResumeButton.grab_focus()
	player_id_of_pauser = player_id
	Engine.time_scale = 0.0

func close_pause_menu():
	get_viewport().gui_release_focus()
	pause_menu_ui.visible = false
	fade_to_black_pause_menu.visible = false
	Engine.time_scale = 1.0
	
func _on_exit_to_main_menu_button_pressed() -> void:
	Engine.time_scale = 1.0
	Global.game_state = Global.GameState.BETWEEN_ROUNDS
	get_tree().change_scene_to_file(
        "res://scenes/main_menu.tscn"
	)
	
func _on_resume_button_pressed() -> void:
	var player_id: int = player_id_of_pauser
	player_id_of_pauser = -1
	handle_pause(player_id)

func handle_score_snail(team: String)->void:
	Global.snail_win.emit(team)

func handle_score_berry(team: String)->void:
	if team == "Gold":
		gold_team_current_berries += 1
	if team == "Blue":
		blue_team_current_berries += 1
	
	if gold_team_current_berries == gold_berries_needed_to_win or\
	   blue_team_current_berries == blue_berries_needed_to_win:
		Global.berry_win.emit(team)

func handle_kill_player(team: String):
	if team == "Gold":
		gold_team_current_players -= 1
	if team == "Blue":
		blue_team_current_players -= 1
	if gold_team_current_players == 0:
		AudioManager.play_sound(win_sound, -20.0, 0, 0, AudioManager.Bus.MASTER, false)
		Global.military_win.emit("Blue")
	if blue_team_current_players == 0:
		AudioManager.play_sound(win_sound, -20.0, 0, 0, AudioManager.Bus.MASTER, false)
		Global.military_win.emit("Gold")


func round_win(winning_team: String):
	if Global.game_state != Global.GameState.BETWEEN_ROUNDS:
		await get_tree().create_timer(Global.AFTER_WINNING_GLOAT_TIME).timeout
		
		Global.game_state = Global.GameState.BETWEEN_ROUNDS
		if winning_team == "Blue":
			print("game manager says blue wins")
			blue_team_score += 1
		elif winning_team == "Gold":
			print("game manager says gold wins")
			gold_team_score += 1
			
		Global.winning_team = winning_team
		current_round_number += 1

func game_end():
	Engine.time_scale = 1.0
	Global.set_over.emit(Global.winning_team)
	get_tree().change_scene_to_file(
        "res://scenes/game_end_screen.tscn"
	)
	

func slam_label(label: Label):
	label.modulate.a = 0.0
	
	var curr_scale = label.scale 
	label.scale = curr_scale * 0.25

	var tween = create_tween()

	# Fade in and grow past the final size.
	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 1.0, 0.25)
	tween.tween_property(label, "scale", curr_scale * 1.6, 0.25)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

	## Then settle back to the normal size.
	tween.set_parallel(false)
	tween.tween_property(label, "scale", curr_scale, 0.12)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)

func set_random_screen_scroll_amount(x_options: int, y_options: int) -> void:
	# splits screen space into x equal chunks and then randomly scrolls the 
	# screen this fraction. So, if x_options = 2, then can either scroll 0 or 0.5,
	# aka not at all or half the screen.
	var scroll_x = randi_range(0, x_options-1)
	var scroll_y = randi_range(0, y_options-1)
	var x_offset: float = scroll_x / float(x_options)
	var y_offset: float = scroll_y / float(y_options)
	scroll_screen_effect.scroll_timed(Vector2(x_offset, y_offset), 2.0)

func _reset_wrap_bounds(wrap_bounds: ReferenceRect) -> void:
	for node in get_tree().get_nodes_in_group("Wrap"):
		node.wrap_bounds = current_round.wrap_bounds

func start_round():
	Global.round_start.emit()
	camera.zoom = current_round.zoom_amount if current_round.zoom_amount != Vector2.ZERO else default_zoom
	_reset_wrap_bounds(current_round.wrap_bounds)
	
	#if current_round_number == 1:
		#scroll_screen_effect.scroll_continuous(Vector2(0.5, 0.0), 0.2/3)
	#if current_round_number == 2:
		#scroll_screen_effect.scroll_timed(Vector2(0, 0), 2.0)
		#scroll_screen_effect.scroll_continuous(Vector2(0.5, 0.5), 0.2)
	# handle game state values
	blue_team_current_berries = 0
	gold_team_current_berries = 0
	blue_berries_needed_to_win = 0
	gold_berries_needed_to_win = 0
	blue_team_current_players = 3
	gold_team_current_players = 3
	for node in get_tree().get_nodes_in_group("Blue"):
		if node is AwardHole:
			blue_berries_needed_to_win += 1
			
	for node in get_tree().get_nodes_in_group("Gold"):
		if node is AwardHole:
			gold_berries_needed_to_win += 1
	# Set up UI to play again. Useful for 2nd round and onwards	
	#Engine.time_scale = 1.0
	AudioManager.play_sound(round_start_sound, -20)
	round_label.text = "Round %s" % current_round_number	
	go_label.modulate.a = 0.0
	go_control.position = go_control_pos
	round_label.modulate.a = 0.0
	round_control.position = round_control_pos
	round_circle.modulate.a = 1.0
	
	# Play expanding circle animation and fade in Round Label. Then wait 
	round_circle.play("default")
	var tween = create_tween()
	tween.tween_property(round_label, "modulate:a", 1.0, 0.7)
	await get_tree().create_timer(1.2).timeout
	
	# Slam Go label and wait
	slam_label(go_label)
	await get_tree().create_timer(0.7).timeout
	
	# Make labels scatter left and right and fade out circle. Then start the round
	var round_tween = create_tween()
	round_tween.set_trans(Tween.TRANS_QUAD)
	round_tween.set_ease(Tween.EASE_IN_OUT)
	var go_tween = create_tween()
	go_tween.set_trans(Tween.TRANS_QUAD)
	go_tween.set_ease(Tween.EASE_IN_OUT)
	
	round_tween.tween_property(
		round_control,
		"position",
		round_control.position + Vector2(-2000, 0),
		0.8
	)

	go_tween.tween_property(
		go_control,
		"position",
		go_control.position + Vector2(2000, 0),
		0.8
	)
	
	var round_circle_tween = create_tween()
	round_circle_tween.tween_property(round_circle, "modulate:a", 0.0, 0.3)
	
	Global.game_state = Global.GameState.PLAYING
	

func end_round():
	# Turn off player input
	AudioManager.play_sound(round_win_sound, -14)

	# Load new Round immeditately
	#var new_round = preload("res://scenes/map_forest_1.tscn").instantiate()
	#new_round.name = "CurrentRound"
	var new_round
	if current_round_number % 2 == 1:
		new_round = preload("res://scenes/map_forest_zoom_out.tscn").instantiate()
	else:
		new_round = preload("res://scenes/map_forest_1.tscn").instantiate()
	new_round.name = "CollisionTestRound"
	
	# Fade to dim
	fade_to_black.color = Color.BLACK
	fade_to_black.modulate = Color(1, 1, 1, 0)
	var tween_darken = create_tween()
	tween_darken.tween_property(fade_to_black, "modulate:a", 0.75, 0.4)
	
	# Display current score and wait a bit
	round_end_ui.visible = true
	round_end_ui.modulate.a = 0.0
	var tween_show_ui = create_tween()
	tween_show_ui.tween_property(round_end_ui, "modulate:a", 1.0, 0.4)
	await get_tree().create_timer(1.1).timeout
	
	#Update Score
	for i in gold_win_icons.size():
		if i < gold_team_score:
			gold_win_icons[i].visible = true
			gold_win_icons[i].get_node("AnimatedSprite2D2").speed_scale = 1 
	for i in blue_win_icons.size():
		if i < blue_team_score:
			blue_win_icons[i].visible = true
			blue_win_icons[i].get_node("AnimatedSprite2D2").speed_scale = 1 
	AudioManager.play_sound(round_win_increment, -14)
	await get_tree().create_timer(1.75 ).timeout
	
	
	# Delete current round and instantiate new one
	if current_round != null:
		current_round.queue_free()
		await current_round.tree_exited
	get_parent().add_child(new_round)
	current_round = new_round
	
	# Turn off score UI
	round_end_ui.visible = false
	fade_to_black.modulate.a = 0.0
	
	if gold_team_score == wins_needed or\
	   blue_team_score == wins_needed:
		game_end()
	else:
		start_round()
