extends Control
## 拍一张主游戏页的截图，用来核对画面。
## 用法：godot --path . res://tests/game_capture.tscn


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://game_capture.png")
	image.save_png(path)
	print("[capture] ", path)
	get_tree().quit()
