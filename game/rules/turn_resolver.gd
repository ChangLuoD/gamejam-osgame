class_name TurnResolver
extends RefCounted
## 回合结算。输入旧状态与一次移动，输出新状态和按顺序排列的步骤。
## 合成是一段一段算的：每合完一次立刻重查锚点，能继续合就再出一段，视图层逐段播放。

const MAX_CASCADE := 100


static func resolve_move(state: GameState, from_index: int, to_index: int) -> TurnResult:
	if not BoardRules.are_neighbors(from_index, to_index):
		return TurnResult.failed("只能与上下左右相邻的格子交换")
	if state.board[from_index] == null:
		return TurnResult.failed("这张牌已经不在棋盘上")

	var food_cost := state.move_food_cost()
	if state.food < food_cost:
		return TurnResult.failed("粮食不足，本回合需要 %d" % food_cost)

	var steps: Array[TurnStep] = []
	var next := state.duplicate_state()
	next.turn += 1
	next.food -= food_cost

	var moving_card: Card = next.board[from_index]
	next.board[from_index] = next.board[to_index]
	next.board[to_index] = moving_card
	steps.append(TurnStep.swap(from_index, to_index))

	next.labor += next.labor_gain_per_action()

	resolve_cascade(next, to_index, steps)
	resolve_cascade(next, from_index, steps)
	spawn_from_labor(next, steps)
	settle_every_cell(next, steps)
	apply_supply(next)

	return TurnResult.success(next, steps)


## 每 supply_every 回合生产一次，随后扣口粮；不够就饿死人。
static func apply_supply(state: GameState) -> void:
	var economy := state.rules.economy
	var period := int(economy["supply_every"])
	if period <= 0 or state.turn % period != 0:
		return

	var food_income := int(economy["supply_food"])
	var silver_income := int(economy["supply_silver"])
	if state.workers < int(economy["min_workers"]):
		food_income = int(floor(food_income * float(economy["low_worker_factor"])))
		silver_income = 0
	state.food += food_income
	state.silver += silver_income

	var ration := int(ceil(state.workers / float(economy["people_per_food"])))
	if state.food >= ration:
		state.food -= ration
		return

	var shortage := ration - state.food
	state.food = 0
	var deaths := int(ceil(shortage / float(economy["hunger_per_death"])))
	state.workers = maxi(0, state.workers - deaths)


## 反复检查同一个锚点，直到它不再构成三连。
static func resolve_cascade(state: GameState, anchor_index: int, steps: Array[TurnStep]) -> void:
	for _guard in MAX_CASCADE:
		var cells := BoardRules.component(state.board, anchor_index)
		if cells.size() < 3:
			return
		apply_merge(state, cells, anchor_index, steps)


static func apply_merge(state: GameState, cells: Array[int], anchor_index: int,
		steps: Array[TurnStep]) -> void:
	var series: String = (state.board[anchor_index] as Card).series
	var highest := BoardRules.highest_rank(state.board, cells)

	var base_value := 0
	for index in cells:
		base_value += BoardRules.card_value(state.board[index], state.rules)

	var cap := int(state.caps[series])
	var result_rank := maxi(highest, mini(5, mini(highest + 1, cap)))

	var gain := base_value
	if series == "homes":
		gain = mini(gain, maxi(0, state.housing - state.population()))

	for index in cells:
		state.board[index] = null
	state.board[anchor_index] = Card.new(series, result_rank)

	_apply_gain(state, series, gain)

	var culture_gain := result_rank * int(state.rules.culture["merge_per_rank"])
	state.culture += culture_gain

	steps.append(TurnStep.merge(cells, anchor_index, series, highest, result_rank, gain, culture_gain))


static func spawn_from_labor(state: GameState, steps: Array[TurnStep]) -> void:
	var cost := int(state.rules.labor["points_per_tile"])
	while state.labor >= cost:
		var empty := state.empty_cells()
		if empty.is_empty():
			return
		var index: int = empty[state.rng.randi_range(0, empty.size() - 1)]
		var card := state.draw_card()
		state.board[index] = card
		state.labor -= cost
		steps.append(TurnStep.spawn(index, card.series, card.rank))


static func settle_every_cell(state: GameState, steps: Array[TurnStep]) -> void:
	for index in GameState.BOARD_CELLS:
		resolve_cascade(state, index, steps)


static func _apply_gain(state: GameState, series: String, gain: int) -> void:
	match series:
		"food":
			state.food += gain
		"silver":
			state.silver += gain
		"homes":
			state.workers += gain
		"build":
			state.engineering += gain
