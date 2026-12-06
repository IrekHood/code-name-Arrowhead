class_name Pillar

extends Area2D

var damage = 1
var strenght = 200

func _ready() -> void:
	$GrowthPlayer.play("grow")
	print("ha")


func _on_growth_player_animation_finished(_anim_name: StringName) -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		print("jaj")
		body.hit(damage, self, strenght)
