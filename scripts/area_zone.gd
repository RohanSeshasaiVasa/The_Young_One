@tool
class_name AreaZone
extends Area2D

@export var area_name: String = "The Meadow"
@export var size: Vector2 = Vector2(1000, 1000):
	set(value):
		size = value
		_update_shape()

func _ready() -> void:
	_update_shape()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
	
func _update_shape() -> void:
	if not is_node_ready():
		return
	var rect := RectangleShape2D.new()
	rect.size = size
	$CollisionShape2D.shape = rect
	
func _on_body_entered(body: Node2D) -> void:
	if body is TheYoungOne:
		GameState.post_message(area_name)
