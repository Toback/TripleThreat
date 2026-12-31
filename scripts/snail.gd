extends Node2D

@export var disco_ball_sound: AudioStream

const SPEED = 20

var animated_sprite: AnimatedSprite2D
var direction = 1
var player_near = false
var snail_scored = false
var audio_stream: AudioStreamPlayer2D
var fade_tween: Tween
enum OutlineMode {
	NONE,
	BLUE,
	GOLD,
	BOTH
}
@export var cross_finish_line_sound: AudioStream

func _ready():
	animated_sprite = $AnimatedSprite2D
	$OnSnailCheck.body_entered.connect(_player_rides_snail)
	$OnSnailCheck.body_exited.connect(_player_leaves_snail)
	$CrossFinishLineCheck.area_entered.connect(_snail_crossed_finish_line)
	animated_sprite.play("idle")
	#audio_stream = AudioStreamPlayer2D.new()
	#add_child(audio_stream)
	#audio_stream.bus = "Reverb"
	Global.pause_game.connect(handle_pause)

func _player_rides_snail(body):
	if body.is_in_group("Player"):
		#print("player near")
		player_near = true
		
	if body.is_in_group("Net"):
		print("Finish!222!")
		return

func _player_leaves_snail(body):
	if body.is_in_group("Player"):
		player_near = false
		
func _snail_crossed_finish_line(area):
	if area.is_in_group("Net") and Global.game_state == Global.GameState.PLAYING:
		if area.is_in_group("Blue"):
			Global.snail_crossed_finish.emit("Blue")
		elif area.is_in_group("Gold"):
			Global.snail_crossed_finish.emit("Gold")
		AudioManager.play_sound(cross_finish_line_sound, -40.0)
		snail_scored = true
	
func set_outline(blue_pushing: bool, gold_pushing: bool) -> void:
	var mode: OutlineMode = OutlineMode.NONE
	
	if blue_pushing and gold_pushing:
		mode = OutlineMode.BOTH
	elif blue_pushing:
		mode = OutlineMode.BLUE
	elif gold_pushing:
		mode = OutlineMode.GOLD
	
	var material := animated_sprite.material as ShaderMaterial
	
	material.set_shader_parameter("outline_mode", mode)
	material.set_shader_parameter("color_sections", 6.0)

func handle_pause(player_id: int):
	AudioManager.pause_loop(audio_stream)
	#audio_stream.stream_paused = true
	
func _physics_process(delta):
	if snail_scored:
		return 

	var blue_count = 0
	var gold_count = 0
	var moving = false

	for body in $OnSnailCheck.get_overlapping_bodies():
		if body.is_in_group("Player") and body.is_in_group("Blue"):
			blue_count += 1
		elif body.is_in_group("Player") and body.is_in_group("Gold"):
			gold_count += 1

	if blue_count > gold_count:
		animated_sprite.play("moving")
		set_outline(true, false)
		direction = -1
		moving = true
		#sprite.flip_h = true
	elif gold_count > blue_count:
		animated_sprite.play("moving")
		set_outline(false, true)
		moving = true
		direction = 1
		#sprite.flip_h = false
	else:
		if gold_count > 0:
			set_outline(true, true)
		else:
			set_outline(false, false)
		animated_sprite.play("idle")
		moving = false
		direction = 0
	
	if moving and Global.game_state == Global.GameState.PLAYING:
		if audio_stream == null:
			audio_stream = AudioManager.play_loop(disco_ball_sound, -18.0, 0.0, 0.0, AudioManager.Bus.REVERB)
		else:
			if !audio_stream.playing:
				AudioManager.stop_loop(audio_stream)
				audio_stream = null
	else:
		if audio_stream != null:
			AudioManager.stop_loop(audio_stream)
			audio_stream = null
	
	position.x += direction * SPEED * delta

func _exit_tree() -> void:
	if audio_stream != null:
		AudioManager.stop_loop(audio_stream)
		audio_stream = null
