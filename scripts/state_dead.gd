class_name DeadState extends State

var respawn_location: Vector2 
var DEATH_DURATION: float = 1.0
var IFRAME_DURATION_AFTER_RESPAWN_TIME: float = 1.2
var EXTEND_IFRAME_DURATION_TIME: float = 0.5
var death_timer: float = 0
var this_death_effect: GPUParticles2D = null
var death_effect: PackedScene = preload("res://scenes/death_particles.tscn")
var death_location: Vector2

@export var death_sound: AudioStream
@export var gold_death_particles_gradient: Texture2D
@export var blue_death_particles_gradient: Texture2D
@export var specific_spawn_point: Marker2D

func enter() -> void:
	#print("idle")
	if body.has_berry:
		animated_sprite.play("idle")
		body.award.throw(Vector2.ZERO)
	else:
		animated_sprite.play("idle")
	state_label.text = "dead"
	
	death_location = body.global_position
	body.animated_sprite.self_modulate = Color.BLACK
	body.is_interactable = false
	body.platform_collider.set_deferred("disabled", true)
	body.iframe_duration_timer = DEATH_DURATION + IFRAME_DURATION_AFTER_RESPAWN_TIME
	death_timer = DEATH_DURATION
	if body.is_in_group("Blue"):
		move_to_spawn_location("Blue")
	else:
		move_to_spawn_location("Gold")
	
	if this_death_effect == null:
		this_death_effect = death_effect.instantiate()
		this_death_effect.process_material = this_death_effect.process_material.duplicate()
		var material := this_death_effect.process_material
		if body.is_in_group("Gold"):
			material.color_ramp = gold_death_particles_gradient
		else:
			material.color_ramp = blue_death_particles_gradient
		get_parent().add_child(this_death_effect)
	
	this_death_effect.global_position = body.global_position
	this_death_effect.emitting = true
	this_death_effect.global_position = Vector2(death_location.x, death_location.y-7)
	AudioManager.play_sound(death_sound, -20.0)
	
	
func do(delta: float) -> void:
	death_timer = max(death_timer - delta, 0)
	if death_timer == 0:
		exit()

func physics_do(_delta: float) -> void:
	body.freeVelocity = Vector2.ZERO

func move_to_spawn_location(_team: String)-> Vector2:
	var spawn_point: Marker2D
	
	if specific_spawn_point != null:
		spawn_point = specific_spawn_point
	else:
		for node in get_tree().get_nodes_in_group("SpawnPoint"):
			if node.is_in_group(_team):
				spawn_point = node
	
	if spawn_point == null:
		print("Error, no spawn points found")
		return Vector2.ZERO
			
	body.global_position = spawn_point.global_position
	if spawn_point.is_in_group("FaceLeft"):
		body.animated_sprite.flip_h = true
	else:
		body.animated_sprite.flip_h = false
		
	return spawn_point.global_position
	

func exit() -> void:
	body.is_interactable = false
	body.animated_sprite.self_modulate = Color(0.2, 0.2, 0.2, 1.0)
	body.iframe_duration_timer = IFRAME_DURATION_AFTER_RESPAWN_TIME
	body.platform_collider.set_deferred("disabled", false)
