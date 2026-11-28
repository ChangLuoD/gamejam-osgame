class_name CellView
extends Control
## 单格绘制。一个格子只负责画自己：地面、贴图、边框、血条、角标。
## 不自持游戏数据，由 WorldMap 或视图层通过下面的 show_* 方法推送。

const GROUND_COLOR := {
	GridSpec.Kind.BOARD: Color(0.09, 0.12, 0.08, 0.42),
	GridSpec.Kind.RING: Color(0.09, 0.12, 0.08, 0.10),
	GridSpec.Kind.WALL: Color(0.09, 0.12, 0.08, 0.00),
	GridSpec.Kind.FIELD: Color(0.09, 0.12, 0.08, 0.05),
}

const BORDER_COLOR := {
	GridSpec.Kind.BOARD: Color(0.95, 0.89, 0.72, 0.34),
	GridSpec.Kind.RING: Color(0.95, 0.89, 0.72, 0.12),
	GridSpec.Kind.WALL: Color(0.95, 0.89, 0.72, 0.10),
	GridSpec.Kind.FIELD: Color(0.95, 0.89, 0.72, 0.10),
}
const SELECTED_COLOR := Color(0.95, 0.72, 0.30, 0.95)
const HEALTH_BACK_COLOR := Color(0.0, 0.0, 0.0, 0.65)
const HEALTH_FILL_COLOR := Color(0.90, 0.42, 0.32)
const CAPTION_BACK_COLOR := Color(0.06, 0.10, 0.08, 0.72)
const CAPTION_PADDING := Vector2(8.0, 4.0)

var cell := Vector2i.ZERO
var kind: GridSpec.Kind = GridSpec.Kind.RING

var _art_texture: Texture2D = null
var _caption := ""
var _caption_color := Color(1.0, 0.95, 0.85, 0.9)
var _badge_text := ""
var _health_ratio := -1.0
var _selected := false


func configure(cell_coordinate: Vector2i) -> void:
	cell = cell_coordinate
	kind = GridSpec.kind_of(cell_coordinate)
	queue_redraw()


func show_building(series_id: String, rank: int) -> void:
	_art_texture = ArtLibrary.building(series_id, rank)
	queue_redraw()


func show_wall(level: int, health_ratio: float) -> void:
	_art_texture = ArtLibrary.gate() if cell.y == ArtLibrary.GATE_ROW \
			else ArtLibrary.wall_segment(cell.y)
	_badge_text = str(level)
	_health_ratio = clampf(health_ratio, 0.0, 1.0)
	queue_redraw()


func show_caption(text: String, color := Color(1.0, 0.95, 0.85, 0.9)) -> void:
	_caption = text
	_caption_color = color
	queue_redraw()


func clear_visuals() -> void:
	_art_texture = null
	_caption = ""
	_badge_text = ""
	_health_ratio = -1.0
	queue_redraw()


func set_selected(value: bool) -> void:
	_selected = value
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, GROUND_COLOR[kind])
	if _art_texture != null:
		draw_texture_rect(_art_texture, bounds, false)
	draw_rect(bounds, BORDER_COLOR[kind], false, 1.0)
	if _health_ratio >= 0.0:
		_draw_health_bar()
	if not _badge_text.is_empty():
		_draw_badge()
	if not _caption.is_empty():
		_draw_caption()
	if _selected:
		draw_rect(bounds, SELECTED_COLOR, false, 2.0)


func _draw_health_bar() -> void:
	var bar_height := 4.0
	var back_rect := Rect2(
		Vector2(2.0, size.y - bar_height - 2.0),
		Vector2(size.x - 4.0, bar_height))
	draw_rect(back_rect, HEALTH_BACK_COLOR)
	var fill_rect := Rect2(back_rect.position, Vector2(back_rect.size.x * _health_ratio, bar_height))
	draw_rect(fill_rect, HEALTH_FILL_COLOR)


func _draw_badge() -> void:
	var font := ThemeDB.fallback_font
	var font_size := 12
	var text_size := font.get_string_size(_badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pill_rect := Rect2(Vector2(3.0, 3.0), text_size + Vector2(8.0, 4.0))
	draw_rect(pill_rect, CAPTION_BACK_COLOR)
	var baseline := Vector2(pill_rect.position.x + 4.0, pill_rect.end.y - 3.0)
	draw_string(font, baseline, _badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size,
			Color(0.98, 0.90, 0.70))


func _draw_caption() -> void:
	var font := ThemeDB.fallback_font
	var font_size := 13
	var text_size := font.get_string_size(_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pill_size := text_size + CAPTION_PADDING * 2.0
	var pill_rect := Rect2(
		Vector2((size.x - pill_size.x) * 0.5, (size.y - pill_size.y) * 0.5),
		pill_size)
	draw_rect(pill_rect, CAPTION_BACK_COLOR)
	var baseline := Vector2(pill_rect.position.x + CAPTION_PADDING.x, pill_rect.end.y - CAPTION_PADDING.y - 1.0)
	draw_string(font, baseline, _caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _caption_color)
