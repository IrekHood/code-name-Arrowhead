@tool

class_name waitforduration
extends State

@export var length := 1.0
@export var next_state: StringName = &"totalidle"

var time_left := 0.0

func enter() -> void:
	print("jej")
	time_left = length
	actor.desired_velocity = Vector2.ZERO

func physics_update(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		transitioned.emit(next_state)
