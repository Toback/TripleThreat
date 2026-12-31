extends Light2D

var wrap_bounds: ReferenceRect
var current_wrap_bounds: ReferenceRect
@export var light_name: String

func _update_wrap_bounds():
	current_wrap_bounds = wrap_bounds
	if light_name.contains("LEFT"):
		position.x = -wrap_bounds.size.x
	if light_name.contains("RIGHT"):
		position.x = wrap_bounds.size.x
	if light_name.contains("UP"):
		position.y = -wrap_bounds.size.y
	if light_name.contains("DOWN"):
		position.y = wrap_bounds.size.y

func _ready()->void:
	visible = true
	_update_wrap_bounds()
		
func _process(delta: float) -> void:
	if current_wrap_bounds != wrap_bounds:
		_update_wrap_bounds()
