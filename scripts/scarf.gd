extends Node2D

@export var neck: Marker2D

@export var segment_count: int = 16
@export var segment_length: float = 1.0
@export var pixel_size: float = 2.0

@export var gravity: Vector2 = Vector2(0, 0.45)
@export var wind: Vector2 = Vector2(0.0, 0)

@export var damping: float = 0.3
@export var constraint_iterations: int = 5

@export var scarf_width: float = 0.5

@export var dash_color: Color = Color.GOLD
@export var no_dash_color: Color = Color.GRAY

@export var dash_state: DashState

#var has_dash: bool = false

var points: Array[Vector2] = []
var previous_points: Array[Vector2] = []


func _ready() -> void:
	top_level = true

	var origin := neck.global_position

	for i in range(segment_count):
		var point := origin + Vector2(-i * segment_length, 0)

		points.append(point)
		previous_points.append(point)


func _physics_process(delta: float) -> void:
	simulate()
	queue_redraw()


func simulate() -> void:
	var anchor := neck.global_position

	# Verlet integration
	for i in range(1, points.size()):
		var current := points[i]
		var velocity := (current - previous_points[i]) * damping

		previous_points[i] = current

		points[i] += velocity + gravity + wind

	# Keep scarf attached to neck
	points[0] = anchor

	# Maintain segment lengths
	for iteration in range(constraint_iterations):
		points[0] = anchor

		for i in range(1, points.size()):
			var difference := points[i] - points[i - 1]
			var distance := difference.length()

			if distance == 0:
				continue

			var direction := difference / distance

			points[i] = points[i - 1] + direction * segment_length


func _draw() -> void:
	var color := dash_color if dash_state.can_dash else no_dash_color

	for i in range(1, points.size()):
		var start := (points[i - 1] / pixel_size).round() * pixel_size
		var end := (points[i] / pixel_size).round() * pixel_size

		draw_line(
			start,
			end,
			color,
			pixel_size,
			false
		)
