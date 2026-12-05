extends Node

signal store_changed
signal day_started(day: int)
signal day_ended(day: int)
signal skill_learned(skill_id: String)
signal message_posted(text: String)

const MAX_DAYS := 7
const DAY_LENGTH := 120.0 # Change this in future

var store: Array[StoredFood] = []
var results: Array[Dictionary] = []
var day: int = 1
var time_left: float = DAY_LENGTH
var is_day_running: bool = false
var stored_today: int = 0
var lost_today: int = 0
var spoiled_today: Array[StoredFood] = []
var skills: Array[String] = []

func _process(delta: float) -> void:
	if not is_day_running:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		end_day()

func get_daylight() -> float:
	return time_left / DAY_LENGTH

func deposit(foods: Array[FoodData]) -> void:
	for food in foods:
		store.append(StoredFood.new(food))
	stored_today += foods.size()
	store_changed.emit()

func end_day() -> void:
	is_day_running = false
	day_ended.emit(day)
	
func is_last_day() -> bool:
	return day >= MAX_DAYS
	
func reset() -> void:
	store.clear()
	day = 1
	time_left = DAY_LENGTH
	stored_today = 0
	lost_today = 0
	is_day_running = true
	spoiled_today.clear()
	skills.clear()
	results.clear()
	store_changed.emit()

func start_next_day() -> void:
	day += 1
	time_left = DAY_LENGTH
	stored_today = 0
	lost_today = 0
	is_day_running = true
	day_started.emit(day)

func age_store() -> void:
	spoiled_today.clear()
	var fresh: Array[StoredFood] = []
	for item in store:
		item.days_old += 1
		if item._is_spoiled():
			spoiled_today.append(item)
		else:
			fresh.append(item)
	store = fresh
	store_changed.emit()
	
func spoiling_next() -> Array[StoredFood]:
	var result: Array[StoredFood] = []
	for item in store:
		if item.spoils_next_night():
			result.append(item)
	return result

func describe(items: Array[StoredFood]) -> String:
	var counts: Dictionary[String, int] = {}
	for item in items:
		var food_name := item.data.display_name
		counts[food_name] = counts.get(food_name, 0) + 1
	var parts: PackedStringArray = []
	for food_name in counts:
		parts.append("%s x%d" % [food_name, counts[food_name]])
	return ", ".join(parts)

func take_food_for(accepted: Array[FoodData]) -> StoredFood:
	var best: StoredFood = null
	for item in store:
		if not accepted.is_empty() and not accepted.has(item.data):
			continue
		if item.data.is_poisonous and has_skill("mushrooms"):
			continue
		if best == null or item.days_until_spoiled() < best.days_until_spoiled():
			best = item
	if best:
		store.erase(best)
	return best

func has_skill(skill_id: String) -> bool:
	return skills.has(skill_id)
	
func learn_skill(skill_id: String) -> void:
	if has_skill(skill_id):
		return
	skills.append(skill_id)
	skill_learned.emit(skill_id)
	
func post_message(text: String) -> void:
	message_posted.emit(text)
	
