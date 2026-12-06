class_name Elder
extends Interactable

const MAX_HEALTH := 3

@export var data: ElderData

var health: int = MAX_HEALTH
var nights_fed: int = 0
var has_taught: bool = false
var _breath_time: float = 0.0
var eaten_tonight: Array[StoredFood] = []
var died_tonight: bool = false
var poisoned_tonight: bool = false
var taught_tonight: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var name_label: Label = $NameLabel
@onready var speech: Label = $Speech
@onready var speech_timer: Timer = $SpeechTimer

func _ready() -> void:
	if data == null:
		push_error("Elder has no Elder Data assgined")
		return
	add_to_group("elders")
	sprite.modulate = data.color
	sprite.frame_coords = data.sprite_coords
	name_label.text = data.display_name
	speech.hide()
	speech_timer.timeout.connect(speech.hide)
	speech.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_breath_time = randf() * TAU
		
func is_alive() -> bool:
	return health > 0
	
func interact(_player: TheYoungOne) -> void:
	say(_get_status_text())
	
func say(text: String) -> void:
	speech.text = text
	speech.show()
	speech_timer.start()
	var tween := create_tween()
	tween.tween_property(sprite, "position:y", -10.0, 0.08)
	tween.tween_property(sprite, "position:y", 0.0, 0.12)
	
func eat_from_store() -> void:
	eaten_tonight.clear()
	died_tonight = false
	poisoned_tonight = false
	taught_tonight = false
	if not is_alive():
		return

	while eaten_tonight.size() < data.daily_need:
		var item: StoredFood = GameState.take_food_for(data.accepted_foods)
		if item == null:
			break
		if item.data.is_poisonous:
			poisoned_tonight = true
		else:
			eaten_tonight.append(item)
			
	if eaten_tonight.size() >= data.daily_need:
		health = mini(health + 1, MAX_HEALTH)
		nights_fed += 1
	elif eaten_tonight.is_empty():
		health -= 1

	if poisoned_tonight:
		health -= 1

	if health <= 0:
		sprite.scale = Vector2(4, 4)
		health = 0
		died_tonight = true
		sprite.modulate = Color(0.3, 0.3, 0.3, 0.6)
		return

	_try_teach()

func _try_teach() -> void:
	if has_taught or data.skill_id == "":
		return
	if nights_fed >= data.nights_to_teach:
		has_taught = true
		taught_tonight = true
		GameState.learn_skill(data.skill_id)

func diet_size() -> int:
	return 999 if data.accepted_foods.is_empty() else data.accepted_foods.size()

func get_night_report() -> String:
	if died_tonight:
		return "%s did not wake up." % data.display_name
	if not is_alive():
		return ""
	var text: String
	if eaten_tonight.size() >= data.daily_need:
		text = "%s ate %s" % [data.display_name, GameState.describe(eaten_tonight)]
	elif eaten_tonight.is_empty():
		text = "%s went hungry" % data.display_name
	else:
		text = "%s only ate %s" % [data.display_name, GameState.describe(eaten_tonight)]
	
	if poisoned_tonight:
		text += ", but got sick from a bad mushroom"
	text += " (Health %d/%d)" % [health, MAX_HEALTH]
	
	if taught_tonight:
		text += "\n        New skill from %s: %s !" % [data.display_name, data.skill_name]
	return text
	
func _get_status_text() -> String:
	if not is_alive():
		return "(%s rests now.)" % data.display_name

	var diet := "anything"
	if not data.accepted_foods.is_empty():
		var names: PackedStringArray = []
		for food in data.accepted_foods:
			if not names.has(food.display_name):
				names.append(food.display_name)
		diet = ", ".join(names)

	var lines: PackedStringArray = []
	lines.append(data.intro_line)
	lines.append("Needs %d a night: %s" % [data.daily_need, diet])
	lines.append("Health %d/%d" % [health, MAX_HEALTH])
	if data.skill_id != "":
		if has_taught:
			lines.append("Taught you: %s" % data.skill_name)
		else:
			lines.append("Feed me well and I'll teach you %s (%d/%d)" % [
				data.skill_name, nights_fed, data.nights_to_teach])
	return "\n".join(lines)

func _process(delta: float) -> void:
	if data == null or not is_alive():
		return
	var pace := 2.0 if health > 1 else 0.8
	_breath_time += delta * pace
	var s := sin(_breath_time) * 0.06
	sprite.scale = Vector2(4.0 * (1.0 - s * 0.5), 4.0 * (1.0 + s))
