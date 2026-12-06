class_name TheYoungOne
extends CharacterBody2D

signal basket_changed
signal basket_full

@export var speed: float = 250.0
@export var basket_capacity:int = 5

var basket: Array[FoodData] = []
var _walk_time: float = 0.0

@onready var pickup_zone: Area2D = $PickupZone
@onready var sprite: Sprite2D = $Sprite2D         # NEW
@onready var prompt: Label = $Prompt   

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	_animate_walk(direction, delta)
	
func _process(_delta: float) -> void:
	_update_prompt()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		var target := _get_nearest_interactable()
		if target:
			target.interact(self)
		else:
			try_pickup()
			
func _animate_walk(direction: Vector2, delta: float) -> void:
	if direction.x != 0.0:
		sprite.flip_h = direction.x < 0.0
	if direction == Vector2.ZERO:
		_walk_time = 0.0
		sprite.position = sprite.position.lerp(Vector2.ZERO, 12.0 * delta)
		sprite.rotation = lerpf(sprite.rotation, 0.0, 12.0 * delta)
		return
	_walk_time += delta * 12.0
	sprite.position.y = -absf(sin(_walk_time)) * 6.0
	sprite.rotation = sin(_walk_time) * 0.08
			
func _update_prompt() -> void:
	var target: Node2D = _get_nearest_interactable()
	if target == null:
		target = _get_nearest_pickup()
	if target == null:
		prompt.hide()
		return
	prompt.show()
	var bob := sin(Time.get_ticks_msec() / 150.0) * 3.0
	prompt.global_position = target.global_position + Vector2(24, -64 + bob)
			
func empty_basket() -> void:
	basket.clear()
	basket_changed.emit()
		
func _get_nearest_interactable() -> Interactable:
	var nearest: Interactable = null
	var nearest_dist := INF
	for area in pickup_zone.get_overlapping_areas():
		var target := area as Interactable
		if target == null:
			continue
		var dist := global_position.distance_squared_to(target.global_position)
		if dist < nearest_dist:
			nearest = target
			nearest_dist = dist
	return nearest
		
func try_pickup() -> void:
	var pickup := _get_nearest_pickup()
	if pickup == null:
		return
	var food := pickup.data
	
	if food.required_skill != "" and not GameState.has_skill(food.required_skill):
		GameState.post_message(food.locked_message)
		return
	if food.is_poisonous and GameState.has_skill("mushrooms"):
		GameState.post_message("That one's poisonous. Better leave it.")
		return
	if basket.size() >= basket_capacity:
		basket_full.emit()
		return
		
	basket.append(pickup.data)
	pickup.harvest()
	basket_changed.emit()
	
func _get_nearest_pickup() -> FoodPickup:
	var nearest: FoodPickup = null
	var nearest_dist := INF
	for area in pickup_zone.get_overlapping_areas():
		var pickup := area as FoodPickup
		if pickup == null or pickup.harvested:
			continue
		var dist := global_position.distance_squared_to(pickup.global_position)
		if dist < nearest_dist:
			nearest = pickup
			nearest_dist = dist
	return nearest

func _ready() -> void:
	GameState.skill_learned.connect(_on_skill_learned)
	
func _on_skill_learned(skill_id: String) -> void:
	if skill_id == "basket":
		basket_capacity += 3
		basket_changed.emit()
