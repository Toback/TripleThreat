class_name WrapRenderer extends Node2D

var starting_scale: Vector2
var flipped: bool
var wrap_bounds : ReferenceRect
@export var sprite: AnimatedSprite2D

func _ready()->void:
	starting_scale = sprite.scale
	
func _process(_delta: float) -> void:
	queue_redraw()

#func _draw() -> void:
	#if wrap_bounds:
		#var texture: Texture2D = sprite.sprite_frames.get_frame_texture(
			#sprite.animation,
			#sprite.frame
		#)
		#
		## Get facing direction on anim correct	
		#scale.x = starting_scale.x * (-1.0 if sprite.flip_h else 1.0)
		#
		#var offset: Vector2 = -texture.get_size() / 2
		#offset += sprite.offset + sprite.position
#
#
		## Horizontal ghosts
		#draw_texture(texture, offset + Vector2(wrap_bounds.size.x, 0), sprite.self_modulate)
		#draw_texture(texture, offset + Vector2(-wrap_bounds.size.x, 0), sprite.self_modulate)
		#
		## Vertical ghosts
		#draw_texture(texture, offset + Vector2(0, wrap_bounds.size.y), sprite.self_modulate)
		#draw_texture(texture, offset + Vector2(0, -wrap_bounds.size.y), sprite.self_modulate)
		#
		## Diagonal Ghosts
		#draw_texture(texture, offset + Vector2(wrap_bounds.size.x, wrap_bounds.size.y), sprite.self_modulate)
		#draw_texture(texture, offset + Vector2(-wrap_bounds.size.x, wrap_bounds.size.y), sprite.self_modulate)
		#draw_texture(texture, offset + Vector2(wrap_bounds.size.x, -wrap_bounds.size.y), sprite.self_modulate)
		#draw_texture(texture, offset + Vector2(-wrap_bounds.size.x, -wrap_bounds.size.y), sprite.self_modulate)

func _draw() -> void:
	if not wrap_bounds:
		return

	var texture: Texture2D = sprite.sprite_frames.get_frame_texture(
		sprite.animation,
		sprite.frame
	)

	var texture_size := texture.get_size()

	var offset := -texture_size / 2.0
	offset += sprite.offset + sprite.position

	# Match the AnimatedSprite2D's horizontal flip
	var flip_scale := Vector2(
		-1.0 if sprite.flip_h else 1.0,
		1.0
	)

	var positions := [
		Vector2(wrap_bounds.size.x, 0),
		Vector2(-wrap_bounds.size.x, 0),
		Vector2(0, wrap_bounds.size.y),
		Vector2(0, -wrap_bounds.size.y),
		Vector2(wrap_bounds.size.x, wrap_bounds.size.y),
		Vector2(-wrap_bounds.size.x, wrap_bounds.size.y),
		Vector2(wrap_bounds.size.x, -wrap_bounds.size.y),
		Vector2(-wrap_bounds.size.x, -wrap_bounds.size.y)
	]

	for ghost_position in positions:
		var center = sprite.position + sprite.offset + ghost_position

		draw_set_transform(center, 0.0, flip_scale)

		draw_texture(
			texture,
			-texture_size / 2.0,
			sprite.self_modulate
		)

	# Reset the drawing transform
	draw_set_transform(Vector2.ZERO)
