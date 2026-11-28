extends Control
## 合成动画验证：摆一个必然三连的局面，走一遍真实结算，分别在开始、飞行中、结束后截图。
## 用法：godot --path . res://tests/merge_capture.tscn

@onready var world_map: WorldMap = %WorldMap

const PREPARE_CELLS := [
	[0, "food", 1],
	[1, "food", 1],
	[8, "food", 1],
	[3, "silver", 1],
	[10, "homes", 1],
]


func _ready() -> void:
	var state := GameState.create_default(0)
	for index in state.board.size():
		state.board[index] = null
	for entry in PREPARE_CELLS:
		state.board[entry[0]] = Card.new(entry[1], entry[2])

	var board_layer := world_map.board_layer
	board_layer.bind(state)
	world_map.show_walls(state.walls, state.rules)
	world_map.show_infrastructure(state.infrastructure)

	await get_tree().process_frame
	await get_tree().process_frame
	await save_frame("merge_0_before")

	var result := TurnResolver.resolve_move(state, 8, 2)
	if not result.ok:
		print("[merge] 结算失败：", result.error)
		get_tree().quit(1)
		return
	print("[merge] 步骤：", result.steps.map(func(step): return step.kind))

	board_layer.play_steps(result.steps)

	await get_tree().create_timer(0.24).timeout
	await save_frame("merge_1_flying")

	await get_tree().create_timer(0.7).timeout
	await save_frame("merge_2_after")

	print("[merge] 结果：粮 %d，文化 %d" % [result.state.food, result.state.culture])
	get_tree().quit()


func save_frame(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://%s.png" % file_name)
	image.save_png(path)
	print("[capture] ", path)
