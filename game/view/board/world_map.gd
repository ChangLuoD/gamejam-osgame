class_name WorldMap
extends Control
## 16×8 统一网格的容器：建立 128 个 CellView，按自身尺寸排布。
## 只做布局与分发，不判断任何游戏规则。

const CELL_GAP := 2.0

var _cell_views: Dictionary = {}


func _ready() -> void:
	build_cells()
	resized.connect(_layout_cells)
	_layout_cells()


func build_cells() -> void:
	for row in GridSpec.ROWS:
		for column in GridSpec.COLS:
			var cell := Vector2i(column, row)
			var view := CellView.new()
			view.name = "Cell_%02d_%02d" % [column, row]
			view.configure(cell)
			view.mouse_filter = Control.MOUSE_FILTER_STOP
			add_child(view)
			_cell_views[cell] = view


func cell_view(cell: Vector2i) -> CellView:
	return _cell_views.get(cell)


func _layout_cells() -> void:
	var cell_size := _cell_size()
	if cell_size <= 0.0:
		return
	var grid_size := Vector2(
		cell_size * GridSpec.COLS + CELL_GAP * (GridSpec.COLS - 1),
		cell_size * GridSpec.ROWS + CELL_GAP * (GridSpec.ROWS - 1))
	var origin := (size - grid_size) * 0.5
	for row in GridSpec.ROWS:
		for column in GridSpec.COLS:
			var view: CellView = _cell_views[Vector2i(column, row)]
			view.position = origin + Vector2(column, row) * (cell_size + CELL_GAP)
			view.size = Vector2(cell_size, cell_size)


func _cell_size() -> float:
	var width_limit := (size.x - CELL_GAP * (GridSpec.COLS - 1)) / GridSpec.COLS
	var height_limit := (size.y - CELL_GAP * (GridSpec.ROWS - 1)) / GridSpec.ROWS
	return floor(minf(width_limit, height_limit))
