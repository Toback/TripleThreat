class_name ReplayManager extends Node

enum ReplayState {
	RECORDING,
	REWINDING,
	REPLAYING,
	FINISHED
}

const RECORD_FPS := 60
const RECORD_SECONDS := 4.2
const MAX_FRAMES := RECORD_FPS * RECORD_SECONDS

var state := ReplayState.RECORDING

var frames: Array[Dictionary] = []
var shader_time: float = 0.0
var replay_position: float = 0.0
var replay_speed: float = 1.0
var target_replay_speed: float = 1.0
var speed_tween: Tween
var rewind_slowdown_started := false

const STARTING_SPEED := 0.25
const NORMAL_SPEED := 1.0
const STARTING_REWIND_SPEED := 0.0
const REWIND_SPEED := -3.0
const GLOAT_SPEED := 0.25

const DURATION_TO_NORMAL_SPEED := 0.25
const DURATION_TO_MAX_REWIND_SPEED := 0.7
const DURATION_GLOAT_SPEED := 0.2
const SPEEDUP_DURATION := 0.4

var replay_objects: Array[Node2D] = []
var pending_audio_events: Array[Dictionary] = []
var pending_particle_events: Array[Dictionary] = []

@export var rewind_effect: ColorRect 
@export var vhs_sound: AudioStream
@export var play_tape_sound: AudioStream
@export var tape_scrub_sound: AudioStream
@export var start_rewind_sound: AudioStream
@export var rewind_ui: CanvasLayer
@export var pressing_play_ui: CanvasLayer

func _ready() -> void:
	AudioManager.register_replay_manager(self)
	Global.snail_win.connect(start_replay)
	Global.berry_win.connect(start_replay)
	Global.military_win.connect(start_replay)
	Global.round_start.connect(clear_replay)
	determine_replayable_objects()
	rewind_effect.visible = false
	rewind_ui.visible = false
	pressing_play_ui.visible = false

func clear_replay() -> void:
	if speed_tween and speed_tween.is_running():
		speed_tween.kill()
		
	state = ReplayState.RECORDING
	replay_position = 0.0
	replay_speed = STARTING_SPEED
	frames.clear()
	pending_audio_events.clear()
	determine_replayable_objects()
	
func determine_replayable_objects() -> void:
	replay_objects.clear()
	for node in get_tree().get_nodes_in_group("Replayable"):
		if node is Node2D:
			replay_objects.append(node)
			
func record_frame() -> void:
	var frame: Dictionary = {}
	shader_time += 1.0 / Engine.physics_ticks_per_second
	frame["shader_time"] = shader_time

	for object in replay_objects:
		if not is_instance_valid(object):
			continue
		
		frame[object.get_instance_id()] = {
			"position": object.global_position,
			"color": object.animated_sprite.self_modulate,
			"animation": object.animated_sprite.animation,
			"animation_frame": object.animated_sprite.frame,
			"flip_h": object.animated_sprite.flip_h,
			"visible": object.visible
		}
	
	frame["audio_events"] = pending_audio_events.duplicate()
	pending_audio_events.clear()
	
	frame["particle_events"] = pending_particle_events.duplicate()
	pending_particle_events.clear()
	
	frames.append(frame)
		
	if frames.size() > MAX_FRAMES:
		frames.pop_front()

func record_audio_event(event: Dictionary) -> void:
	if state != ReplayState.RECORDING:
		return
		
	pending_audio_events.append(event.duplicate())

func record_particle_event(particles: GPUParticles2D) -> void:
	if state != ReplayState.RECORDING:
		return
		
	pending_particle_events.append({
		"particles": particles,
		"position": particles.global_position,
		"rotation": particles.global_rotation
	})
	

func start_replay(team: String) -> void:
	rewind_slowdown_started = false
	await get_tree().create_timer(Global.AFTER_WINNING_GLOAT_TIME).timeout
	if state == ReplayState.RECORDING:
		if frames.is_empty():
			return
			
		for object in replay_objects:
			if is_instance_valid(object):
				object.process_mode = Node.PROCESS_MODE_DISABLED
				
		rewind_effect.visible = true
		rewind_ui.visible = true
		replay_position = float(frames.size() - 1)
		# Stops looping sounds such as wall clings from happening during replay
		# No stopping event exists except for this
		AudioManager.stop_all_non_background_sounds()
		AudioManager.play_sound(vhs_sound, -11.0, 0.0, 0.0)
		AudioManager.play_sound(tape_scrub_sound, -14.0, 0.0, 0.0)
		AudioManager.play_sound(start_rewind_sound, -10.0, 0.0, 0.0)
		replay_speed = STARTING_REWIND_SPEED
		tween_replay_speed(REWIND_SPEED, DURATION_TO_MAX_REWIND_SPEED)
		state = ReplayState.REWINDING

