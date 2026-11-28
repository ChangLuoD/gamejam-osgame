extends Control
## 主游戏页：拿一局状态，挂到棋盘上，接住拖拽，播完动画再换状态。

@onready var resource_bar: ResourceBar = %ResourceBar
@onready var world_map: WorldMap = %WorldMap
@onready var message_label: Label = %MessageLabel

var _state: GameState
var _busy := false


func _ready() -> void:
	_state = GameState.create_default()
	var board_layer := world_map.board_layer
	board_layer.bind(_state)
	board_layer.swap_requested.connect(_on_swap_requested)
	_refresh_map()
	resource_bar.show_state(_state)
	message_label.text = "拖动一张牌到上下左右相邻的格子"


func _refresh_map() -> void:
	world_map.show_walls(_state.walls, _state.rules)
	world_map.show_infrastructure(_state.infrastructure)


func _on_swap_requested(from_index: int, to_index: int) -> void:
	if _busy:
		return
	var result := TurnResolver.resolve_move(_state, from_index, to_index)
	var board_layer := world_map.board_layer
	if not result.ok:
		board_layer.cancel_drag()
		message_label.text = result.error
		return

	_busy = true
	message_label.text = ""
	await board_layer.play_steps(result.steps)
	_state = result.state
	board_layer.sync(_state)
	_refresh_map()
	resource_bar.show_state(_state)
	message_label.text = _describe(result.steps)
	_busy = false


func _describe(steps: Array[TurnStep]) -> String:
	var merges := steps.filter(func(step): return step.kind == TurnStep.MERGE)
	if merges.is_empty():
		return ""
	var culture := 0
	for step in merges:
		culture += step.culture_gain
	return "合成 %d 段，文化 +%d" % [merges.size(), culture]
