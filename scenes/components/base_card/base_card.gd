@tool
class_name BaseCard
extends PanelContainer
## 方形资产卡：底色按系列着色，中间是地块贴图，右下角罗马数字等级。
## 只管显示与点击，不认识任何游戏规则。

signal card_pressed(card: BaseCard)

const LEVEL_MINIMUM := 1
const LEVEL_MAXIMUM := 5
const BACKGROUND_ALPHA := 0.42
const BORDER_LIGHTEN := 0.32

@export var icon: Texture2D:
	set(value):
		icon = value
		_refresh()

@export_range(LEVEL_MINIMUM, LEVEL_MAXIMUM) var card_level: int = 1:
	set(value):
		card_level = clampi(value, LEVEL_MINIMUM, LEVEL_MAXIMUM)
		_refresh()

@export var card_name: String = "":
	set(value):
		card_name = value
		_refresh()

@export var accent: Color = Color(0.39, 0.55, 0.32):
	set(value):
		accent = value
		_refresh()

@onready var card_icon: TextureRect = %CardIcon
@onready var level_label: Label = %LevelLabel


func _ready() -> void:
	gui_input.connect(_on_gui_input)
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	card_icon.texture = icon
	level_label.text = Tools.int_to_roman_numerals_string(card_level)
	tooltip_text = card_name
	_apply_accent()


func _apply_accent() -> void:
	_apply_accent_color(accent)


func _apply_accent_color(color: Color) -> void:
	var panel_style := get_theme_stylebox("panel") as StyleBoxFlat
	if panel_style == null:
		return
	panel_style.bg_color = Color(color, BACKGROUND_ALPHA)
	panel_style.border_color = Color(color.lightened(BORDER_LIGHTEN), 0.8)


func _on_gui_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton:
		return
	var mouse_event := event as InputEventMouseButton
	if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
		card_pressed.emit(self)
