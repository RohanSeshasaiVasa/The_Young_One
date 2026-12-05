@tool
class_name FoodArea
extends Node2D

@export var area_rect: Rect2 = Rect2(0, 0, 500, 500):
	set(value):
		area_rect = value
		queue_redraw()
@export var margin: float = 60.0
@export var min_distance: float = 100.0
@export var layout_seed: int = 1
@export_tool_button("Spread food") var spread_action: Callable = spread_food

func spread_food() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout_seed
	var inner := area_rect.grow(-margin)
	var placed: Array[Vector2] = []
	
	for child in get_children():
		if not (child is FoodPickup):
			continue
		var pos := Vector2.ZERO
		for _attempt in 30:
			pos = Vector2(
				rng.randf_range(inner.position.x, inner.end.x),
				rng.randf_range(inner.position.y, inner.end.y))
			if _is_far_enough(pos, placed):
				break
		placed.append(pos)
		(child as FoodPickup).position = pos

func _is_far_enough(pos: Vector2, placed: Array[Vector2]) -> bool:
	for other in placed:
		if pos.distance_to(other) < min_distance:
			return false
	return true

func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(area_rect, Color(1, 1, 0.8), false, 4.0)
