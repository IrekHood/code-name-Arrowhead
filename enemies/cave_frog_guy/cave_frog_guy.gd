class_name FrogGuy

extends Enemy

var target: CharacterBody2D
@export var landing_knockback_strenght = 300

func _on_sensing_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		$NavigationAgent2D.target_position = body.global_position
		$StateMachine.change_state.call_deferred(&"jumpAt")
		target = body


func hit(dmg, instagator, strenght=200):
	apply_damage_and_knockback(dmg, instagator, strenght)
	
	if not target and $StateMachine.current_state.name != "jumpAt":
		$NavigationAgent2D.target_position = player.global_position
		$StateMachine.change_state.call_deferred(&"jumpAt")
		target = player		


func landing():
	for body in $landShockwaveArea.get_overlapping_bodies():
		if body.is_in_group("Player"):
			body.hit(damage, self, landing_knockback_strenght)
	
	$NavigationAgent2D.target_position = player.global_position
	
