extends Node

enum ReplayState {
	RECORDING,
	REWINDING,
	REPLAYING,
	FINISHED
}

const RECORD_FPS := 60
const RECORD_SECONDS := 4
const MAX_FRAMES := RECORD_FPS * RECORD_SECONDS

const REWIND_SPEED := 3.0

var state := ReplayState.RECORDING

var frames: Array[Dictionary] = []
var replay_position: float = 0.0

var replay_objects: Array[Node2D] = []

@export var rewind_effect: ColorRect 
@export var vhs_sound: AudioStream
@onready var audio_stream: AudioStreamPlayer2D


func _ready() -> void:
	Global.snail_win.connect(start_replay)
	Global.berry_win.connect(start_replay)
	Global.round_start.connect(clear_replay)
	determine_replayable_objects()
	rewind_effect.visible = false
	
	audio_stream = AudioStreamPlayer2D.new()
	add_child(audio_stream)
	
	#
#func setup_vhs_audio() -> void:
	#vhs_sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
	#
	#vhs_sound.loop_begin = int(0.30 * vhs_sound.mix_rate)
	#vhs_sound.loop_end = int(0.45 * vhs_sound.mix_rate)


func clear_replay() -> void:
	frames = []
	determine_replayable_objects()
	state = ReplayState.RECORDING
	
func determine_replayable_objects() -> void:
	for node in get_tree().get_nodes_in_group("Replayable"):
		if node is Node2D:
			replay_objects.append(node)

func record_frame() -> void:
	var frame: Dictionary = {}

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
		
	frames.append(frame)
		
	if frames.size() > MAX_FRAMES:
		frames.pop_front()

func start_replay(team: String) -> void:
	if state == ReplayState.RECORDING:
		
		await get_tree().create_timer(0.1).timeout
		
		if frames.is_empty():
			return
			
		for object in replay_objects:
			if is_instance_valid(object):
				object.process_mode = Node.PROCESS_MODE_DISABLED
				
		rewind_effect.visible = true
		replay_position = float(frames.size() - 1)
		Global.play_sound(audio_stream, vhs_sound, -12.0, 0.0, 0.0)
		state = ReplayState.REWINDING

func apply_frame(frame_index: int) -> void:
	if frames.is_empty():
		return

	frame_index = clampi(
		frame_index,
		0,
		frames.size() - 1
	)

	var frame := frames[frame_index]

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

func _physics_process(delta: float) -> void:
	match state:
		ReplayState.RECORDING:
			record_frame()

		ReplayState.REWINDING:
			replay_position -= REWIND_SPEED
			apply_frame(int(replay_position))

			if replay_position <= 0:
				replay_position = 0
				state = ReplayState.REPLAYING

		ReplayState.REPLAYING:
			rewind_effect.visible = false
			replay_position += 1.0
			apply_frame(int(replay_position))

			if replay_position >= frames.size() - 1:
				for object in replay_objects:
					if is_instance_valid(object):
						object.process_mode = Node.PROCESS_MODE_INHERIT
						
				Global.replay_finished.emit()
				state = ReplayState.FINISHED
