class_name FoodStore
extends Interactable

@onready var count_label: Label = $CountLabel
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	GameState.store_changed.connect(_update_label)
	_update_label()
	
func interact(player: TheYoungOne) -> void:
	if player.basket.is_empty():
		return
	var amount := player.basket.size()
	GameState.deposit(player.basket)
	player.empty_basket()
	_squish()
	_float_text("+%d" % amount)
	
func _update_label() -> void:
	count_label.text = "Store: %d" % GameState.store.size()

func _squish() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(7.0, 5.0), 0.08)
	tween.tween_property(sprite, "scale", Vector2(5.4, 6.6), 0.08)
	tween.tween_property(sprite, "scale", Vector2(6.0, 6.0), 0.12)

func _float_text(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.position = Vector2(-16, -110)
	label.z_index = 20
	add_child(label)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", -170.0, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)
	tween.chain().tween_callback(label.queue_free)
