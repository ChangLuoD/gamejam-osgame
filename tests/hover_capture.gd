extends Control
## 验证悬停提示：把鼠标停在一格上，等两秒后截图。
## 用法：godot --path . res://tests/hover_capture.tscn

const HOVER_WAIT := 2.4

@onready var world_map: WorldMap = $MapFrame/WorldMap


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

	var board_layer := world_map.board_layer
	var state := GameState.create_default(1558)
	board_layer.bind(state)
	world_map.show_walls(state.walls, state.rules)
	world_map.show_infrastructure(state.infrastructure)

	var cell := GridSpec.wall_cell(2)
	var cell_rect := world_map.cell_rect(cell)
	var target := board_layer.global_position + cell_rect.position + cell_rect.size * 0.5

	# 先把光标挪到角落，清掉系统产生的残余移动事件，再直接指定悬停格。
	Input.warp_mouse(Vector2(4.0, 4.0))
	await get_tree().create_timer(0.1).timeout
	board_layer.update_hover(cell_rect.position + cell_rect.size * 0.5)

	await get_tree().create_timer(HOVER_WAIT).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://hover_capture.png")
	image.save_png(path)
	print("[capture] ", path)
	get_tree().quit()
