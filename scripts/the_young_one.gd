class_name TheYoungOne
extends CharacterBody2D

signal basket_changed
signal basket_full

@export var speed: float = 250.0
@export var basket_capacity:int = 5

var basket: Array[FoodData] = []

@onready var pickup_zone: Area2D = $PickupZone

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		var target := _get_nearest_interactable()
		print("Target: ", target, " | basket: ", basket.size())
		if target:
			target.interact(self)
		else:
			try_pickup()
			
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
	if basket.size() >= basket_capacity:
		basket_full.emit()
		return
		
	basket.append(pickup.data)
	print("Picked up  %s (%d/%d)" % [pickup.data.display_name, basket.size(), basket_capacity])
	pickup.queue_free()
	basket_changed.emit()
	
func _get_nearest_pickup() -> FoodPickup:
	var nearest: FoodPickup = null
	var nearest_dist := INF
	for area in pickup_zone.get_overlapping_areas():
		var pickup := area as FoodPickup
		if pickup == null:
			continue
		var dist := global_position.distance_squared_to(pickup.global_position)
		if dist < nearest_dist:
			nearest = pickup
			nearest_dist = dist
	return nearest
