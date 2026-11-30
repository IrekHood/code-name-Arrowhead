extends Node2D

@onready var player = $Player
@onready var level_holder = $LevelHolder

func _ready() -> void:
	print(player, " | ", $HUD/PlayerInterface, " | ", $HUD/PlayerInterface.has_method("update_health"))
	player.health_changed.connect($HUD/PlayerInterface.update_health)
	player.health = player.health  # emit once for the initial value
	load_level("res://levels/caves/LandSpot.tscn")

func load_level(path: String, spawn_name := "Start") -> void:
	for child in level_holder.get_children():
		child.queue_free()
	var level = load(path).instantiate()
	level_holder.add_child(level)
	player.global_position = level.get_node(spawn_name).global_position
