class_name FoodData
extends Resource

@export var display_name: String = "Food"
@export var icon: Texture2D
@export var color: Color = Color.WHITE
@export var spoil_days: int = 2
@export var is_soft: bool = false
@export_group("Skills")
@export var required_skill: String = ""
@export var locked_message: String = ""
@export var is_poisonous: bool = false
@export var posion_color: Color = Color.WHITE
@export var regrow_days: int = 2
