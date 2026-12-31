class_name DummyState extends State

@export var MOVEMENT_DIRECTION: Vector2
var normalized_movement_direction: Vector2
@onready var player_input = %input_component

func enter() -> void:
	#print("idle")
	if body.has_berry:
		animated_sprite.play("idle")
	else:
		animated_sprite.play("idle")
	state_label.text = "dummy"
	normalized_movement_direction = MOVEMENT_DIRECTION.normalized()
	
func do(_delta: float) -> void:
	_face_dummy_input()
	return

func physics_do(_delta: float) -> void:
	if Global.game_state == Global.GameState.PLAYING:
		body.freeVelocity.x = normalized_movement_direction.x * $"../run_state".RUN_SPEED
		body.freeVelocity.y = normalized_movement_direction.y * $"../flap_state".AIR_SPEED
	else:
		body.freeVelocity = Vector2.ZERO

func _face_dummy_input() -> void:
	### flip sprite
	if MOVEMENT_DIRECTION.x > 0:
		animated_sprite.flip_h = false
	elif MOVEMENT_DIRECTION.x < 0:
		animated_sprite.flip_h = true

func turn_off_dummy()->void:
	body.player_input = player_input
	body.DUMMY_BOOL = false
	
func turn_on_dummy()->void:
	body.player_input = null
	body.DUMMY_BOOL = true

func exit() -> void:
	return
