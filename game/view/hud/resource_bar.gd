class_name ResourceBar
extends PanelContainer
## 顶部资源条。只显示状态，不参与规则。

const FIELDS := [
	{"key": "food", "label": "粮"},
	{"key": "silver", "label": "银"},
	{"key": "culture", "label": "文化"},
	{"key": "engineering", "label": "工程"},
	{"key": "labor", "label": "劳作点"},
	{"key": "workers", "label": "人口"},
	{"key": "turn", "label": "回合"},
]

const CAPTION_COLOR := Color(0.66, 0.73, 0.66)
const VALUE_COLOR := Color(0.96, 0.93, 0.82)

var _value_labels: Dictionary = {}


func _ready() -> void:
	build()


func build() -> void:
	add_theme_stylebox_override("panel", _build_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	add_child(row)
	for field: Dictionary in FIELDS:
		row.add_child(_build_field(field))


func _build_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.10, 0.09, 0.88)
	style.border_color = Color(0.85, 0.78, 0.58, 0.32)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _build_field(field: Dictionary) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)

	var caption := Label.new()
	caption.text = field["label"]
	caption.add_theme_font_size_override("font_size", 11)
	caption.add_theme_color_override("font_color", CAPTION_COLOR)
	column.add_child(caption)

	var value := Label.new()
	value.text = "0"
	value.add_theme_font_size_override("font_size", 19)
	value.add_theme_color_override("font_color", VALUE_COLOR)
	column.add_child(value)

	_value_labels[field["key"]] = value
	return column


func show_state(state: GameState) -> void:
	_set_value("food", state.food)
	_set_value("silver", state.silver)
	_set_value("culture", state.culture)
	_set_value("engineering", state.engineering)
	_set_value("labor", state.labor)
	_set_value("workers", state.workers)
	_set_value("turn", state.turn + 1)


func _set_value(key: String, amount: int) -> void:
	var label: Label = _value_labels.get(key)
	if label != null:
		label.text = str(amount)
