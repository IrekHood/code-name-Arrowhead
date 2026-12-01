class_name Crawler

extends Enemy

var target: CharacterBody2D

func _on_sensing_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		$NavigationAgent2D.target_position = body.global_position
		$StateMachine.change_state.call_deferred(&"Following")
		target = body


func hit(dmg, instagator, strenght=100):
	apply_damage_and_knockback(dmg, instagator, strenght)
	
	if not target and $StateMachine.current_state.name != "Following":
		$NavigationAgent2D.target_position = player.global_position
		$StateMachine.change_state.call_deferred(&"Following")
		target = player		
