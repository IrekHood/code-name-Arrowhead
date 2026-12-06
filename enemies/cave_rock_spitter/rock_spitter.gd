class_name RockSplitter
extends Enemy


var shoot_distance := 1000
@onready var bullets = $Bullets.get_children()

func _enemy_process(_delta: float) -> void:
	if target:
		var dir = Vector2(target.global_position - global_position).normalized()
		$ShootLine.target_position = dir * shoot_distance
		
		if $ShootLine.get_collider() and $StateMachine.current_state.name == "Following":
			if $ShootLine.get_collider().is_in_group("Player"):
				$StateMachine.change_state.call_deferred(&"WaitForDuration")
		
func shoot():
	var dir = Vector2(player.global_position - global_position).normalized()
	for bullet:RockProjectile in bullets:
		if not bullet.active:
			bullet.dir = dir
			bullet.global_position = global_position
			bullet.active = true
			break
	
