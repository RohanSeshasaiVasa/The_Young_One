class_name SkillGate
extends StaticBody2D

@export var skill_id: String = "map"

func _ready() -> void:
	if GameState.has_skill(skill_id):
		queue_free()
		return
	GameState.skill_learned.connect(_on_skill_learned)
	
func _on_skill_learned(id: String) -> void:
	if id == skill_id:
		queue_free()
