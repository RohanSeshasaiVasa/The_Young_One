@tool
class_name FoodPickup
extends Area2D

@export var data: FoodData:
	set(value):
		data = value
		_update_look()
		
var harvested: bool = false
var _days_until_regrow: int = 0
		
func _ready() -> void:
	_update_look()
	if not Engine.is_editor_hint():
		GameState.skill_learned.connect(_on_skil_learned)
		GameState.day_started.connect(_on_day_started)
		
func harvest() -> void:
	harvested = true
	_days_until_regrow = data.regrow_days
	hide()
	set_deferred("monitorable", false)
		
func _on_day_started(_day: int) -> void:
	if not harvested or data.regrow_days < 0:
		return
	_days_until_regrow -= 1
	if _days_until_regrow <= 0:
		harvested = false
		monitorable = true
		show()
		
func _on_skil_learned(_skill_id: String) -> void:
	_update_look()
	
func _update_look() -> void:
	if not is_node_ready() or data == null:
		return
	if data.icon:
		$Sprite2D.texture = data.icon
	$Sprite2D.modulate = _get_color()

func _get_color() -> Color:
	if data.is_poisonous and _knows_mushrooms():
		return data.posion_color
	return data.color
	
func _knows_mushrooms() -> bool:
	if Engine.is_editor_hint():
		return true
	return GameState.has_skill("mushrooms")
