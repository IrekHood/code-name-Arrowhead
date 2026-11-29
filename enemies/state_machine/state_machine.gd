class_name StateMachine
extends Node

@export var initial_state: State

var current_state: State
var states: Dictionary = {}
var actor: Enemy

func init(p_actor: Enemy) -> void:
	actor = p_actor
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.actor = actor
			child.transitioned.connect(_on_transitioned)
	if initial_state == null:
		initial_state = get_child(0) as State
	current_state = initial_state
	current_state.enter()

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
		actor.apply_movement(delta)
		
func change_state(state_name: StringName) -> void:
	var new_state: State = states.get(String(state_name).to_lower())
	if new_state == null or new_state == current_state:
		return
	current_state.exit()
	current_state = new_state
	current_state.enter()

func _on_transitioned(new_state_name: StringName) -> void:
	change_state(new_state_name)