func tween_replay_speed(target_speed: float, duration: float) -> void:
	if speed_tween and speed_tween.is_running():
		speed_tween.kill()

	speed_tween = create_tween()

	speed_tween.set_trans(Tween.TRANS_QUINT)
	speed_tween.set_ease(Tween.EASE_IN_OUT)

	speed_tween.tween_property(self, "replay_speed", target_speed, duration)

func apply_frame(frame_index: int) -> void:
	if frames.is_empty():
		return

	frame_index = clampi(
		frame_index,
		0,
		frames.size() - 1
	)

	var frame := frames[frame_index]
	
	RenderingServer.global_shader_parameter_set(
		"replay_time",
		frame["shader_time"]
	)
	
	for object in replay_objects:
		if not is_instance_valid(object):
			continue

		var id := object.get_instance_id()

		if not frame.has(id):
			continue

		var data: Dictionary = frame[id]
		
		object.global_position = data["position"]
		object.animated_sprite.self_modulate = data["color"]
		object.animated_sprite.animation = data["animation"]
		object.animated_sprite.frame = data["animation_frame"]
		object.animated_sprite.flip_h = data["flip_h"]
		object.visible = data["visible"]

func play_frame_particles(frame_index: int) -> void:
	if frame_index < 0 or frame_index >= frames.size():
		return
		
	var frame: Dictionary = frames[frame_index]
	
	for event in frame.get("particle_events", []):
		var particles: GPUParticles2D = event["particles"]
		
		if not is_instance_valid(particles):
			continue

		particles.global_position = event["position"]
		particles.global_rotation = event["rotation"]
		
		particles.restart()

func advance_replay(delta: float) -> void:
	var previous_position := replay_position
	replay_position += (replay_speed * delta * Engine.physics_ticks_per_second)
	replay_position = clampf(replay_position,  0.0, float(frames.size() - 1))
	apply_frame(int(replay_position))
	
	if state == ReplayState.REPLAYING or state == ReplayState.FINISHED:
		var first_frame := int(previous_position) + 1
		var last_frame := int(replay_position)
		for i in range(first_frame, last_frame + 1):
			for event in frames[i].get("audio_events", []):
				AudioManager.play_replay_event(event)
			play_frame_particles(i)
			
func _physics_process(delta: float) -> void:
	match state:
		ReplayState.RECORDING:
			shader_time += delta
			RenderingServer.global_shader_parameter_set(
				"replay_time",
				shader_time
			)
			record_frame()
		
		ReplayState.REWINDING:
			advance_replay(delta)
			
			if replay_position <= 60.0 and not rewind_slowdown_started:
				rewind_slowdown_started = true
				rewind_ui.visible = false
				pressing_play_ui.visible = true
				tween_replay_speed(-0.8,0.3)
				AudioManager.play_sound(play_tape_sound, -11.0)
				
			if replay_position <= 0.0:
				replay_position = 0.0
				
				if speed_tween and speed_tween.is_running():
					speed_tween.kill()
					
				replay_speed= 0.0
				tween_replay_speed(NORMAL_SPEED, DURATION_TO_NORMAL_SPEED)
				state = ReplayState.REPLAYING
				
				pressing_play_ui.visible = false
				rewind_effect.visible = false
				
		ReplayState.REPLAYING:
			advance_replay(delta)
			if replay_position >= RECORD_FPS * (RECORD_SECONDS - Global.AFTER_WINNING_GLOAT_TIME):
				state = ReplayState.FINISHED
				Global.replay_finished.emit()
				tween_replay_speed(GLOAT_SPEED,DURATION_GLOAT_SPEED)
				
		ReplayState.FINISHED:
			advance_replay(delta)
			
func _exit_tree() -> void:
	AudioManager.unregister_replay_manager(self)
