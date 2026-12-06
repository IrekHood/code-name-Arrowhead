class_name Enemy
extends CharacterBody2D

@onready var state_machine: StateMachine = $StateMachine
var player: Node2D

@export var MAX_HEALTH = 50
const SEPARATION_FORCE = 500.0

@export var damage = 1

var desired_velocity = Vector2.ZERO

var knockbackable = true
var wheight = 0.7
var knockback_force: float
var knockback_dir: Vector2
var knockback_alpha = 0
@export var knockback_strenght = 200

@onready var health = MAX_HEALTH:
	set(value):
		_check_health(value)
		health = value

@onready var patrol_area:PatrolArea = 	find_child("PatrolArea")  # might be null

var target: CharacterBody2D

func _ready() -> void:
	# gets reference to player and inicialises the state machine
	player = get_tree().get_first_node_in_group("Player")
	await get_tree().create_timer(0.1).timeout  # give time for the patrol nav data to load
	state_machine.init(self)



func set_target(trg):
		$NavigationAgent2D.target_position = trg.global_position
		$StateMachine.change_state.call_deferred(&"aggro")
		target = trg

func hit(dmg, instagator, strenght=200):
	apply_damage_and_knockback(dmg, instagator, strenght)
	
	if not target:
		set_target(player)
		
	for body:Enemy in $ShoutArea.get_overlapping_bodies():
		if body.is_in_group("Enemy"):
			body.set_target(target)
		
func _physics_process(delta: float) -> void:
	for body in %SensingArea.get_overlapping_bodies():
		if not target and body.is_in_group("Player") and not Globals.has_obstacle(self, global_position, player.global_position, 1):
			set_target(body)
	
	_enemy_process(delta)
	
func apply_damage_and_knockback(dmg, instagator, strenght):
	if $InvincibilityTimer.is_stopped():
		$InvincibilityTimer.start()
		$HitPlayer.play("flash_animation")
		health -= dmg
		
		if knockbackable:
			knockback_dir = instagator.global_position.direction_to(global_position)
			apply_knockback(strenght)	

func apply_knockback(force):
	$KnockbackPlayer.play("knockback_track")
	knockback_force = force/wheight

func apply_movement(_delta: float):
	
	velocity = desired_velocity
	
	velocity += (knockback_force * knockback_alpha) * knockback_dir
	velocity += _get_separation_velocity() 
	look_at(%NavigationAgent2D.get_next_path_position())
	
	move_and_slide()


func _check_health(hp):
	if hp <= 0:
		queue_free()

func _on_contact_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.hit(damage, self, knockback_strenght)
		
func _get_separation_velocity() -> Vector2:
	var push = Vector2.ZERO
	for other in $SeparationArea.get_overlapping_bodies():
		if other == self or not other is Enemy:
			continue
		var offset: Vector2 = global_position - other.global_position
		var dist = offset.length()
		if dist < 0.001:
			# exactly on top of each other: pick a random direction
			offset = Vector2.RIGHT.rotated(randf() * TAU)
			dist = 1.0
		var radius = $SeparationArea/CollisionShape2D.shape.radius
		# stronger the closer they are
		push += offset.normalized() * (1.0 - clampf(dist / radius, 0.0, 1.0))
	return push * SEPARATION_FORCE

func aggro():
	pass

# Override in subclasses
func _enemy_process(_delta: float) -> void:
	pass

func new_patrol_point() -> void:
	if not patrol_area:
		$StateMachine.change_state("TotalIdle")
		return

	var map := get_world_2d().navigation_map
	# map isn't synced until the first physics frame
	if NavigationServer2D.map_get_iteration_id(map) == 0:
		await NavigationServer2D.map_changed

	var p := patrol_area.get_random_point()
	%NavigationAgent2D.target_position = NavigationServer2D.map_get_closest_point(map, p)
