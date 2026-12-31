class_name Player extends CharacterBody2D

var coyote_timer: float
var dash_coyote_timer: float
var jump_buffer_timer: float
var dash_cooldown_timer: float
var iframe_duration_timer: float
var freeVelocity: Vector2 = Vector2.ZERO
var physics_frame: int = 0
var is_interactable: bool = true
var bounce_speed: Vector2 = Vector2.ZERO
var state: State
var input_dir: Vector2
var input_jump: bool
var input_pause: bool
var input_dash: bool
var grounded: bool = false
var walled: bool = false
var has_berry: bool = false
var wall_jump_grace_timer: float = 0.0
var award : Award = null
var valid_jump_bool: bool = false
var valid_flap_bool: bool = false
var valid_dash_bool: bool = false
var last_wrap_direction := Vector2i.ZERO
var wrap_margin := 20.0
var jumped_from_wall: bool = false

@onready var wrap_bounds: ReferenceRect = get_tree().get_first_node_in_group("WrapBounds")

@export var PLAYER_ID := 0 
@export var DUMMY_BOOL: bool 
@export var WRAP_BOOL: bool 
@export var COYOTO_TIME := 0.07 # Always let warriors start with a big jump in the air
@export var BOUNCE_TIME := 0.5
@export var WALL_JUMP_GRACE_TIME := 0.15
@export var Scarf: Node2D 

var audio_index: int = 0
@onready var audio_streams: Array[AudioStreamPlayer2D] = []
@onready var berry_sprite: Sprite2D = $BerrySprite
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wrap_wrenderer = $AnimatedSprite2D/WrapRenderer
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var platform_collider: CollisionShape2D = $PlatformCollider
@onready var left_wall_cling_ray: RayCast2D = $left_wall_cling_ray
@onready var left_ledge_grab_ray: RayCast2D = $left_ledge_grab_ray
@onready var left_ledge_corner_detector_ray: RayCast2D = $left_ledge_corner_detector_ray
@onready var left_wall_cling_top_ray: RayCast2D = $left_wall_cling_top_ray
@onready var left_wall_check_for_leaving_jump: RayCast2D = $left_wall_check_for_leaving_jump
@onready var left_wall_check_for_leaving_jump_top: RayCast2D = $left_wall_check_for_leaving_jump_top
@onready var right_wall_cling_top_ray: RayCast2D = $right_wall_cling_top_ray
@onready var right_wall_cling_ray: RayCast2D = $right_wall_cling_ray
@onready var right_ledge_grab_ray: RayCast2D = $right_ledge_grab_ray
@onready var right_ledge_corner_detector_ray: RayCast2D = $right_ledge_corner_detector_ray
@onready var right_wall_check_for_leaving_jump: RayCast2D = $right_wall_check_for_leaving_jump
@onready var right_wall_check_for_leaving_jump_top: RayCast2D = $right_wall_check_for_leaving_jump_top
@onready var state_label: Label = $StateLabel
@onready var bounce_state: BounceState                = $states/bounce_state 
@onready var crouch_state: CrouchState                = $states/crouch_state
@onready var dash_state: DashState                    = $states/dash_state
@onready var flap_state: FlapState                    = $states/flap_state     
@onready var idle_state: IdleState                    = $states/idle_state 
@onready var jump_state: JumpState                    = $states/jump_state
@onready var run_state: RunState                      = $states/run_state
@onready var wall_cling_state: WallClingState         = $states/wall_cling_state
@onready var ledge_grab_state: LedgeGrabState         = $states/ledge_grab_state
@onready var dummy_state: DummyState                  = $states/dummy_state
@onready var dead_state: DeadState                    = $states/dead_state
@onready var player_input: InputComponent             = $input_component

func _ready() -> void:
	Global.round_start.connect(prepare_player_for_new_round)
	for audio_stream in $AudioStreams.get_children():
		audio_streams.append(audio_stream as AudioStreamPlayer2D)
	
	bounce_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	crouch_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	dash_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	flap_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	idle_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	jump_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	run_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	wall_cling_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	ledge_grab_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	dummy_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	dead_state.setup(self, animated_sprite, player_input, state_label, audio_streams)
	
	set_state(idle_state)
	
	if DUMMY_BOOL:
		player_input = null
	prepare_player_for_new_round()
	
