extends ColorRect

@export var scroll_speed: float
@export var scroll_direction: Vector2
@export var initial_offset: Vector2

var scroll_offset: Vector2 = Vector2.ZERO

func _ready()->void:
	scroll_offset = initial_offset

func _process(delta: float) -> void:
	scroll_offset += scroll_direction.normalized() * scroll_speed * delta

	scroll_offset.x = fposmod(scroll_offset.x, 1.0)
	scroll_offset.y = fposmod(scroll_offset.y, 1.0)

	material.set_shader_parameter("offset_x", -scroll_offset.x)
	material.set_shader_parameter("offset_y", scroll_offset.y)
