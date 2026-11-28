class_name DropOverlay
extends Control
## 拖拽落点提示层。画在卡片之上，所以有牌的格子也看得见。

const AVAILABLE_OUTLINE := Color(0.96, 0.82, 0.48, 0.92)
const AVAILABLE_FILL := Color(0.96, 0.82, 0.48, 0.22)
const ACTIVE_OUTLINE := Color(1.0, 0.92, 0.55, 1.0)
const ACTIVE_FILL := Color(0.99, 0.88, 0.45, 0.34)
const OUTLINE_WIDTH := 3.0

var world_map: WorldMap = null

var _available: Array[Vector2i] = []
var _active := Vector2i(-1, -1)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 15


func show_cells(cells: Array[Vector2i], active: Vector2i) -> void:
	_available = cells
	_active = active
	queue_redraw()


func set_active(active: Vector2i) -> void:
	if _active == active:
		return
	_active = active
	queue_redraw()


func clear_cells() -> void:
	_available = []
	_active = Vector2i(-1, -1)
	queue_redraw()


func available_cells() -> Array[Vector2i]:
	return _available


func _draw() -> void:
	if world_map == null:
		return
	for cell in _available:
		if cell == _active:
			continue
		_draw_cell(cell, AVAILABLE_FILL, AVAILABLE_OUTLINE)
	if _active.x >= 0:
		_draw_cell(_active, ACTIVE_FILL, ACTIVE_OUTLINE)


func _draw_cell(cell: Vector2i, fill: Color, outline: Color) -> void:
	var rect := world_map.cell_rect(cell)
	if rect.size.x <= 0.0:
		return
	var inset := OUTLINE_WIDTH * 0.5
	var outline_rect := Rect2(rect.position + Vector2(inset, inset),
			rect.size - Vector2(inset * 2.0, inset * 2.0))
	draw_rect(rect, fill)
	draw_rect(outline_rect, outline, false, OUTLINE_WIDTH)
