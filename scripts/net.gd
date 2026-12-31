extends Area2D

var team: String
var this_win_explosion: GPUParticles2D = null
var win_explosion: PackedScene = preload("res://scenes/death_particles.tscn")

@export var win_particles_gradient: Texture2D
@export var win_sound: AudioStream

func _ready() -> void:
	if is_in_group("Blue"):
		team = "Blue"
	elif is_in_group("Gold"):
		team = "Gold"
	Global.snail_win.connect(snail_win_explosion)
				
func snail_win_explosion(_team: String)->void:
	if _team == team:
		this_win_explosion = win_explosion.instantiate()
		this_win_explosion.process_material = this_win_explosion.process_material.duplicate()
		var this_material := this_win_explosion.process_material
		this_material.color_ramp = win_particles_gradient
		get_parent().add_child(this_win_explosion)
		
		this_win_explosion.global_position = global_position
		this_win_explosion.emitting = true
		AudioManager.play_sound(win_sound, -20.0, 0, 0, AudioManager.Bus.MASTER, false)
		this_win_explosion.global_position = Vector2(global_position.x, global_position.y-10)
	
		await get_tree().create_timer(1.0).timeout
		
		this_win_explosion.queue_free()
