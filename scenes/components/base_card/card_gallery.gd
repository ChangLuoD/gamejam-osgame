extends Control
## 卡片陈列：四个系列各五级，用来核对贴图、底色与等级数字。
## 加 `-- --capture` 启动会截图到 user://card_gallery.png 后退出。

const ASSET_CARD_SCENE := preload("res://scenes/components/base_card/asset_card/asset_card.tscn")

const SERIES_ORDER := ["food", "silver", "homes", "build"]
const SERIES_TITLE := {"food": "粮食", "silver": "盐业", "homes": "民居", "build": "营建"}

@onready var rows: VBoxContainer = %Rows


func _ready() -> void:
	build_gallery()
	if "--capture" in OS.get_cmdline_user_args():
		capture_and_quit()


func build_gallery() -> void:
	for series_id in SERIES_ORDER:
		rows.add_child(_build_row(series_id))


func _build_row(series_id: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(_build_series_label(series_id))
	for level in range(1, 6):
		var card := ASSET_CARD_SCENE.instantiate() as AssetCard
		row.add_child(card)
		card.apply(series_id, level)
	return row


func _build_series_label(series_id: String) -> Label:
	var label := Label.new()
	label.text = SERIES_TITLE[series_id]
	label.custom_minimum_size = Vector2(56.0, 0.0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.82, 0.86, 0.78))
	return label


func capture_and_quit() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://card_gallery.png")
	image.save_png(path)
	print("[capture] ", path)
	get_tree().quit()
