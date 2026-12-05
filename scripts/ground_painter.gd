@tool
class_name GroundPainter
extends TileMapLayer



const SOURCE := 0
const GRASS := Vector2i(0, 0)
const GRASS_TUFT := Vector2i(1, 0)
const GRASS_FLOWER := Vector2i(2, 0)
const DIRT_TOP_LEFT := Vector2i(0, 1) 
@export var half_size_cells: int = 40 
@export var tuft_chance: float = 0.10
@export var flower_chance: float = 0.03
@export var meadow_rect: Rect2 = Rect2(-700, -1600, 1400, 800)
@export var meadow_flower_chance: float = 0.35
@export var dirt_rects: Array[Rect2] = [
	Rect2(-320, -256, 640, 512),
	Rect2(-64, -800, 128, 560),
	Rect2(-800, -64, 500, 128),
	Rect2(300, -64, 1300, 128),
	Rect2(1472, -64, 128, 900),
]
@export var layout_seed: int = 7
@export_tool_button("Paint ground") var paint_action: Callable = paint_ground


func paint_ground() -> void:
	clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = layout_seed

	var meadow := _to_cells(meadow_rect)
	var dirt := {}
	for r in dirt_rects:
		var cells := _to_cells(r)
		for x in range(cells.position.x, cells.end.x):
			for y in range(cells.position.y, cells.end.y):
				dirt[Vector2i(x, y)] = true

	for x in range(-half_size_cells, half_size_cells):
		for y in range(-half_size_cells, half_size_cells):
			var cell := Vector2i(x, y)
			if dirt.has(cell):
				set_cell(cell, SOURCE, _dirt_tile(cell, dirt))
				continue
			var flowers := meadow_flower_chance if meadow.has_point(cell) else flower_chance
			var roll := rng.randf()
			var tile := GRASS
			if roll < flowers:
				tile = GRASS_FLOWER
			elif roll < flowers + tuft_chance:
				tile = GRASS_TUFT
			set_cell(cell, SOURCE, tile)
			
func _dirt_tile(cell: Vector2i, dirt: Dictionary) -> Vector2i:
	var col := 1
	var row := 1
	if not dirt.has(cell + Vector2i.LEFT):
		col = 0
	elif not dirt.has(cell + Vector2i.RIGHT):
		col = 2
	if not dirt.has(cell + Vector2i.UP):
		row = 0
	elif not dirt.has(cell + Vector2i.DOWN):
		row = 2
	return DIRT_TOP_LEFT + Vector2i(col, row)

func _to_cells(r: Rect2) -> Rect2i:
	var cell_px := float(tile_set.tile_size.x) * scale.x
	var from := Vector2i((r.position / cell_px).floor())
	var to := Vector2i((r.end / cell_px).ceil())
	return Rect2i(from, to - from)
