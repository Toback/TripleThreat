class_name DeadState extends State

var respawn_location: Vector2 
var DEATH_DURATION: float = 1.0
var IFRAME_DURATION_AFTER_RESPAWN_TIME: float = 1.2
var EXTEND_IFRAME_DURATION_TIME: float = 0.5
var death_timer: float = 0
var this_death_effect: GPUParticles2D = null
var death_effect: PackedScene = preload("res://scenes/player_death_effect.tscn")
var death_location: Vector2
@export var death_sound: AudioStream

func enter() -> void:
	#print("idle")
	if body.has_berry:
		animated_sprite.play("idle")
	else:
		animated_sprite.play("idle")
	state_label.text = "dead"
	
	death_location = body.global_position
	body.animated_sprite.self_modulate = Color.BLACK
	body.is_interactable = false
	body.platform_collider.set_deferred("disabled", true)
	body.global_position = respawn_location
	body.iframe_duration_timer = DEATH_DURATION + IFRAME_DURATION_AFTER_RESPAWN_TIME
	death_timer = DEATH_DURATION
	
	if this_death_effect == null:
		this_death_effect = death_effect.instantiate()
		get_parent().add_child(this_death_effect)
	
	this_death_effect.global_position = body.global_position
	this_death_effect.emitting = true
	play_sound(death_sound, -20.0)
	
	
func do(delta: float) -> void:
	this_death_effect.global_position = Vector2(death_location.x, death_location.y-7)
	death_timer = max(death_timer - delta, 0)
	if death_timer == 0:
		exit()

func physics_do(_delta: float) -> void:
	body.freeVelocity = Vector2.ZERO

func exit() -> void:
	body.is_interactable = false
	body.animated_sprite.self_modulate = Color(0.2, 0.2, 0.2, 1.0)
	body.iframe_duration_timer = IFRAME_DURATION_AFTER_RESPAWN_TIME
	body.platform_collider.set_deferred("disabled", false)
