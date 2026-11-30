class_name Player
extends CharacterBody2D

signal health_changed(current: int)

const ACCELERATION = 6500.0
const DECELERATION = 4000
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

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle arrow UI"):
		Events.toggle_arrow_ui.emit()

func _physics_process(delta: float) -> void:
	# movement
	_calc_input_velocity(delta)
	velocity += (knockback_force * knockback_alpha) * knockback_dir
	
	# other input
	_bow_input_handeling()

	move_and_slide()
	
func _bow_input_handeling():
	$bow.look_at(get_global_mouse_position())
	
	if Input.is_action_just_pressed("shoot"):
		$bow/Bow.start_draw()
	
	if Input.is_action_just_released("shoot"):
		$bow/Bow.end_draw()

func _calc_input_velocity(delta: float):
	var direction = Input.get_vector("LEFT", "RIGHT", "UP", "DOWN")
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
	$KnockbackPlayer.play("knockback_track")
	knockback_force = force/wheight


func hit(damage, instagator, strenght=100):
	if $InvincibilityTimer.is_stopped():
		$InvincibilityTimer.start()
		health -= damage
		
		if knockbackable:
			knockback_dir = instagator.global_position.direction_to(global_position)
			apply_knockback(strenght)
