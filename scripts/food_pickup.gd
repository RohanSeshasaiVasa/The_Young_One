@tool
class_name FoodPickup
extends Area2D

@export var data: FoodData:
	set(value):
		data = value
		_update_look()
		
var harvested: bool = false
var _days_until_regrow: int = 0
var _base_scale: Vector2 = Vector2.ONE
		
@onready var sprite: Sprite2D = $Sprite2D
		
func _ready() -> void:
	_update_look()
	if not Engine.is_editor_hint():
		_base_scale = sprite.scale
		GameState.skill_learned.connect(_on_skill_learned)
		GameState.day_started.connect(_on_day_started)
		
func harvest() -> void:
	harvested = true
	_days_until_regrow = data.regrow_days
	set_deferred("monitorable", false)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(sprite, "position:y", -40.0, 0.25).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "scale", _base_scale * 1.6, 0.25)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(_finish_harvest)
		
func _finish_harvest() -> void:
	hide()
	sprite.position = Vector2.ZERO
	sprite.scale = _base_scale
	_update_look()
		
func _on_day_started(_day: int) -> void:
	if not harvested or data.regrow_days < 0:
		return
	_days_until_regrow -= 1
	if _days_until_regrow <= 0:
		harvested = false
		monitorable = true
		show()
		sprite.scale = Vector2.ZERO
		var tween := create_tween()
		tween.tween_property(sprite, "scale", _base_scale, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
func _on_skill_learned(_skill_id: String) -> void:
	_update_look()
	
func _update_look() -> void:
	if not is_node_ready() or data == null:
		return
	if data.icon:
		sprite.texture = data.icon
	sprite.modulate = _get_color()

func _get_color() -> Color:
	if data.is_poisonous and _knows_mushrooms():
		return data.posion_color
	return data.color
	
func _knows_mushrooms() -> bool:
	if Engine.is_editor_hint():
		return true
	return GameState.has_skill("mushrooms")
