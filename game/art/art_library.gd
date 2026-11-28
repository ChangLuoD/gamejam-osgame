class_name ArtLibrary
extends RefCounted
## 素材路径的唯一出处。逻辑系列 id 与美术文件前缀在这里对齐。

const MAP_DIRECTORY := "res://assets/art/map/"
const WALL_DIRECTORY := "res://assets/art/map/wall/"

## 逻辑系列 → 美术文件前缀。
const SERIES_PREFIX := {
	"food": "farm",
	"silver": "salt",
	"homes": "house",
	"build": "build",
}

## 城防素材按行切好，按行号取用；R05 是城门，单独处理。
const WALL_FILES := [
	"segment_R01.png", "segment_R02.png", "segment_R03.png", "segment_R04.png",
	"segment_R06.png", "segment_R07.png", "segment_R08.png", "segment_R09.png",
]

const GATE_ROW := 4


static func building(series_id: String, rank: int) -> Texture2D:
	var prefix: String = SERIES_PREFIX.get(series_id, "")
	if prefix.is_empty() or rank < 1:
		return null
	var level := clampi(rank, 1, 5)
	return load("%s%s_%02d.png" % [MAP_DIRECTORY, prefix, level]) as Texture2D


static func wall_segment(row: int) -> Texture2D:
	var file_name: String = WALL_FILES[clampi(row, 0, WALL_FILES.size() - 1)]
	return load(WALL_DIRECTORY + file_name) as Texture2D


static func gate() -> Texture2D:
	return load(WALL_DIRECTORY + "gate.png") as Texture2D


static func backdrop() -> Texture2D:
	return load(MAP_DIRECTORY + "backdrop.png") as Texture2D
