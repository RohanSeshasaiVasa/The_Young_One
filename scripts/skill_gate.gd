class_name SkillGate
extends StaticBody2D

@export var skill_id: String = "map"

func _ready() -> void:
	if GameState.has_skill(skill_id):
		queue_free()
		return
	GameState.skill_learned.connect(_on_skill_learned)
	
func _on_skill_learned(id: String) -> void:
	if id != skill_id:
		return
	$CollisionShape2D.set_deferred("disabled", true)
	var tween := create_tween().set_parallel(true)
	for child in get_children():
		if child is Sprite2D:
			tween.tween_property(child, "scale", Vector2.ZERO, 0.6) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)
