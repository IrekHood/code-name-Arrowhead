extends Node

var tip_list = [load("res://player/arrow/tips/tip_frozen.png"), load("res://player/arrow/tips/tip_normal.png"), load("res://player/arrow/tips/tip_poison.png")]
		
var body_list = [load("res://player/arrow/bodies/body_homing.png"), load("res://player/arrow/bodies/body_normal.png"), load("res://player/arrow/bodies/body_projectile.png")]

var fletching_list = [load("res://player/arrow/fletching/feather_fast.png"), load("res://player/arrow/fletching/feather_normal.png"), load("res://player/arrow/fletching/feathre_area.png")]
		
var selectec_arrow_combo = [1, 1, 1]:
	set(value):
		Events.change_current_arrow_lodout.emit(value)

## True if a body on `mask` blocks the line from `from` to `to`.
## `instigator` provides the physics world, and is excluded from the check
## if it is a CollisionObject2D.
func has_obstacle(instigator: Node2D, from: Vector2, to: Vector2, mask: int, exclude: Array[RID] = []) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from, to, mask)
	query.collide_with_areas = false
	query.exclude = exclude.duplicate()
	if instigator is CollisionObject2D:
		query.exclude.append(instigator.get_rid())
	return not instigator.get_world_2d().direct_space_state.intersect_ray(query).is_empty()
