extends Node2D

@export var player: TheYoungOne
@export var spawn: Marker2D
@export var day_summary: DaySummary

func _ready() -> void:
	GameState.reset()
	GameState.day_ended.connect(_on_day_ended)
	GameState.day_started.connect(_on_day_started)
	player.global_position = spawn.global_position
	
func _on_day_ended(_day: int) -> void:
	GameState.lost_today = player.basket.size()
	player.empty_basket()
	_feed_elders()
	GameState.age_store()
	get_tree().paused = true
	day_summary.open()
	
func _on_day_started(_day: int) -> void:
	player.global_position = spawn.global_position
	get_tree().paused = false

func _feed_elders() -> void:
	var elders: Array[Elder] = []
	for node in get_tree().get_nodes_in_group("elders"):
		elders.append(node as Elder)
	elders.sort_custom(func(a: Elder, b: Elder) -> bool: return a.diet_size() < b.diet_size())
	for elder in elders:
		elder.eat_from_store()

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not OS.is_debug_build() or key == null or not key.pressed or key.echo:
		return
	
	match key.keycode:
		KEY_F1:
			for id in ["fishing", "mushrooms", "basket", "map"]:
				GameState.learn_skill(id)
			GameState.post_message("DEBUG: all skills learned")
		KEY_F2:
			Engine.time_scale = 4.0 if Engine.time_scale == 1.0 else 1.0
			GameState.post_message("DEBUG: fast-forward " + ("ON" if Engine.time_scale > 1.0 else "OFF"))
		KEY_F3:
			GameState.time_left = 0.1
