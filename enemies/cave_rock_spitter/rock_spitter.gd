class_name RockSplitter
extends Enemy

var target: CharacterBody2D

var shoot_distance := 1000
@onready var bullets = $Bullets.get_children()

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

func _physics_process(_delta: float) -> void:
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
	
