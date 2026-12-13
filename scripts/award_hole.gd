class_name AwardHole extends Area2D
var team: String
var total_berries: int
var scored_berries: int = 0

@onready var unfilled: Sprite2D = $UnfilledSlot
@onready var filled: Sprite2D = $FilledSlot
@export var fill_sound: AudioStream


## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#Global.score_berry.connect(_process_score_berry)
	#total_berries = get_child_count()
	#if is_in_group("Blue"):
		#team = "Blue"
	#elif is_in_group("Gold"):
		#team = "Gold" 
	#print(team + " " + str(total_berries))
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process_score_berry(scoring_team):
	#if scoring_team == team:
		#scored_berries += 1
		#if total_berries == scored_berries:
			#Global.berry_win.emit(team)



var audio_stream: AudioStreamPlayer2D

func _ready() -> void:
	filled.visible = false
	unfilled.visible = true
	if is_in_group("Blue"):
		team = "Blue"
	elif is_in_group("Gold"):
		team = "Gold"
	audio_stream = AudioStreamPlayer2D.new()
	add_child(audio_stream)

func _on_body_entered(_body: Node2D) -> void:
	if _body.is_in_group("Player") and _body.is_in_group(team) and unfilled.visible:
		if _body.has_berry:
			filled.visible = true
			unfilled.visible = false
			_body.has_berry = false
			_body.award.visible = false
			_body.award.active = false
			_body.award = null
			Global.play_sound(audio_stream, fill_sound, -40.0)
			Global.score_berry.emit(team)
				
