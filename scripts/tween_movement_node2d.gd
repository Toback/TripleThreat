extends CanvasLayer

var this_offset: Vector2 = Vector2.ZERO
var platform_tween: Tween

## Empty animated sprite so it can be a replayable object
@export var animated_sprite : AnimatedSprite2D
@export var background_music: AudioStream

func _ready() -> void:
	this_offset = offset
	
func _process(delta: float) -> void:
	offset = this_offset
	
func tween_position(target_position: Vector2, duration: float) -> Tween:
	if platform_tween and platform_tween.is_running():
		platform_tween.kill()

	platform_tween = create_tween()

	platform_tween.set_trans(Tween.TRANS_QUINT)
	platform_tween.set_ease(Tween.EASE_IN_OUT)

	platform_tween.tween_property(self, "this_offset", this_offset + target_position, duration)
	
	return platform_tween
