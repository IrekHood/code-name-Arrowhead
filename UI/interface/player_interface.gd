extends Control

func update_health(current: int) -> void:
	$BoxContainer/Label.set_text(str(current))