func _process(delta: float) -> void:
	#print(process_mode, " ", Global.game_state)
	if Global.game_state == Global.GameState.BETWEEN_ROUNDS:
		input_dir = Vector2.ZERO
		input_jump = false
		input_dash = false
	elif Global.game_state == Global.GameState.PAUSED or dead_state.death_timer > 0:
		input_dir = Vector2.ZERO
		input_jump = false
		input_dash = false
		if !DUMMY_BOOL and player_input.wants_pause(PLAYER_ID):
			Global.pause_game.emit(PLAYER_ID)
	elif !DUMMY_BOOL and Global.game_state == Global.GameState.PLAYING:
		input_dir = player_input.get_movement_direction(PLAYER_ID)
		input_jump = player_input.wants_jump(PLAYER_ID)
		input_dash = player_input.wants_dash(PLAYER_ID)
		if player_input.wants_pause(PLAYER_ID):
			Global.pause_game.emit(PLAYER_ID)
	
	_handle_timers(delta)
	
	if input_dash and dash_state.can_dash:
		if grounded:
			dash_state.dashed_from_ground = true
		if state == crouch_state:
			dash_state.dashed_from_crouch = true
		valid_dash_bool = true

	### Handle jump and flapping
	# Check if we're allowed to jump by seeing if we're 
	# on the ground or recently left it
	if grounded || coyote_timer > 0 || dash_coyote_timer > 0 || ((left_wall_cling_ray.is_colliding() or left_wall_cling_top_ray.is_colliding()) and not has_berry) || ((right_wall_cling_ray.is_colliding() or right_wall_cling_top_ray.is_colliding()) and not has_berry):
		# Jump if the button was pressed or we registered a jump recently
		if input_jump || jump_buffer_timer > 0: 
			# Only a valid jump if we didn't recently wall jump
			if jump_state.wall_jump_duration_timer == 0:
				valid_jump_bool = true
	else:
		# If we aren't on the ground but received a jump input then flap
		if input_jump:
			valid_flap_bool = true

	
	if iframe_duration_timer == 0:
		is_interactable = true
		animated_sprite.self_modulate = Color.WHITE
	
	_select_state()

	state.do(delta)
	
	valid_flap_bool = false
	valid_jump_bool = false
	valid_dash_bool = false
	
func _select_state() -> void:	
	state.is_complete = false
	
	if dead_state.death_timer > 0:
		set_state(dead_state)
	elif bounce_state.bounce_timer > 0:
		set_state(bounce_state)
	elif DUMMY_BOOL:
		set_state(dummy_state)
	elif valid_jump_bool:
		# Overwrite the state, because if we're already jumping
		# but we received a jump input that we're allowed to do
		# then we must jump again. If it was false, we may already 
		# be jumping when we receive a valid jump input, meaning we'd
		# stay in jump, but we wouldn't get an impulse upward
		set_state(jump_state, true)
	elif dash_state.dash_timer > 0 or valid_dash_bool:
		# Can never be valid to dash during a dash, so don't need
		# to overwrite the state on valid dash input.
		set_state(dash_state)
	elif valid_flap_bool:
		set_state(flap_state)
	elif grounded:
		if input_dir.y >= 0.5:
			set_state(crouch_state)
		elif input_dir.x == 0:
			set_state(idle_state)
		else:
			set_state(run_state)
	#Not liking how ledge grab feels at the moment. Leaving code for now
	#elif (
			#(
				#(!left_wall_check_for_leaving_jump_top.is_colliding() and left_ledge_grab_ray.is_colliding() and input_dir.x < -0.5) or
				#(!right_wall_check_for_leaving_jump_top.is_colliding() and right_ledge_grab_ray.is_colliding() and input_dir.x >  0.5)  
			#) and not has_berry and !grounded
			#or
			#ledge_grab_state.playing_animation
		#):
		#var corner: Vector2 = Vector2.ZERO
		#if state != ledge_grab_state:
			#if right_ledge_grab_ray.is_colliding():
				#corner = Vector2(
					#right_ledge_grab_ray.get_collision_point().x,
					#right_ledge_corner_detector_ray.get_collision_point().y
				#)
			#elif left_ledge_grab_ray.is_colliding():
				#corner = Vector2(
					#left_ledge_grab_ray.get_collision_point().x,
					#left_ledge_corner_detector_ray.get_collision_point().y
				#)
			#else:
				#print("Corner Detection Error")
		#ledge_grab_state.corner_location = corner
		#set_state(ledge_grab_state)
	# If you're pressing into a wall
	elif (
			((left_wall_cling_ray.is_colliding() or left_wall_cling_top_ray.is_colliding())  and input_dir.x < -0.5) or
			((right_wall_cling_ray.is_colliding() or right_wall_cling_top_ray.is_colliding()) and input_dir.x >  0.5)  
		) and jump_state.wall_jump_duration_timer == 0 and !has_berry and velocity.y > 0:	
		set_state(wall_cling_state)
	# Not grounded, not against a wall, must be in the air
	# Should probably replace this with "freefalling" state or something
	else:
		if state == jump_state:
			set_state(jump_state)
		else:
			# if we were previously in run state, then we just walked off the edge
			# set our "y" velocity to 0 in this case. Otherwise, add onto it like normal
			# because we came from a Dash or some other state.
			if state == run_state:
				flap_state.entered_from_run_state = true
			set_state(flap_state)

