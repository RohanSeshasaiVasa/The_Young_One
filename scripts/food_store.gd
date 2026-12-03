class_name FoodStore
extends Interactable

@onready var count_label: Label = $CountLabel

func _ready() -> void:
	GameState.store_changed.connect(_update_label)
	_update_label()
	
func interact(player: TheYoungOne) -> void:
	if player.basket.is_empty():
		return
	GameState.deposit(player.basket)
	player.empty_basket()
	
func _update_label() -> void:
	count_label.text = "Store: %d" % GameState.store.size()
