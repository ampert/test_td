extends Node2D

const CELL_SIZE = 64
const GRID_WIDTH = 18
const GRID_HEIGHT = 8

enum CellType { EMPTY, PATH, TOWER, START, END }

var grid: Array = []
var path_cells: Array = []
var tower_positions: Dictionary = {}

var path_definition: Array = [
	Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(3, 4),
	Vector2i(3, 3), Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2),
	Vector2i(6, 2), Vector2i(7, 2), Vector2i(7, 3), Vector2i(7, 4),
	Vector2i(7, 5), Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6),
	Vector2i(10, 6), Vector2i(11, 6), Vector2i(11, 5), Vector2i(11, 4),
	Vector2i(11, 3), Vector2i(12, 3), Vector2i(13, 3), Vector2i(14, 3),
	Vector2i(14, 4), Vector2i(14, 5), Vector2i(14, 6), Vector2i(14, 7),
	Vector2i(15, 7), Vector2i(16, 7), Vector2i(17, 7)
]

func _ready() -> void:
	_init_grid()
	_apply_path()
	queue_redraw()

func _init_grid() -> void:
	grid = []
	for y in range(GRID_HEIGHT):
		var row = []
		for x in range(GRID_WIDTH):
			row.append(CellType.EMPTY)
		grid.append(row)

func _apply_path() -> void:
	path_cells = path_definition.duplicate()
	for i in range(path_cells.size()):
		var cell = path_cells[i]
		if _in_bounds(cell):
			if i == 0:
				grid[cell.y][cell.x] = CellType.START
			elif i == path_cells.size() - 1:
				grid[cell.y][cell.x] = CellType.END
			else:
				grid[cell.y][cell.x] = CellType.PATH

func get_cell_type(grid_pos: Vector2i) -> CellType:
	if _in_bounds(grid_pos):
		return grid[grid_pos.y][grid_pos.x]
	return CellType.PATH

func can_place_tower(grid_pos: Vector2i) -> bool:
	return _in_bounds(grid_pos) and grid[grid_pos.y][grid_pos.x] == CellType.EMPTY

# Safe accessor — avoids direct dictionary indexing from outside this script
func get_tower_at(grid_pos: Vector2i):
	if tower_positions.has(grid_pos):
		return tower_positions[grid_pos]
	return null

func place_tower(grid_pos: Vector2i, tower_node: Node) -> bool:
	if can_place_tower(grid_pos):
		grid[grid_pos.y][grid_pos.x] = CellType.TOWER
		tower_positions[grid_pos] = tower_node
		queue_redraw()
		return true
	return false

func remove_tower(grid_pos: Vector2i) -> void:
	if tower_positions.has(grid_pos):
		grid[grid_pos.y][grid_pos.x] = CellType.EMPTY
		tower_positions.erase(grid_pos)
		queue_redraw()

func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(int(world_pos.x / CELL_SIZE), int(world_pos.y / CELL_SIZE))

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * CELL_SIZE + CELL_SIZE / 2.0, grid_pos.y * CELL_SIZE + CELL_SIZE / 2.0)

func get_path_world_positions() -> Array:
	var positions = []
	for cell in path_cells:
		positions.append(grid_to_world(cell))
	return positions

func _in_bounds(grid_pos: Vector2i) -> bool:
	return grid_pos.x >= 0 and grid_pos.x < GRID_WIDTH and grid_pos.y >= 0 and grid_pos.y < GRID_HEIGHT

func _draw() -> void:
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var rect = Rect2(x * CELL_SIZE, y * CELL_SIZE, CELL_SIZE, CELL_SIZE)
			match grid[y][x]:
				CellType.EMPTY:
					draw_rect(rect, Color(0.15, 0.35, 0.15), true)
					draw_rect(rect, Color(0.2, 0.45, 0.2), false)
				CellType.PATH:
					draw_rect(rect, Color(0.55, 0.45, 0.25), true)
					draw_rect(rect, Color(0.65, 0.55, 0.3), false)
				CellType.START:
					draw_rect(rect, Color(0.1, 0.7, 0.2), true)
					draw_string(ThemeDB.fallback_font, Vector2(x * CELL_SIZE + 6, y * CELL_SIZE + 38), "IN", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
				CellType.END:
					draw_rect(rect, Color(0.75, 0.1, 0.1), true)
					draw_string(ThemeDB.fallback_font, Vector2(x * CELL_SIZE + 2, y * CELL_SIZE + 38), "OUT", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
				CellType.TOWER:
					draw_rect(rect, Color(0.15, 0.35, 0.15), true)
