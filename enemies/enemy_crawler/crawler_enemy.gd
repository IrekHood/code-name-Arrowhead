extends Enemy

var target: CharacterBody2D

func _on_sensing_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		$NavigationAgent2D.target_position = body.global_position
		$StateMachine.change_state.call_deferred(&"Following")
		target = body

func _on_sensing_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		target = null
