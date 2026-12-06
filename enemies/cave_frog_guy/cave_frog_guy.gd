class_name FrogGuy

extends Enemy

@export var landing_knockback_strenght = 300

func landing():
	for body in $landShockwaveArea.get_overlapping_bodies():
		if body.is_in_group("Player"):
			body.hit(damage, self, landing_knockback_strenght)
	
	$NavigationAgent2D.target_position = player.global_position
	
