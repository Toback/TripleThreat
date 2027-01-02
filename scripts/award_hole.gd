class_name AwardHole extends Area2D

var team: String
var total_berries: int
var scored_berries: int = 0

var this_win_explosion: GPUParticles2D = null
var win_explosion: PackedScene = preload("res://scenes/death_particles.tscn")
var responsible_for_win_timer: float = 0

@export var COUNTS_AS_A_WINNING_BERRY_TIMER: float
@export var win_particles_gradient: Texture2D
@export var win_sound: AudioStream
@export var fill_sound: AudioStream
@export var animated_sprite: AnimatedSprite2D


func _ready() -> void:
	if is_in_group("Blue"):
		team = "Blue"
		animated_sprite.play("unfilled_blue")
	elif is_in_group("Gold"):
		team = "Gold"
		animated_sprite.play("unfilled_gold")
	Global.berry_win.connect(berry_win_explosion)

func _process(delta: float)-> void:
	responsible_for_win_timer = max(responsible_for_win_timer - delta, 0)
	
func _on_body_entered(_body: Node2D) -> void:
	if _body.is_in_group("Player") and _body.is_in_group(team) and "unfilled" in animated_sprite.animation:
		if _body.has_berry:
			if team == "Blue":
				animated_sprite.play("filled_blue")
			else:
				animated_sprite.play("filled_gold")
			_body.has_berry = false
			_body.award.visible = false
			_body.award.active = false
			_body.award = null
			responsible_for_win_timer = COUNTS_AS_A_WINNING_BERRY_TIMER
			AudioManager.play_sound(fill_sound, -40.0)
			Global.score_berry.emit(team)
				
func berry_win_explosion(_team: String)->void:
	if responsible_for_win_timer > 0:
		this_win_explosion = win_explosion.instantiate()
		this_win_explosion.process_material = this_win_explosion.process_material.duplicate()
		var material := this_win_explosion.process_material
		material.color_ramp = win_particles_gradient
		get_parent().add_child(this_win_explosion)
		
		this_win_explosion.global_position = global_position
		this_win_explosion.emitting = true
		AudioManager.play_sound(win_sound, -20.0, 0, 0, AudioManager.Bus.MASTER, false)
		this_win_explosion.global_position = Vector2(global_position.x, global_position.y-10)
	
		await get_tree().create_timer(1.0).timeout
		
		this_win_explosion.queue_free()
