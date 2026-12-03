class_name Elder
extends Interactable

const MAX_HEALTH := 3

@export var data: ElderData

var health: int = MAX_HEALTH
var nights_fed: int = 0
var eaten_tonight: Array[StoredFood] = []
var died_tonight: bool = false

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
	name_label.text = data.display_name
	speech.hide()
	speech_timer.timeout.connect(speech.hide)
		
func is_alive() -> bool:
	return health > 0
	
func interact(_player: TheYoungOne) -> void:
	say(_get_status_text())
	
func say(text: String) -> void:
	speech.text = text
	speech.show()
	speech_timer.start()
	
func eat_from_store() -> void:
	eaten_tonight.clear()
	died_tonight = false
	if not is_alive():
		return
		
	for _i in data.daily_need:
		var item: StoredFood = GameState.take_food_for(data.accepted_foods)
		if item == null:
			break
		eaten_tonight.append(item)
		
	if eaten_tonight.size() >= data.daily_need:
		health = mini(health + 1, MAX_HEALTH)
		nights_fed += 1
	elif eaten_tonight.is_empty():
		health -= 1
		if health <= 0:
			died_tonight = true
			sprite.modulate = Color(0.3, 0.3, 0.3, 0.6)

func diet_size() -> int:
	return 999 if data.accepted_foods.is_empty() else data.accepted_foods.size()

func get_night_report() -> String:
	if died_tonight:
		return "%s did not wake up." % data.display_name
	if not is_alive():
		return ""
	var status := "(Health %d/%d)" % [health, MAX_HEALTH]
	if eaten_tonight.size() >= data.daily_need:
		return "%s ate %s %s" % [data.display_name, GameState.describe(eaten_tonight), status]
	if eaten_tonight.is_empty():
		return "%s went hungry %s" % [data.display_name, status]
	return "%s only ate %s %s" % [data.display_name, GameState. describe(eaten_tonight), status]

func _get_status_text() -> String:
	if not is_alive():
		return "(%s rests now.)" % data.display_name
	var diet := "anything"
	if not data.accepted_foods.is_empty():
		var names: PackedStringArray = []
		for food in data.accepted_foods:
			names.append(food.display_name)
		diet = ", ".join(names)
	return "%s\nNeeds %d a night: %s\nHealth %d/%d" % [data.intro_line, data.daily_need, diet, health, MAX_HEALTH]
