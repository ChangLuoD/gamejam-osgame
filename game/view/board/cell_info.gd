class_name CellInfo
extends RefCounted
## 把一格翻译成给人看的几行字。只读状态，不改任何东西。

const SERIES_NAMES := {"food": "粮食", "silver": "盐业", "homes": "民居", "build": "营建"}
const INFRA_NAMES := {"civil": "民营", "culture": "文化", "economy": "经济"}


static func describe(state: GameState, cell: Vector2i) -> String:
	match GridSpec.kind_of(cell):
		GridSpec.Kind.BOARD:
			return _describe_board(state, cell)
		GridSpec.Kind.WALL:
			return _describe_wall(state, cell)
		GridSpec.Kind.FIELD:
			return _describe_field(cell)
		GridSpec.Kind.RING:
			return _describe_ring(state, cell)
	return ""


static func _describe_board(state: GameState, cell: Vector2i) -> String:
	var index := GridSpec.board_index(cell)
	var where := "第 %d 行 第 %d 列" % [cell.y + 1, cell.x + 1]
	var card: Card = state.board[index]
	if card == null:
		return "空地\n%s" % where
	var value := card.rank * int(state.rules.card_values[card.series])
	return "%s %s 级\n%s\n单卡价值 %d" % [
		SERIES_NAMES.get(card.series, card.series),
		Tools.int_to_roman_numerals_string(card.rank),
		where,
		value,
	]


static func _describe_wall(state: GameState, cell: Vector2i) -> String:
	var segment := cell.y
	if segment >= state.walls.size():
		return "城墙"
	var wall: Dictionary = state.walls[segment]
	var level := int(wall["level"])
	return "城墙 · 第 %d 段\n等级 %s\n城防 %d / %d" % [
		segment + 1,
		Tools.int_to_roman_numerals_string(level),
		int(wall["hp"]),
		state.rules.wall_hp(level),
	]


static func _describe_field(cell: Vector2i) -> String:
	var unit_position := GridSpec.cell_to_unit(cell)
	return "战场\n通道 %d · 纵深 %d" % [unit_position.y, unit_position.x]


static func _describe_ring(state: GameState, cell: Vector2i) -> String:
	for entry in state.infrastructure:
		if entry["cell"] == cell:
			return "%s基建\n等级 %d" % [INFRA_NAMES.get(entry["type"], entry["type"]), int(entry["level"])]
	var landmark := GridSpec.landmark(cell)
	if not landmark.is_empty():
		return landmark
	if cell.x == GridSpec.SCENERY_COL:
		return "河岸"
	return "空地"
