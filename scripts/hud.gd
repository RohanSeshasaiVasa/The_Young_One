class_name HUD
extends CanvasLayer

const SLOT_SIZE := Vector2(48, 48)
const DEFAULT_ICON := preload("res://assets/icon.svg")

@export var player: TheYoungOne

@onready var basket_label: Label = %BasketLabel
@onready var slots: HBoxContainer = %Slots
@onready var day_label: Label = %DayLabel
@onready var daylight_bar: ProgressBar = %DayLightBar
@onready var message_label: Label = %MessageLabel
var _message_tween: Tween

func _ready() -> void:
	daylight_bar.max_value = 1.0
	daylight_bar.step = 0.0
	daylight_bar.show_percentage = false
	daylight_bar.custom_minimum_size = Vector2(200, 16)
	message_label.modulate.a = 0.0
	GameState.message_posted.connect(_show_message)
	if player == null:
		push_warning("HUD: no player assigned in the inspector")
		return
	player.basket_changed.connect(_refresh)
	player.basket_full.connect(_flash_full)
	_refresh()
	
func _process(_delta: float) -> void:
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
		icon.texture = food.icon if food.icon else DEFAULT_ICON
		icon.modulate = food.color
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		slot.add_child(icon)
	return slot
	
func _flash_full() -> void:
	basket_label.modulate = Color.RED
	var tween := create_tween()
	tween.tween_property(basket_label, "modulate", Color.WHITE, 0.4)

func _show_message(text: String) -> void:
	message_label.text = text
	message_label.modulate.a = 1.0
	if _message_tween:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(2.0)
	_message_tween.tween_property(message_label, "modulate:a", 0.0, 0.5)
