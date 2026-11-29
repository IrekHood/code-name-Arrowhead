class_name Enemy
extends CharacterBody2D

@onready var state_machine: StateMachine = $StateMachine
var player: Node2D

const MAX_HEALTH = 100

var desired_velocity = Vector2.ZERO

var knockbackable = true
var wheight = 1
var knockback_force: float
var knockback_dir: Vector2
@export var knockback_alpha = 0

var health = MAX_HEALTH:
	set(value):
		_check_health(value)
		health = value


func _ready() -> void:
	# gets reference to player and inicialises the state machine
	player = get_tree().get_first_node_in_group("Player")
	state_machine.init(self)

func hit(damage, instagator, strenght=100):
	if $InvincibilityTimer.is_stopped():
		$InvincibilityTimer.start()
		$HitPlayer.play("flash_animation")
		health -= damage
		
		if knockbackable:
			knockback_dir = instagator.global_position.direction_to(global_position)
			apply_knockback(strenght)

func apply_knockback(force):
	$KnockbackPlayer.play("knockback_track")
	knockback_force = force/wheight

func apply_movement(_delta: float):
	
	velocity = desired_velocity
	
	velocity += (knockback_force * knockback_alpha) * knockback_dir
	
	move_and_slide()

func _check_health(hp):
	if hp <= 0:
		queue_free()

func _on_contact_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.hit()
