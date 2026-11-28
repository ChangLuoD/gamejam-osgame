extends Control
## 图格场景的预览入口：铺一份样例局面，验证坐标、贴图与排布。
## 加 `-- --capture` 启动会截图到 user://grid_preview.png 后退出。

## [棋盘下标, 系列, 等级]
const SAMPLE_CARDS := [
	[0, "food", 1], [2, "food", 2], [5, "silver", 1],
	[7, "food", 1], [9, "build", 1], [14, "homes", 2],
	[15, "food", 2], [20, "silver", 2], [27, "build", 2],
]

const WALL_LEVELS := [1, 1, 2, 2, 3, 3, 4, 5]
const WALL_HEALTH := [1.0, 0.82, 0.94, 0.55, 0.7, 0.35, 0.6, 0.25]

const INFRA_CAPTIONS := {
	"civil": "民",
	"culture": "文",
	"economy": "经",
}

@onready var world_map: WorldMap = $MapFrame/WorldMap


func _ready() -> void:
	populate_sample()
	if "--capture" in OS.get_cmdline_user_args():
		capture_and_quit()


func populate_sample() -> void:
	show_sample_cards()
	show_sample_walls()
	show_sample_infrastructure()


func show_sample_cards() -> void:
	for entry in SAMPLE_CARDS:
		var board_index: int = entry[0]
		var cell := GridSpec.board_cell(board_index)
		world_map.cell_view(cell).show_building(entry[1], entry[2])


func show_sample_walls() -> void:
	for row in GridSpec.WALL_SEGMENTS:
		var view := world_map.cell_view(GridSpec.wall_cell(row))
		view.show_wall(WALL_LEVELS[row], WALL_HEALTH[row])


func show_sample_infrastructure() -> void:
	for entry in GridSpec.default_infrastructure():
		var level: int = 0 if entry["type"] == "civil" else 2
		var caption: String = INFRA_CAPTIONS[entry["type"]]
		if level > 0:
			caption += str(level)
		world_map.cell_view(entry["cell"]).show_caption(caption)


func capture_and_quit() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://grid_preview.png")
	image.save_png(path)
	print("[capture] ", path)
	get_tree().quit()
