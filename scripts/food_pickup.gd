@tool
class_name FoodPickup
extends Area2D

@export var data: FoodData:
	set(value):
		data = value
		_unlock_look()
		
func _ready() -> void:
	_unlock_look()
	
func _unlock_look() -> void:
	if not is_node_ready() or data == null:
		return
	if data.icon:
		$Sprite2D.texture = data.icon
	$Sprite2D.modulate = data.color
