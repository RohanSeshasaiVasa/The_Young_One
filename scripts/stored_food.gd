class_name StoredFood
extends RefCounted

var data: FoodData
var days_old: int = 0

func _init(food: FoodData) -> void:
	data = food

func _is_spoiled() -> bool:
	return data.spoil_days >= 0 and days_old >= data.spoil_days

func spoils_next_night() -> bool:
	return data.spoil_days >= 0 and days_old + 1 >= data.spoil_days

func days_until_spoiled() -> float:
	if data.spoil_days < 0:
		return INF
	return data.spoil_days - days_old
