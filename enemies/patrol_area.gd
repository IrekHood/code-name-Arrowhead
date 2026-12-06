@tool
class_name PatrolArea
extends Node2D

@export var radius := 300.0:
	set(value):
		radius = value
		queue_redraw()

@export var debug_color := Color(1, 0.3, 0.3, 0.8):
	set(value):
		debug_color = value
		queue_redraw()

var _center: Vector2  # fixed in world space, set on game start


func _ready() -> void:
	_center = global_position
	# Detach from the parent's movement while playing
	if not Engine.is_editor_hint():
		top_level = true
		global_position = _center


func _draw() -> void:
	# Only show in editor (or remove this check to see it in game too)
	if not Engine.is_editor_hint():
		return
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, debug_color, 4.0)
	draw_circle(Vector2.ZERO, radius, Color(debug_color, 0.1))


func get_random_point() -> Vector2:
	# sqrt gives uniform distribution over the disc
	var angle := randf() * TAU
	var dist := sqrt(randf()) * radius
	return global_position + Vector2.from_angle(angle) * dist
