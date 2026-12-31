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
	
func tween_alpha(this_visibile: bool)->Tween:
	if this_visibile:
		$"../WrapArrowExplanation/CenterContainer/SubViewportContainer/SubViewport/HBoxContainer/Label".modulate = Color(1.0, 1.0, 1.0, 0.0)
		var tween_darken_text = create_tween()
		tween_darken_text.set_trans(Tween.TRANS_SINE)
		tween_darken_text.set_ease(Tween.EASE_IN_OUT)
		tween_darken_text.tween_property($"../WrapArrowExplanation/CenterContainer/SubViewportContainer/SubViewport/HBoxContainer/Label", "modulate:a", 1, 2.0)
		
		$"../WrapArrowExplanation/CenterContainer/SubViewportContainer/SubViewport/HBoxContainer/Label2".modulate = Color(1.0, 1.0, 1.0, 0.0)
		var tween_darken_text_2 = create_tween()
		tween_darken_text_2.set_trans(Tween.TRANS_SINE)
		tween_darken_text_2.set_ease(Tween.EASE_IN_OUT)
		tween_darken_text_2.tween_property($"../WrapArrowExplanation/CenterContainer/SubViewportContainer/SubViewport/HBoxContainer/Label2", "modulate:a", 1, 2.0)
		return tween_darken_text
	else:
		print("making invisible")
		$FadeToBlackColorRect.color = Color.BLACK
		$FadeToBlackColorRect.modulate = Color(1.0, 1.0, 1.0, 1.0)
		var tween_darken = create_tween()
		tween_darken.set_trans(Tween.TRANS_SINE)
		tween_darken.set_ease(Tween.EASE_IN_OUT)
		tween_darken.tween_property($FadeToBlackColorRect, "modulate:a", 0, 2.0)
		
		var tween_darken_text = create_tween()
		tween_darken_text.set_trans(Tween.TRANS_SINE)
		tween_darken_text.set_ease(Tween.EASE_IN_OUT)
		tween_darken_text.tween_property($CenterContainer/SubViewportContainer/SubViewport/ForwardsCenterContainer/Label, "modulate:a", 0, 2.0)
		
		var tween_darken_text_2 = create_tween()
		tween_darken_text_2.set_trans(Tween.TRANS_SINE)
		tween_darken_text_2.set_ease(Tween.EASE_IN_OUT)
		tween_darken_text_2.tween_property($CenterContainer/SubViewportContainer/SubViewport/ForwardsCenterContainer/Label2, "modulate:a", 0, 2.0)
		return tween_darken
