extends Node

var audio_players: Array[AudioStreamPlayer2D] = []
var reserved_players: Array[AudioStreamPlayer2D] = []
enum Bus {
	MASTER,
	REVERB
}
const BUS_NAMES: Array[String] = [
	"Master",
	"Reverb"
]


func play_sound(
	sound: AudioStream,
	volume_db: float = 0.0,
	random_offset: float = 0.0,
	offset: float = 0.0,
	bus: Bus = Bus.MASTER
) -> void:

	var player := _get_available_player()

	player.stream = sound
	player.volume_db = volume_db
	player.pitch_scale = randf_range(
		1.0 + offset - random_offset,
		1.0 + offset + random_offset
	)
	player.bus = BUS_NAMES[bus]
	player.play()


func play_loop(
	sound: AudioStream,
	volume_db: float = 0.0,
	random_offset: float = 0.0,
	offset: float = 0.0,
	bus: Bus = Bus.MASTER
) -> AudioStreamPlayer2D:

	var player := _get_available_player()

	reserved_players.append(player)

	player.stream = sound
	player.volume_db = volume_db
	player.pitch_scale = randf_range(
		1.0 + offset - random_offset,
		1.0 + offset + random_offset
	)
	player.bus = BUS_NAMES[bus]
	player.play()
	return player


func stop_loop(player: AudioStreamPlayer2D) -> void:
	if player == null:
		return

	player.stop()
	reserved_players.erase(player)


func pause_loop(player: AudioStreamPlayer2D) -> void:
	if player != null:
		player.stream_paused = true


func resume_loop(player: AudioStreamPlayer2D) -> void:
	if player != null:
		player.stream_paused = false


func _get_available_player() -> AudioStreamPlayer2D:
	for player in audio_players:
		if not player.playing and not reserved_players.has(player):
			return player

	var player := AudioStreamPlayer2D.new()
	add_child(player)
	audio_players.append(player)

	return player
	
func stop_all_sounds() -> void:
	for player in reserved_players:
		stop_loop(player)
	
	for player in audio_players:
		if player != null:
			player.stop()
