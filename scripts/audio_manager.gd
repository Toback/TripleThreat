extends Node

var audio_players: Array[AudioStreamPlayer2D] = []
var reserved_players: Array[AudioStreamPlayer2D] = []
var background_audio_players: Array[AudioStreamPlayer2D] = []

var next_loop_id: int = 0
var loop_ids: Dictionary = {}
var replay_loop_players: Dictionary = {}
var replay_audio_players: Array[AudioStreamPlayer2D] = []
var replay_manager: ReplayManager = null

enum Bus {
	MASTER,
	REVERB
}
const BUS_NAMES: Array[String] = [
	"Master",
	"Reverb"
]

func _ready() -> void:
	Global.round_start.connect(clear_replay_audio)
	Global.set_over.connect(stop_all_sounds)

func register_replay_manager(manager: ReplayManager) -> void:
	replay_manager = manager

func unregister_replay_manager(manager: ReplayManager) -> void:
	if replay_manager == manager:
		replay_manager = null
		
func _record_audio_event(event: Dictionary) -> void:
	if is_instance_valid(replay_manager):
		replay_manager.record_audio_event(event)

func play_sound(
	sound: AudioStream,
	volume_db: float = 0.0,
	random_offset: float = 0.0,
	offset: float = 0.0,
	bus: Bus = Bus.MASTER,
	record_for_replay: bool = true
) -> void:
	var player := _get_available_player()
	var pitch := randf_range(
		1.0 + offset - random_offset,
		1.0 + offset + random_offset
	)

	player.stream = sound
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.bus = BUS_NAMES[bus]
	player.play()
	
	if record_for_replay:
		_record_audio_event({
			"type": "play",
			"stream": sound,
			"volume_db": volume_db,
			"pitch_scale": pitch,
			"bus": bus
		})


func play_loop(
	sound: AudioStream,
	volume_db: float = 0.0,
	random_offset: float = 0.0,
	offset: float = 0.0,
	bus: Bus = Bus.MASTER,
	record_for_replay: bool = true
) -> AudioStreamPlayer2D:
	var player := _get_available_player()
	reserved_players.append(player)
	
	var pitch: float = randf_range(
		1.0 + offset - random_offset,
		1.0 + offset + random_offset
	)

	player.stream = sound
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.bus = BUS_NAMES[bus]
	player.play()
	
	next_loop_id += 1
	var loop_id := next_loop_id
	
	loop_ids[player] = loop_id
	
	if record_for_replay:
		_record_audio_event({
			"type": "loop_start",
			"loop_id": loop_id,
			"stream": sound,
			"volume_db": volume_db,
			"pitch_scale": pitch,
			"bus": bus
		})
	
	return player
	
func play_background(
	sound: AudioStream,
	volume_db: float = 0.0,
	bus: Bus = Bus.MASTER,
) -> void:
	var player := _get_background_player()
	
	player.stream = sound
	player.volume_db = volume_db
	player.bus = BUS_NAMES[bus]
	player.play()


func stop_loop(player: AudioStreamPlayer2D) -> void:
	if player == null:
		return
		
	if loop_ids.has(player):
		_record_audio_event({
			"type": "loop_stop",
			"loop_id": loop_ids[player]
		})
		
		loop_ids.erase(player)
		
	player.stop()
	reserved_players.erase(player)


func pause_loop(player: AudioStreamPlayer2D) -> void:
	if player != null:
		player.stream_paused = true
		if loop_ids.has(player):
			_record_audio_event({
				"type": "loop_pause",
				"loop_id": loop_ids[player]
			})


func resume_loop(player: AudioStreamPlayer2D) -> void:
	if player != null:
		player.stream_paused = false
		if loop_ids.has(player):
			_record_audio_event({
				"type": "loop_resume",
				"loop_id": loop_ids[player]
			})

func play_replay_event(event: Dictionary) -> void:
	var volume_control: float
	if replay_manager.state == replay_manager.ReplayState.FINISHED:
		volume_control = 12
	else:
		volume_control = 0

	match event["type"]:
		"play":
			var player := AudioStreamPlayer2D.new()
			add_child(player)
			
			player.stream = event["stream"]
			player.volume_db = event["volume_db"] - volume_control
			player.pitch_scale = event["pitch_scale"]
			player.bus = BUS_NAMES[event["bus"]]
			
			player.play()
			
			replay_audio_players.append(player)
			
			player.finished.connect(
				func() -> void:
					replay_audio_players.erase(player)
					player.queue_free()
			)
			
		"loop_start":
			var player := AudioStreamPlayer2D.new()
			add_child(player)
			
			player.stream = event["stream"]
			player.volume_db = event["volume_db"] - volume_control
			player.pitch_scale = event["pitch_scale"]
			player.bus = BUS_NAMES[event["bus"]]
			
			player.play()
			
			replay_loop_players[event["loop_id"]] = player
			
		"loop_stop":
			var loop_id: int = event["loop_id"]
			
			if replay_loop_players.has(loop_id):
				var player: AudioStreamPlayer2D = replay_loop_players[loop_id]
				
				player.stop()
				player.queue_free()
				
				replay_loop_players.erase(loop_id)
				
		"loop_pause":
			var loop_id: int = event["loop_id"]
			
			if replay_loop_players.has(loop_id):
				replay_loop_players[loop_id].stream_paused = true
				
		"loop_resume":
			var loop_id: int = event["loop_id"]
			
			if replay_loop_players.has(loop_id):
				replay_loop_players[loop_id].stream_paused = false
				
func _get_available_player() -> AudioStreamPlayer2D:
	for player in audio_players:
		if not player.playing and not reserved_players.has(player):
			return player

	var player := AudioStreamPlayer2D.new()
	add_child(player)
	audio_players.append(player)

	return player
	
func _get_background_player() -> AudioStreamPlayer2D:
	var player := AudioStreamPlayer2D.new()
	add_child(player)
	background_audio_players.append(player)

	return player
	
func stop_all_non_background_sounds() -> void:
	for player in reserved_players:
		stop_loop(player)
	
	for player in audio_players:
		if player != null:
			player.stop()
			
func stop_all_sounds(_team: String) -> void:
	stop_all_non_background_sounds()
	for player in background_audio_players:
		if player != null:
			player.stop()

func clear_replay_audio() -> void:
	for player in replay_audio_players:
		if is_instance_valid(player):
			player.stop()
			player.queue_free()
			
	replay_audio_players.clear()
	
	for player: AudioStreamPlayer2D in replay_loop_players.values():
		if is_instance_valid(player):
			player.stop()
			player.queue_free()
			
	replay_loop_players.clear()
	
