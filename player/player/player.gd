class_name Player
extends CharacterBody2D

signal health_changed(current: int)

const ACCELERATION = 6500.0
const DECELERATION = 4000
const DASH_SPEED = 2000.0
const DASH_DURATION = 0.25
const DASH_COOLDOWN = 0.6
var MAX_SPEED =  1000

var max_health = 4
var health = max_health:
	set(value):
		_check_health(value)
		health = clamp(health, 0, max_health)
		health = value
		health_changed.emit(health)

var knockbackable = true
var wheight = 0.4
var knockback_force: float
var knockback_dir: Vector2
var knockback_alpha = 0

# dash
var is_dashing = false
var dash_dir := Vector2.ZERO
var dash_time_left := 0.0
var dash_cooldown_left := 0.0

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle arrow UI"):
		Events.toggle_arrow_ui.emit()

func _physics_process(delta: float) -> void:
	dash_cooldown_left = max(dash_cooldown_left - delta, 0.0)
	
	if Input.is_action_just_pressed("dash"):
		_start_dash()
	
	if is_dashing:
		_process_dash(delta)
	else:
		# movement

		_calc_input_velocity(delta)
		velocity += (knockback_force * knockback_alpha) * knockback_dir
	
	# other input
	_bow_input_handeling()

	move_and_slide()

func _start_dash() -> void:
	if is_dashing or dash_cooldown_left > 0.0:
		return
	var dir = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN").normalized()
	if dir.is_zero_approx():
		return
	is_dashing = true
	dash_dir = dir
	dash_time_left = DASH_DURATION
	dash_cooldown_left = DASH_COOLDOWN

func _process_dash(delta: float) -> void:
	velocity = dash_dir * DASH_SPEED
	dash_time_left -= delta
	if dash_time_left <= 0.0:
		_end_dash()

func _end_dash() -> void:
	is_dashing = false
	# keep some momentum, but not full dash speed
	velocity = dash_dir * MAX_SPEED

func _bow_input_handeling():
	$bow.look_at(get_global_mouse_position())
	
	if Input.is_action_just_pressed("shoot"):
		$bow/Bow.start_draw()
	
	if Input.is_action_just_released("shoot"):
		$bow/Bow.end_draw()

func _calc_input_velocity(delta: float):
	var direction = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN").normalized()
	if $KnockbackPlayer.is_playing(): # dont move if knockback
		direction = Vector2.ZERO
	if direction.is_zero_approx():
		velocity = velocity.move_toward(Vector2(), DECELERATION * delta)
	else:
		velocity = velocity.move_toward(direction * MAX_SPEED, ACCELERATION * delta)

func _on_bow_spawn_arrow(arrow_to_spawn: Area2D, arrow_id) -> void:
	var container = get_parent().get_node("LevelHolder")
	container.add_child(arrow_to_spawn)
	arrow_to_spawn.global_position = $bow/Bow.global_position
	arrow_to_spawn.global_rotation = $bow/Bow.global_rotation
	
	arrow_to_spawn.assing_arrow(arrow_id)

func _check_health(hp):
	if hp <= 0:
		queue_free()

func apply_knockback(force):
	velocity = Vector2.ZERO
	$KnockbackPlayer.play("knockback_track")
	knockback_force = force/wheight

func hit(damage, instagator, strenght=200):
	if $InvincibilityTimer.is_stopped():
		$InvincibilityTimer.start()
		health -= damage
		
		if is_dashing:
			is_dashing = false  # cancel dash; knockback below takes over
		
		if knockbackable:
			knockback_dir = instagator.global_position.direction_to(global_position)
			apply_knockback(strenght)
