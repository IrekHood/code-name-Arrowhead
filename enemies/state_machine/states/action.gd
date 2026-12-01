@tool
class_name action
extends State

@export var method_name: StringName
@export var next_state: StringName = &"idle"

var done := false

func enter() -> void:
	done = false
	if actor.has_method(method_name):
		actor.call(method_name)
	else:
		push_warning("%s: Enemy has no method '%s'" % [name, method_name])
	done = true

func physics_update(_delta: float) -> void:
	if done:
		transitioned.emit(next_state)

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if method_name.is_empty():
		warnings.append("method_name is not set.")
	if next_state.is_empty():
		warnings.append("next_state is not set.")
	return warnings
