@tool
class_name launchattack
extends State

@export var telegraph_time := 0.05  # stand still
@export var backup_time := 0.30
@export var backup_speed := 500.0
@export var pause_time := 0.1        # short hold before the launch
@export var launch_time := 0.5
@export var launch_speed := 2200.0
@export var recover_time := 0.4      # stand still after the launch

var tween: Tween
var launch_dir := Vector2.ZERO

func enter() -> void:
	actor.desired_velocity = Vector2.ZERO

	tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)

	# 1. stop
	tween.tween_interval(telegraph_time)
	# 2. back up, slowing down
	tween.tween_method(_backup, backup_speed, 0.0, backup_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(pause_time)
	# 3. lock the aim, then launch, slowing down
	tween.tween_callback(_lock_aim)
	tween.tween_method(_launch, launch_speed, 0.0, launch_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# 4. recover, then hand control back
	tween.tween_callback(func(): actor.desired_velocity = Vector2.ZERO)
	tween.tween_interval(recover_time)
	tween.tween_callback(func(): transitioned.emit(&"following"))

func exit() -> void:
	if tween:
		tween.kill()
	actor.desired_velocity = Vector2.ZERO

func _backup(speed: float) -> void:
	var away := (actor.global_position - actor.player.global_position).normalized()
	actor.desired_velocity = away * speed

func _lock_aim() -> void:
	launch_dir = (actor.player.global_position - actor.global_position).normalized()

func _launch(speed: float) -> void:
	actor.desired_velocity = launch_dir * speed
	
func physics_update(_delta: float) -> void:
	if actor.is_on_wall():
		tween.kill()
		transitioned.emit(&"follow")
