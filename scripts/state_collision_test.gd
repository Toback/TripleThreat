class_name CollisionTestState extends State

@export var MOVEMENT_DIRECTION: Vector2
var normalized_movement_direction: Vector2

func enter() -> void:
	#print("idle")
	if body.has_berry:
		animated_sprite.play("flap")
	else:
		animated_sprite.play("flap")
	state_label.text = "collision_test"
	normalized_movement_direction = MOVEMENT_DIRECTION.normalized()
	
func do(_delta: float) -> void:
	return

func physics_do(_delta: float) -> void:
	if Global.game_state == Global.GameState.PLAYING:	
		body.freeVelocity.x = normalized_movement_direction.x * $"../run_state".RUN_SPEED
		body.freeVelocity.y = normalized_movement_direction.y * $"../flap_state".AIR_SPEED


func exit() -> void:
	return
