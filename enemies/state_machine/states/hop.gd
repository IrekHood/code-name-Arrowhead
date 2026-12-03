@tool
class_name hop

extends State

@export var telegraph_time := 0.2     # stand still before the hop
@export var hop_time := 0.3
@export var hop_speed := 700.0
@export var next_state: StringName = &"idle"

var tween: Tween
var nav: NavigationAgent2D
var hop_dir := Vector2.ZERO

@export var min_speed := 40.0   # must be > 0

var hop_ended := false

func enter() -> void:
	hop_ended = false
	nav = actor.get_node_or_null("%NavigationAgent2D") as NavigationAgent2D
	actor.desired_velocity = Vector2.ZERO

	tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)

	tween.tween_interval(telegraph_time)
	tween.tween_callback(_lock_direction)
	tween.tween_method(_hop, hop_speed, 0.0, hop_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# no steps after the hop: _finish_hop() handles landing and recovery

func _hop(speed: float) -> void:
	print(speed)
	if hop_ended:
		return
	if speed <= min_speed:
		actor.desired_velocity = Vector2.ZERO
		_finish_hop.call_deferred()
		return
	actor.desired_velocity = hop_dir * speed

func _finish_hop() -> void:
	if hop_ended:
		return
	hop_ended = true
	if tween:
		tween.kill()
	actor.desired_velocity = Vector2.ZERO
	
	transitioned.emit(next_state)

func exit() -> void:
	if tween:
		tween.kill()
	actor.desired_velocity = Vector2.ZERO

func _lock_direction() -> void:
	hop_dir = Vector2.ZERO
	if nav and not nav.is_navigation_finished():
		hop_dir = actor.global_position.direction_to(nav.get_next_path_position())

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if owner and owner.get_node_or_null("%NavigationAgent2D") == null:
		warnings.append("Enemy needs a NavigationAgent2D named 'NavigationAgent2D' (Access as Unique Name).")
	if next_state.is_empty():
		warnings.append("next_state is not set.")
	return warnings

	
