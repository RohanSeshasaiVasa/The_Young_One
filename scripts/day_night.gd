extends CanvasModulate

@export var gradient: Gradient

func _ready() -> void:
	if gradient == null:
		gradient = Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.45, 1.0])
		gradient.colors = PackedColorArray([
			Color(0.2, 0.25, 0.45),
			Color(1.0, 0.65, 0.45),
			Color(1.0, 1.0, 1.0),
			Color(1.0, 1.0, 1.0),
		])
		
func _process(delta: float) -> void:
	color = gradient.sample(GameState.get_daylight())
