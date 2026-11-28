extends Control
## 拖拽预览截图：抓起一张牌并把指针移到相邻格，拍下落点高亮的样子。
## 用法：godot --path . res://tests/drag_capture.tscn

@onready var world_map: WorldMap = $MapFrame/WorldMap

const PREPARE_CELLS := [
	[0, "food", 1],
	[1, "silver", 2],
	[6, "homes", 1],
	[8, "build", 1],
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

	board_layer.begin_drag(board_layer.card_center(0))
	board_layer.follow_pointer(board_layer.card_center(1) + Vector2(0.0, 6.0))

	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://drag_capture.png")
	image.save_png(path)
	print("[capture] ", path)
	get_tree().quit()
