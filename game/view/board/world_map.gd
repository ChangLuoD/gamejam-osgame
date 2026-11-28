class_name WorldMap
extends Control
## 16×8 统一网格的容器：建立 128 个 CellView，按自身尺寸排布。
## 只做布局与分发，不判断任何游戏规则。

const CELL_GAP := 0.0

const INFRA_CAPTIONS := {"civil": "民", "culture": "文", "economy": "经"}

signal layout_changed

var _cell_views: Dictionary = {}
var _grid_origin := Vector2.ZERO
var _cell_size := 0.0
var _backdrop: TextureRect = null

var board_layer: BoardLayer = null


func _ready() -> void:
	clip_contents = true
	build_cells()
	board_layer = get_node_or_null("BoardLayer") as BoardLayer
	_backdrop = get_node_or_null("BackdropTexture") as TextureRect
	resized.connect(_layout_cells)
	_layout_cells()


func build_cells() -> void:
	for row in GridSpec.ROWS:
		for column in GridSpec.COLS:
			var cell := Vector2i(column, row)
			var view := CellView.new()
			view.name = "Cell_%02d_%02d" % [column, row]
			view.configure(cell)
			view.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(view)
			_cell_views[cell] = view


func cell_view(cell: Vector2i) -> CellView:
	return _cell_views.get(cell)


## 某格在 WorldMap 本地坐标里的矩形，供上层叠放卡片或单位。
func cell_rect(cell: Vector2i) -> Rect2:
	var view := cell_view(cell)
	if view == null:
		return Rect2()
	return Rect2(view.position, view.size)


## 本地坐标 → 格子；落在网格外返回 (-1, -1)。
func cell_at(local_position: Vector2) -> Vector2i:
	if _cell_size <= 0.0:
		return Vector2i(-1, -1)
	var offset := local_position - _grid_origin
	var column := int(offset.x / (_cell_size + CELL_GAP))
	var row := int(offset.y / (_cell_size + CELL_GAP))
	var cell := Vector2i(column, row)
	return cell if GridSpec.contains(cell) else Vector2i(-1, -1)


func _layout_cells() -> void:
	var cell_size := _cell_size_of_grid()
	if cell_size <= 0.0:
		return
	var grid_size := Vector2(
		cell_size * GridSpec.COLS + CELL_GAP * (GridSpec.COLS - 1),
		cell_size * GridSpec.ROWS + CELL_GAP * (GridSpec.ROWS - 1))
	var origin := (size - grid_size) * 0.5
	_grid_origin = origin
	_cell_size = cell_size
	_layout_backdrop(cell_size, origin)
	for row in GridSpec.ROWS:
		for column in GridSpec.COLS:
			var view: CellView = _cell_views[Vector2i(column, row)]
			view.position = origin + Vector2(column, row) * (cell_size + CELL_GAP)
			view.size = Vector2(cell_size, cell_size)
	layout_changed.emit()


## 底图跟着格子走：一格等于原画 120 像素，整张图按同一比例缩放，
## 让原画的瓦片线和逻辑格线重合。
func _layout_backdrop(cell_size: float, origin: Vector2) -> void:
	if _backdrop == null:
		return
	var art_scale := cell_size / float(GridSpec.ART_TILE)
	_backdrop.size = Vector2(GridSpec.ART_SCENE_SIZE)
	_backdrop.scale = Vector2(art_scale, art_scale)
	_backdrop.position = origin - Vector2(GridSpec.ART_TILE, GridSpec.ART_TILE) * art_scale


func _cell_size_of_grid() -> float:
	var width_limit := (size.x - CELL_GAP * (GridSpec.COLS - 1)) / GridSpec.COLS
	var height_limit := (size.y - CELL_GAP * (GridSpec.ROWS - 1)) / GridSpec.ROWS
	return floor(minf(width_limit, height_limit))


## 画城墙：按段给等级与血量比例。
func show_walls(walls: Array, rules: RuleConfig) -> void:
	for segment in GridSpec.WALL_SEGMENTS:
		if segment >= walls.size():
			break
		var wall: Dictionary = walls[segment]
		var level := int(wall["level"])
		var maximum := maxi(1, rules.wall_hp(level))
		var view := cell_view(GridSpec.wall_cell(segment))
		if view != null:
			view.show_wall(level, float(wall["hp"]) / float(maximum))


## 画基建：民营、文化、经济各用一字标注，等级大于 0 时附在字后面。
func show_infrastructure(infrastructure: Array) -> void:
	for entry in infrastructure:
		var view := cell_view(entry["cell"])
		if view == null:
			continue
		var caption: String = INFRA_CAPTIONS.get(entry["type"], "")
		var level := int(entry["level"])
		if level > 0:
			caption += str(level)
		view.show_caption(caption)
