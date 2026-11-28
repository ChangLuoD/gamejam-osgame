class_name BoardLayer
extends Control
## 棋盘上的卡片层：摆放、拖拽、悬停提示。动画交给 BoardAnimator。
## 不计算规则，只把 TurnStep 交给动画器。

signal swap_requested(from_index: int, to_index: int)

const CARD_SCENE := preload("res://scenes/components/base_card/asset_card/asset_card.tscn")

const CARD_INSET_RATIO := 0.05
const DRAG_SCALE := 1.1
const SNAP_BACK_TIME := 0.12
const HOVER_DELAY := 1.0

## 棋盘下标 → AssetCard 节点。
var cards: Dictionary = {}
var animator: BoardAnimator = null

var _world_map: WorldMap = null
var _drag_index := -1
var _pending_index := -1
var _busy := false

var _drop_cells: Array[Vector2i] = []
var _active_drop_cell := Vector2i(-1, -1)
var _overlay: DropOverlay = null

var _state: GameState = null
var _tooltip: CellTooltip = null
var _hover_cell := Vector2i(-1, -1)
var _hover_time := 0.0
var _hover_pointer := Vector2.ZERO


func _ready() -> void:
	_world_map = get_parent() as WorldMap
	animator = BoardAnimator.new(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_tooltip = CellTooltip.new()
	add_child(_tooltip)
	mouse_exited.connect(_on_mouse_exited)
	if _world_map != null:
		_world_map.layout_changed.connect(place_all_cards)
	_overlay = DropOverlay.new()
	_overlay.world_map = _world_map
	add_child(_overlay)
	if _world_map != null:
		_world_map.layout_changed.connect(_overlay.queue_redraw)


## 用一份新状态重建卡片（开局或读档时用）。
func bind(state: GameState) -> void:
	_state = state
	clear_cards()
	for index in GameState.BOARD_CELLS:
		var source: Card = state.board[index]
		if source != null:
			cards[index] = create_card_node(index, source.series, source.rank)
	place_all_cards()


## 动画结束后对齐状态：只增删差异，不重建整盘，避免闪烁。
func sync(state: GameState) -> void:
	_state = state
	for index in cards.keys():
		if state.board[index] == null:
			(cards[index] as AssetCard).queue_free()
			cards.erase(index)
	for index in GameState.BOARD_CELLS:
		var source: Card = state.board[index]
		if source == null:
			continue
		var node: AssetCard = cards.get(index)
		if node == null:
			cards[index] = create_card_node(index, source.series, source.rank)
		elif node.card_level != source.rank or node.series_id != source.series:
			node.apply(source.series, source.rank)
	place_all_cards()


func clear_cards() -> void:
	for node in cards.values():
		(node as AssetCard).queue_free()
	cards.clear()


func create_card_node(index: int, series: String, rank: int) -> AssetCard:
	var node := CARD_SCENE.instantiate() as AssetCard
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	node.apply(series, rank)
	place_card(node, index)
	return node


func place_all_cards() -> void:
	if _world_map == null:
		return
	for index in cards.keys():
		if index == _drag_index:
			continue
		var node: AssetCard = cards[index]
		if is_instance_valid(node):
			place_card(node, index)


func place_card(node: AssetCard, index: int) -> void:
	var rect := card_rect(index)
	node.custom_minimum_size = Vector2.ZERO
	node.size = rect.size
	node.position = rect.position
	node.pivot_offset = rect.size * 0.5


func card_rect(index: int) -> Rect2:
	var cell_rect := _world_map.cell_rect(GridSpec.board_cell(index))
	var inset := cell_rect.size * CARD_INSET_RATIO
	return Rect2(cell_rect.position + inset, cell_rect.size - inset * 2.0)


func card_position(index: int) -> Vector2:
	return card_rect(index).position


func card_center(index: int) -> Vector2:
	var rect := card_rect(index)
	return rect.position + rect.size * 0.5


## 播放一次行动的全部步骤。播完才解除忙碌，期间不接输入。
func play_steps(steps: Array[TurnStep]) -> void:
	_busy = true
	_pending_index = -1
	await animator.play_steps(steps)
	_busy = false


func cancel_drag() -> void:
	if _pending_index < 0:
		return
	var node: AssetCard = cards.get(_pending_index)
	if node != null:
		var tween := create_tween().set_parallel(true)
		tween.tween_property(node, "position", card_position(_pending_index), SNAP_BACK_TIME)
		tween.tween_property(node, "scale", Vector2.ONE, SNAP_BACK_TIME)
	_pending_index = -1


func _gui_input(event: InputEvent) -> void:
	if _busy:
		return
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index != MOUSE_BUTTON_LEFT:
			return
		if button.pressed:
			begin_drag(button.position)
		else:
			end_drag(button.position)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if _drag_index >= 0:
			follow_pointer(motion.position)
		else:
			update_hover(motion.position)


func _process(delta: float) -> void:
	if _state == null or _busy or _drag_index >= 0 or _hover_cell.x < 0:
		return
	if _tooltip == null or _tooltip.visible:
		return
	_hover_time += delta
	if _hover_time >= HOVER_DELAY:
		_tooltip.show_text(CellInfo.describe(_state, _hover_cell), _hover_pointer)


func update_hover(pointer: Vector2) -> void:
	var cell := _world_map.cell_at(pointer)
	if cell == _hover_cell:
		_hover_pointer = pointer
		return
	_hover_cell = cell
	_hover_pointer = pointer
	_hover_time = 0.0
	if _tooltip != null:
		_tooltip.hide_tooltip()


func hide_hover() -> void:
	_hover_cell = Vector2i(-1, -1)
	_hover_time = 0.0
	if _tooltip != null:
		_tooltip.hide_tooltip()


func _on_mouse_exited() -> void:
	hide_hover()


func is_dragging() -> bool:
	return _drag_index >= 0


func begin_drag(pointer: Vector2) -> void:
	hide_hover()
	var index := GridSpec.board_index(_world_map.cell_at(pointer))
	if index < 0:
		return
	var node: AssetCard = cards.get(index)
	if node == null:
		return
	_drag_index = index
	node.z_index = 10
	node.pivot_offset = node.size * 0.5
	var tween := create_tween()
	tween.tween_property(node, "scale", Vector2(DRAG_SCALE, DRAG_SCALE), SNAP_BACK_TIME)
	show_drop_targets(index)
	follow_pointer(pointer)


## 拖起来时把四邻里可放的格子点亮，空地和有牌的都能放。
func show_drop_targets(index: int) -> void:
	clear_drop_targets()
	for neighbor in BoardRules.neighbors(index):
		_drop_cells.append(GridSpec.board_cell(neighbor))
	_active_drop_cell = Vector2i(-1, -1)
	_overlay.show_cells(_drop_cells, _active_drop_cell)


func clear_drop_targets() -> void:
	_drop_cells.clear()
	_active_drop_cell = Vector2i(-1, -1)
	if _overlay != null:
		_overlay.clear_cells()


## 指针落在哪个可放格上，就把那格再提亮一档。
func update_active_drop_cell(pointer: Vector2) -> void:
	var cell := _world_map.cell_at(pointer)
	var target := cell if _drop_cells.has(cell) else Vector2i(-1, -1)
	if target == _active_drop_cell:
		return
	_active_drop_cell = target
	_overlay.set_active(_active_drop_cell)


func drop_cells() -> Array[Vector2i]:
	return _drop_cells


func follow_pointer(pointer: Vector2) -> void:
	var node: AssetCard = cards.get(_drag_index)
	if node != null:
		node.position = pointer - node.size * 0.5
	update_active_drop_cell(pointer)


func end_drag(pointer: Vector2) -> void:
	if _drag_index < 0:
		return
	var origin := _drag_index
	_drag_index = -1
	clear_drop_targets()
	var node: AssetCard = cards.get(origin)
	if node == null:
		return
	node.z_index = 0
	var target_index := GridSpec.board_index(_world_map.cell_at(pointer))
	var accepted := target_index >= 0 and target_index != origin \
			and BoardRules.are_neighbors(origin, target_index)
	if not accepted:
		var tween := create_tween().set_parallel(true)
		tween.tween_property(node, "position", card_position(origin), SNAP_BACK_TIME)
		tween.tween_property(node, "scale", Vector2.ONE, SNAP_BACK_TIME)
		return
	_pending_index = origin
	swap_requested.emit(origin, target_index)
