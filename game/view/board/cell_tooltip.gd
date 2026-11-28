class_name CellTooltip
extends PanelContainer
## 格子说明浮层。只负责显示文字，计时和内容由 BoardLayer 决定。

const TEXT_COLOR := Color(0.95, 0.92, 0.83)
const POINTER_OFFSET := Vector2(18.0, 18.0)

var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	visible = false
	add_theme_stylebox_override("panel", _build_style())
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", TEXT_COLOR)
	add_child(_label)


func _build_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.09, 0.08, 0.94)
	style.border_color = Color(0.85, 0.78, 0.56, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	return style


func show_text(text: String, pointer: Vector2) -> void:
	_label.text = text
	visible = true
	reset_size()
	var target := pointer + POINTER_OFFSET
	var host := get_parent() as Control
	if host != null:
		target.x = clampf(target.x, 0.0, maxf(0.0, host.size.x - size.x))
		target.y = clampf(target.y, 0.0, maxf(0.0, host.size.y - size.y))
	position = target


func hide_tooltip() -> void:
	visible = false
