extends Control

func update_health(current: int) -> void:
	print('sss')
	$BoxContainer/Label.set_text(str(current))
