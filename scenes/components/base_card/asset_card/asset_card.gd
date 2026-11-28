@tool
class_name AssetCard
extends BaseCard
## 普通资产卡。给定系列与等级就自动取地块贴图、系列底色和提示文字。
## 刻意不碰父类的 icon / card_name 属性，避免 setter 与 _refresh 互相递归。

const SERIES_ACCENT := {
	"food": Color(0.39, 0.55, 0.32),
	"silver": Color(0.40, 0.61, 0.66),
	"homes": Color(0.68, 0.47, 0.34),
	"build": Color(0.45, 0.50, 0.58),
}

const SERIES_TITLE := {
	"food": "粮食",
	"silver": "盐业",
	"homes": "民居",
	"build": "营建",
}

const FALLBACK_ACCENT := Color(0.5, 0.5, 0.5)

@export var series_id: String = "food":
	set(value):
		series_id = value
		_refresh()


func apply(next_series: String, next_level: int) -> void:
	series_id = next_series
	card_level = next_level


func _refresh() -> void:
	if not is_node_ready():
		return
	card_icon.texture = ArtLibrary.building(series_id, card_level)
	level_label.text = Tools.int_to_roman_numerals_string(card_level)
	tooltip_text = "%s · %s级" % [
		SERIES_TITLE.get(series_id, series_id),
		Tools.int_to_roman_numerals_string(card_level),
	]
	_apply_accent_color(SERIES_ACCENT.get(series_id, FALLBACK_ACCENT))
