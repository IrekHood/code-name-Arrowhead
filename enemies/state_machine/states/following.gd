@tool
class_name following
extends State


@export var speed = 200
@export var attack_radius = 400
@export var attack_type = "launchattack"

var nav: NavigationAgent2D

func enter() -> void:
	nav = actor.get_node_or_null("%NavigationAgent2D") as NavigationAgent2D
	if nav == null:
		push_warning("%s needs a NavigationAgent2D on the enemy" % name)
		
func exit() -> void:
	actor.velocity = Vector2.ZERO
func update(_delta: float) -> void: pass

func physics_update(delta: float) -> void:
	if Vector2(actor.player.global_position - actor.global_position).length() <= attack_radius:
		transitioned.emit(attack_type)
	elif actor.target:
		nav.target_position = actor.target.global_position
		var direction = Vector2(nav.get_next_path_position() - actor.global_position).normalized()
		actor.desired_velocity = direction * speed
		actor.apply_movement(delta)
		
	elif nav.is_navigation_finished():
		transitioned.emit("totalidle")
	else:
		var direction = Vector2(nav.get_next_path_position() - actor.global_position).normalized()
		actor.desired_velocity = direction * speed
		actor.apply_movement(delta)
			


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if owner == null:
		return warnings  # not saved into a scene yet
	var area := owner.get_node_or_null("%SensingArea") as Area2D
	if area == null:
		warnings.append("Enemy needs an Area2D named 'SensingArea' (set 'Access as Unique Name').")
	elif area.get_children().filter(func(c): return c is CollisionShape2D).is_empty():
		warnings.append("SensingArea has no CollisionShape2D.")
	return warnings
