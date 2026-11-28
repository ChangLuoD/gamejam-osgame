class_name BoardRules
extends RefCounted
## 6×6 棋盘上的纯查询：邻接、连通块、单卡价值。不改状态。

const BOARD_SIZE := 6
const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0),
]


static func are_neighbors(first_index: int, second_index: int) -> bool:
	return neighbors(first_index).has(second_index)


static func neighbors(index: int) -> Array[int]:
	@warning_ignore("integer_division")
	var row := index / BOARD_SIZE
	var column := index % BOARD_SIZE
	var result: Array[int] = []
	for offset: Vector2i in NEIGHBOR_OFFSETS:
		var next_row := row + offset.y
		var next_column := column + offset.x
		if next_row < 0 or next_row >= BOARD_SIZE or next_column < 0 or next_column >= BOARD_SIZE:
			continue
		result.append(next_row * BOARD_SIZE + next_column)
	return result


## 从锚点出发，取同系列同等级的四向连通块。
static func component(board: Array, anchor_index: int) -> Array[int]:
	var start: Card = board[anchor_index]
	if start == null:
		return []
	var queue: Array[int] = [anchor_index]
	var visited := {anchor_index: true}
	var cursor := 0
	while cursor < queue.size():
		for neighbor_index in neighbors(queue[cursor]):
			if visited.has(neighbor_index):
				continue
			var other: Card = board[neighbor_index]
			if other != null and start.is_same_kind(other):
				visited[neighbor_index] = true
				queue.append(neighbor_index)
		cursor += 1
	return queue


static func card_value(card: Card, rules: RuleConfig) -> int:
	return card.rank * int(rules.card_values[card.series])


static func highest_rank(board: Array, cells: Array[int]) -> int:
	var highest := 0
	for index in cells:
		highest = maxi(highest, (board[index] as Card).rank)
	return highest
