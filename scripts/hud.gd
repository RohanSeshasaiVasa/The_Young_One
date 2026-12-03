class_name HUD
extends CanvasLayer

const SLOT_SIZE := Vector2(48, 48)

@export var player: TheYoungOne

@onready var basket_label: Label = %BasketLabel
@onready var slots: HBoxContainer = %Slots
@onready var day_label: Label = %DayLabel
@onready var daylight_bar: ProgressBar = %DayLightBar

func _ready() -> void:
	if player == null:
		push_warning("HUD: no player assigned in the inspector")
		return
	player.basket_changed.connect(_refresh)
	player.basket_full.connect(_flash_full)
	_refresh()
	
func _process(delta: float) -> void:
	day_label.text = "Day %d / %d" % [GameState.day, GameState.MAX_DAYS]
	daylight_bar.value = GameState.get_daylight()
	
func _refresh() -> void:
	basket_label.text = "Basket %d / %d" % [player.basket.size(), player.basket_capacity]
	
	for child in slots.get_children():
		child.queue_free()
		
	for i in player.basket_capacity:
		var food: FoodData = player.basket[i] if i < player.basket.size() else null
		slots.add_child(_make_slot(food))
	
func _make_slot(food: FoodData) -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = SLOT_SIZE
	
	if food:
		var icon := TextureRect.new()
		icon.texture = food.icon
		icon.modulate = food.color
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		slot.add_child(icon)
	return slot
	
func _flash_full() -> void:
	basket_label.modulate = Color.RED
	var tween := create_tween()
	tween.tween_property(basket_label, "modulate", Color.WHITE, 0.4)
