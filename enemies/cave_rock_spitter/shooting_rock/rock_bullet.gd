class_name RockProjectile

extends Area2D

var damage:int = 1
var strenght:int = 200

var speed = 1000
var dir:Vector2

var active = false:
	set(value):
		if value:
			$Sprite2D.visible = true
			set_deferred("monitoring", true)
		else:
			$Sprite2D.visible = false
			set_deferred("monitoring", false)
		active = value

func _physics_process(delta: float) -> void:
	if active:
		print(name)
		global_position += dir * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.hit(damage, self, strenght)
	active = false
		
		