func set_state(new_state : State, over_ride:bool = false) -> void:
	if new_state != null and (state != new_state || over_ride):
		if state != null:
			state.exit()
		
		state = new_state
		state.initialize()
		state.enter()
	
func _handle_timers(delta: float) -> void:
	### Handle timers
	if grounded:
		coyote_timer = COYOTO_TIME
	else:
		coyote_timer = max(coyote_timer - delta, 0)
	dash_coyote_timer = max(dash_coyote_timer - delta, 0)
	dash_cooldown_timer = max(dash_cooldown_timer - delta, 0)
	jump_buffer_timer = max(jump_buffer_timer - delta, 0)
	wall_jump_grace_timer = max(wall_jump_grace_timer - delta, 0)
	iframe_duration_timer = max(iframe_duration_timer - delta, 0)

func _physics_process(delta: float) -> void:	
	physics_frame += 1
	state.physics_do(delta)
	
	velocity = freeVelocity
	
	_face_input()
	_extend_iframe_duration()
	if WRAP_BOOL:
		wrap_wrenderer.visible = true
		_wrap_character()
	else:
		wrap_wrenderer.visible = false
	move_and_slide()
	grounded = is_on_floor()
	walled   = is_on_wall()

	if dash_cooldown_timer == 0:
		if dash_state.dashed_from_ground_into_ground:
			dash_state.can_dash = true
			dash_state.dashed_from_ground_into_ground = false
		if jumped_from_wall:
			dash_state.can_dash = true
			jumped_from_wall = false
		elif grounded or state == wall_cling_state:
			dash_state.can_dash = true
			
	if jump_state.wall_jump_duration_timer > 0:
			jumped_from_wall = true
	

func _extend_iframe_duration() -> void:
	for body in $HitBox.get_overlapping_bodies():
		if body == self:
			continue
		if body.is_in_group("Player") and !body.is_interactable and (
			body.is_in_group("Blue") and is_in_group("Gold") or
			body.is_in_group("Gold") and is_in_group("Blue")
		):
			body.iframe_duration_timer = max(body.iframe_duration_timer, body.dead_state.EXTEND_IFRAME_DURATION_TIME)
		
		

