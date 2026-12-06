class_name PillarMaker

extends Enemy

@export var num_of_segments = 4
@export var dist_betweemn_segments = 150

var pillar = preload("res://enemies/cave_pillar_maker/pillar.tscn")


func create_pillars():
	for marker:Marker2D in $AttackPoints.get_children():
		var pos = marker.global_position
		var dir = Vector2(pos - global_position).normalized()
		for i in num_of_segments:
			var pill:Pillar = pillar.instantiate()
			pill.global_position = pos + dir * dist_betweemn_segments * i
			get_parent().add_child(pill)
			await get_tree().create_timer(0.1).timeout  # give time for the patrol nav data to load

func aggro():
	set_target(player)
