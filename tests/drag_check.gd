extends Control
## 验证拖拽链路：按下能否抓到牌、松手是否只在相邻格发出交换请求。
## 用法：godot --path . res://tests/drag_check.tscn

@onready var world_map: WorldMap = %WorldMap

var _accepted: Array = []
var _failures: Array[String] = []


func _ready() -> void:
	var state := GameState.create_default(0)
	for index in state.board.size():
		state.board[index] = null
	state.board[0] = Card.new("food", 1)
	state.board[1] = Card.new("silver", 1)

	var board_layer := world_map.board_layer
	board_layer.bind(state)
	board_layer.swap_requested.connect(_on_swap_requested)

	await get_tree().process_frame
	await get_tree().process_frame

	check_drag("拖到相邻的有牌格", 0, 1, true, true)
	check_drag("拖到很远的格子", 0, 20, true, false)
	check_drag("从空格起手", 5, 6, false, false)
	check_highlights()
	await check_real_mouse_drag(0, 1)

	if _failures.is_empty():
		print("[drag] 五项通过")
		get_tree().quit(0)
		return
	print("[drag] 失败：", _failures)
	get_tree().quit(1)


func check_drag(label: String, from_index: int, to_index: int,
		expect_started: bool, expect_signal: bool) -> void:
	_accepted.clear()
	var board_layer := world_map.board_layer
	board_layer.begin_drag(board_layer.card_center(from_index))
	var started := board_layer.is_dragging()
	board_layer.end_drag(board_layer.card_center(to_index))
	var fired := not _accepted.is_empty()

	if started != expect_started:
		_failures.append("%s：开始拖拽应为 %s，实为 %s" % [label, expect_started, started])
	if fired != expect_signal:
		_failures.append("%s：交换请求应为 %s，实为 %s" % [label, expect_signal, fired])


func _on_swap_requested(from_index: int, to_index: int) -> void:
	_accepted.append([from_index, to_index])


## 拖起来时四邻应点亮，松手后必须全部熄灭。
func check_highlights() -> void:
	var board_layer := world_map.board_layer
	var neighbors := BoardRules.neighbors(0)
	board_layer.begin_drag(board_layer.card_center(0))
	var lit := board_layer.drop_cells().size()
	if lit != neighbors.size():
		_failures.append("落点提示：应点亮 %d 格，实为 %d" % [neighbors.size(), lit])

	board_layer.end_drag(board_layer.card_center(0))
	var remaining := board_layer.drop_cells().size()
	if remaining != 0:
		_failures.append("松手后落点提示应清空，仍有 %d 格亮着" % remaining)


## 走真实的视口输入，验证控件拾取：格子会不会把鼠标事件吃掉。
func check_real_mouse_drag(from_index: int, to_index: int) -> void:
	_accepted.clear()
	var board_layer := world_map.board_layer
	var start := board_layer.global_position + board_layer.card_center(from_index)
	var finish := board_layer.global_position + board_layer.card_center(to_index)

	push_motion(start)
	await get_tree().process_frame
	push_mouse(start, true)
	await get_tree().process_frame
	push_mouse(finish, false)
	await get_tree().process_frame

	if _accepted.is_empty():
		_failures.append("真实鼠标：拖到相邻格没有发出交换请求（控件把事件吃掉了）")


func push_motion(position: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	get_viewport().push_input(event)


func push_mouse(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = position
	event.global_position = position
	get_viewport().push_input(event)
