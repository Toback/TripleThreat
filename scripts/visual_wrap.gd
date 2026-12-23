#extends ColorRect
#
#@export var scroll_speed: float
#@export var scroll_direction: Vector2
#@export var initial_offset: Vector2
#
#var scroll_offset: Vector2 = Vector2.ZERO
#
#func _ready()->void:
	#scroll_offset = initial_offset
#
#func _process(delta: float) -> void:
	#scroll_offset += scroll_direction.normalized() * scroll_speed * delta
#
	#scroll_offset.x = fposmod(scroll_offset.x, 1.0)
	#scroll_offset.y = fposmod(scroll_offset.y, 1.0)
#
	#material.set_shader_parameter("offset_x", -scroll_offset.x)
	#material.set_shader_parameter("offset_y", scroll_offset.y)


class_name ScreenScrollEffect extends ColorRect

enum ScrollMode {
	STOPPED,
	CONTINUOUS,
	TIMED
}

@export var scroll_mode: ScrollMode = ScrollMode.STOPPED
@export var scroll_speed: float = 0.1
@export var scroll_direction: Vector2 = Vector2(1.0, 1.0)
@export var initial_offset: Vector2 = Vector2.ZERO

var scroll_offset: Vector2 = Vector2.ZERO
var scroll_tween: Tween


func _ready() -> void:
	scroll_offset = initial_offset
	_update_shader()


func _process(delta: float) -> void:
	if scroll_mode == ScrollMode.CONTINUOUS:
		scroll_offset += scroll_direction.normalized() * scroll_speed * delta
		_update_shader()


func scroll_continuous(
	direction: Vector2,
	speed: float
) -> void:
	_stop_tween()

	scroll_direction = direction
	scroll_speed = speed
	scroll_mode = ScrollMode.CONTINUOUS


func scroll_timed(
	amount: Vector2,
	duration: float
) -> void:
	_stop_tween()

	scroll_mode = ScrollMode.TIMED

	var target_offset: Vector2 = scroll_offset + amount

	scroll_tween = create_tween()
	scroll_tween.set_trans(Tween.TRANS_QUINT)
	scroll_tween.set_ease(Tween.EASE_IN_OUT)

	scroll_tween.tween_method(
		_set_scroll_offset,
		scroll_offset,
		target_offset,
		duration
	)

	scroll_tween.finished.connect(
		func(): scroll_mode = ScrollMode.STOPPED
	)


func stop_scrolling() -> void:
	_stop_tween()
	scroll_mode = ScrollMode.STOPPED


func _stop_tween() -> void:
	if scroll_tween and scroll_tween.is_running():
		scroll_tween.kill()


func _set_scroll_offset(value: Vector2) -> void:
	scroll_offset = value
	_update_shader()


func _update_shader() -> void:
	material.set_shader_parameter(
		"offset_x",
		-fposmod(scroll_offset.x, 1.0)
	)

	material.set_shader_parameter(
		"offset_y",
		fposmod(scroll_offset.y, 1.0)
	)
