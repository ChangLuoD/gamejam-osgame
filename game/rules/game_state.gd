class_name GameState
extends RefCounted
## 一局游戏的全部状态。纯数据，不引用任何节点。

const BOARD_CELLS := 36
const SERIES_ORDER := ["food", "silver", "homes", "build"]

var rules: RuleConfig
var turn := 0
var food := 0
var silver := 0
var culture := 0
var engineering := 0
var workers := 0
var housing := 0
var labor := 0
var food_misses := 0

## 36 格棋盘，空位为 null。
var board: Array = []

## 8 段城墙，每段 {level, hp}。
var walls: Array = []

## 20 格基建，每项 {id, type, cell, level}。
var infrastructure: Array = []

## 各系列的自然合成上限与最低生成等级。
var caps := {}
var floors := {}

var rng := RandomNumberGenerator.new()


static func create_default(seed_value := 1558) -> GameState:
	var state := GameState.new()
	state.rules = RuleConfig.make_default()
	var initial := state.rules.initial
	state.food = int(initial["food"])
	state.silver = int(initial["silver"])
	state.culture = int(initial["culture"])
	state.engineering = int(initial["engineering"])
	state.workers = int(initial["workers"])
	state.housing = int(initial["housing"])
	for series_id: String in SERIES_ORDER:
		state.caps[series_id] = 2
		state.floors[series_id] = 1
	state.board.resize(BOARD_CELLS)
	state.rng.seed = seed_value
	state._build_walls()
	state._build_infrastructure()
	state.deal_opening_cards()
	return state


func duplicate_state() -> GameState:
	var copy := GameState.new()
	copy.rules = rules
	copy.turn = turn
	copy.food = food
	copy.silver = silver
	copy.culture = culture
	copy.engineering = engineering
	copy.workers = workers
	copy.housing = housing
	copy.labor = labor
	copy.food_misses = food_misses
	copy.board = board.duplicate()
	copy.walls = walls.duplicate(true)
	copy.infrastructure = infrastructure.duplicate(true)
	copy.caps = caps.duplicate()
	copy.floors = floors.duplicate()
	copy.rng.seed = rng.seed
	copy.rng.state = rng.state
	return copy


func population() -> int:
	return workers


func move_food_cost() -> int:
	return int(ceil(workers * float(rules.economy["move_food"]) / 2.0))


func labor_gain_per_action() -> int:
	return int(ceil(workers / 2.0))


func empty_cells() -> Array[int]:
	var result: Array[int] = []
	for index in board.size():
		if board[index] == null:
			result.append(index)
	return result


## 按权重抽一张普通卡，连续 6 张非粮后强制出粮。
func draw_card() -> Card:
	var pity := int(rules.economy["food_pity"])
	if food_misses >= pity:
		food_misses = 0
		return Card.new("food", int(floors["food"]))

	var total_weight := 0.0
	for series_id: String in SERIES_ORDER:
		total_weight += float(rules.weights[series_id])
	var roll := rng.randf() * total_weight
	var picked: String = SERIES_ORDER[0]
	for series_id: String in SERIES_ORDER:
		roll -= float(rules.weights[series_id])
		if roll < 0.0:
			picked = series_id
			break
	food_misses = 0 if picked == "food" else food_misses + 1
	return Card.new(picked, int(floors[picked]))


func deal_opening_cards() -> void:
	var opening_weights: Dictionary = rules.cards
	for _count in int(rules.initial["card_count"]):
		var empty := empty_cells()
		if empty.is_empty():
			return
		var card := _draw_weighted(opening_weights)
		var safe: Array[int] = []
		for index in empty:
			if not _would_merge(index, card):
				safe.append(index)
		var pool: Array[int] = safe if not safe.is_empty() else empty
		board[pool[rng.randi_range(0, pool.size() - 1)]] = card


func _draw_weighted(weights: Dictionary) -> Card:
	var total_weight := 0.0
	for series_id: String in SERIES_ORDER:
		total_weight += float(weights.get(series_id, 0))
	var roll := rng.randf() * total_weight
	var picked: String = SERIES_ORDER[0]
	for series_id: String in SERIES_ORDER:
		roll -= float(weights.get(series_id, 0))
		if roll < 0.0:
			picked = series_id
			break
	return Card.new(picked, int(floors[picked]))


func _would_merge(index: int, card: Card) -> bool:
	board[index] = card
	var merged := BoardRules.component(board, index).size() >= 3
	board[index] = null
	return merged


func _build_walls() -> void:
	walls = []
	var level := int(rules.wall["initial_level"])
	for _segment in GridSpec.WALL_SEGMENTS:
		walls.append({"level": level, "hp": rules.wall_hp(level)})


func _build_infrastructure() -> void:
	infrastructure = []
	var initial_levels := {
		"civil": int(rules.infrastructure["civil_initial"]),
		"culture": int(rules.infrastructure["culture_initial"]),
		"economy": int(rules.infrastructure["economy_initial"]),
	}
	for entry in GridSpec.default_infrastructure():
		infrastructure.append({
			"id": entry["id"],
			"type": entry["type"],
			"cell": entry["cell"],
			"level": initial_levels[entry["type"]],
		})
