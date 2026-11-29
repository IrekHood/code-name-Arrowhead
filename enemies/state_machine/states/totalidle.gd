@tool
class_name totalidle
extends State

func enter() -> void:
	actor.velocity = Vector2.ZERO
	
func physics_update(_delta: float) -> void: 
	actor.desired_velocity = Vector2.ZERO