func _wrap_character() -> void:
	var half_width  = wrap_bounds.size.x / 2
	var half_height = wrap_bounds.size.y / 2

	var wrap_direction := Vector2i.ZERO

	# Determine horizontal wrap thresholds
	var left_limit = -half_width
	var right_limit = half_width

	# Determine vertical wrap thresholds
	var top_limit = -half_height
	var bottom_limit = half_height

	# Add margin if we just wrapped in the opposite direction
	if last_wrap_direction.x > 0:
		right_limit += wrap_margin
	elif last_wrap_direction.x < 0:
		left_limit -= wrap_margin

	if last_wrap_direction.y > 0:
		bottom_limit += wrap_margin
	elif last_wrap_direction.y < 0:
		top_limit -= wrap_margin


	# Horizontal wrap
	if global_position.x < left_limit:
		global_position.x += wrap_bounds.size.x
		wrap_direction.x = -1

	elif global_position.x > right_limit:
		global_position.x -= wrap_bounds.size.x
		wrap_direction.x = 1


	# Vertical wrap
	if global_position.y < top_limit:
		global_position.y += wrap_bounds.size.y
		wrap_direction.y = -1

	elif global_position.y > bottom_limit:
		global_position.y -= wrap_bounds.size.y
		wrap_direction.y = 1


	# Store the most recent wrap direction
	if wrap_direction != Vector2i.ZERO:
		last_wrap_direction = wrap_direction


	# Clear the restriction once we're safely back inside
	if (
		global_position.x > -half_width + wrap_margin and
		global_position.x < half_width - wrap_margin and
		global_position.y > -half_height + wrap_margin and
		global_position.y < half_height - wrap_margin
	):
		last_wrap_direction = Vector2i.ZERO

func _face_input() -> void:
	### flip sprite
	if input_dir.x > 0:
		animated_sprite.flip_h = false
	elif input_dir.x < 0:
		animated_sprite.flip_h = true

func _on_hit_box_body_entered(_body: Node2D) -> void:
	# Ensures only 1 player resolves the collision	
	if get_instance_id() < _body.get_instance_id() or _body == self:
		return
			
	# Check both players are alive
	if is_interactable and _body.is_interactable:
		# Check if it's a player and on the opposite team
		if _body.is_in_group("Player") and\
			(
				_body.is_in_group("Blue") and is_in_group("Gold") or
				_body.is_in_group("Gold") and is_in_group("Blue")
			):
			# Check height threshhold. If not met, then it's a bounce
			if abs(abs(_body.global_position.y) - abs(global_position.y)) >=4:
				# Someone is enough higher than someone else, then determine who dies.
				if _body.global_position.y < global_position.y:
					kill_player(_body, self)
				else:
					kill_player(self, _body)
			# If two players collided and they're both facing the same way,
			# then someone collided with someones back and a kill must happen.
			elif current_facing_direction() == _body.current_facing_direction():
				if current_facing_direction() == Vector2.LEFT:
					if _body.global_position.x < global_position.x:
						kill_player(self, _body)
					else:
						kill_player(_body, self)
				else:
					if _body.global_position.x > global_position.x:
						kill_player(self, _body)
					else:
						kill_player(_body, self)
			else:	
				var bounce_back = abs(abs(velocity)  + abs(_body.velocity)) * 0.25
				
				if velocity.x == 0:
					bounce_state.bounce_speed.x = -current_facing_direction().x * bounce_back.x
				else:
					bounce_state.bounce_speed.x = -sign(velocity.x) * bounce_back.x
					
				if _body.velocity.x == 0:
					_body.bounce_state.bounce_speed.x = -_body.current_facing_direction().x * bounce_back.x
				else:
					_body.bounce_state.bounce_speed.x = -sign(_body.velocity.x) * bounce_back.x
				
				bounce_state.bounce_timer = BOUNCE_TIME
				_body.bounce_state.bounce_timer = BOUNCE_TIME

func current_facing_direction() -> Vector2:
	if animated_sprite.flip_h:
		return Vector2.LEFT
	return Vector2.RIGHT
	
func kill_player(killer, victim) -> void:
	if victim.has_berry and !killer.has_berry:
		var temp_award: Award = victim.award
		victim.has_berry = false
		victim.award = null
		temp_award.pick_up(killer) 
	victim.set_state(victim.dead_state)
	if victim.is_in_group("Blue"):
		Global.kill_player.emit("Blue")
	else:
		Global.kill_player.emit("Gold")

func prepare_player_for_new_round() -> void:
	#print("preparing", process_mode, " ", Global.game_state)
	process_mode = Node.PROCESS_MODE_INHERIT
	velocity = Vector2.ZERO
	freeVelocity = Vector2.ZERO
	award = null
	has_berry = false
	animated_sprite.play("idle")
	set_state(idle_state)
	if is_in_group("Blue"):
		global_position = dead_state.move_to_spawn_location("Blue")
	else:
		global_position = dead_state.move_to_spawn_location("Gold")
