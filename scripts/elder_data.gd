class_name ElderData
extends Resource

@export var display_name: String = "Elder"
@export var color: Color = Color.WHITE
@export var sprite_coords: Vector2i = Vector2i(0, 7)
@export_multiline var intro_line: String = "Thank you, child"
@export var daily_need: int = 2
@export var accepted_foods: Array[FoodData] = []

@export_group("Skill")
@export var skill_id: String = ""
@export var skill_name: String = ""
@export var nights_to_teach: int = 2
