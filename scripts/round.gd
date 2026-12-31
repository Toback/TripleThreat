class_name Round extends Node2D

var platform_position: Vector2 = Vector2.ZERO
var platform_tween: Tween

## Empty animated sprite so it can be a replayable object
@export var zoom_amount : Vector2
@export var animated_sprite : AnimatedSprite2D
@export var background_music: AudioStream
@export var wrap_bounds: ReferenceRect

func _process(delta: float) -> void:
	global_position = platform_position
	
func tween_platform_position(target_position: Vector2, duration: float) -> Tween:
	if platform_tween and platform_tween.is_running():
		platform_tween.kill()

	platform_tween = create_tween()

	platform_tween.set_trans(Tween.TRANS_QUINT)
	platform_tween.set_ease(Tween.EASE_IN_OUT)

	platform_tween.tween_property(self, "platform_position", target_position, duration)
	
	return platform_tween
