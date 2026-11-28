class_name Card
extends RefCounted
## 一张普通资产卡。只记系列与等级，资源值由规则现算，不缓存。

var series: String
var rank: int


func _init(card_series: String = "food", card_rank: int = 1) -> void:
	series = card_series
	rank = card_rank


func is_same_kind(other: Card) -> bool:
	return other != null and other.series == series and other.rank == rank


func describe() -> String:
	return "%s %d" % [series, rank]
