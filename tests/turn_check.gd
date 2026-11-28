extends SceneTree
## 无头验证回合结算：一次移动引发的连锁合成必须逐段产出步骤。
## 用法：godot --headless --path <项目目录> --script res://tests/turn_check.gd

var _failures: Array[String] = []


func _initialize() -> void:
	_check_single_merge()
	_check_cascade()
	_check_rejects()
	_check_random_play()
	_report()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _blank_state() -> GameState:
	var state := GameState.create_default(0)
	for index in state.board.size():
		state.board[index] = null
	state.labor = 0
	state.food_misses = 0
	return state


func _check_single_merge() -> void:
	var state := _blank_state()
	state.board[0] = Card.new("food", 1)
	state.board[1] = Card.new("food", 1)
	state.board[8] = Card.new("food", 1)

	var result := TurnResolver.resolve_move(state, 8, 2)
	_expect(result.ok, "普通合成应当成功：%s" % result.error)
	if not result.ok:
		return

	var merges := result.steps.filter(func(step): return step.kind == TurnStep.MERGE)
	_expect(merges.size() == 1, "应当只产生 1 段合成，实得 %d" % merges.size())
	_expect(result.state.board[2] != null, "合成结果应落在锚点 2")
	if result.state.board[2] != null:
		_expect(result.state.board[2].rank == 2, "结果等级应为 2")
	_expect(result.state.food == 55, "粮食应为 50-4+9=55，实得 %d" % result.state.food)
	_expect(result.state.culture == 2, "文化应为 2，实得 %d" % result.state.culture)
	_expect(result.state.turn == 1, "回合应推进到 1")
	print("[single] 步骤 %d，粮 %d，文化 %d" % [
		result.steps.size(), result.state.food, result.state.culture,
	])


func _check_cascade() -> void:
	var state := _blank_state()
	state.board[0] = Card.new("food", 1)
	state.board[1] = Card.new("food", 1)
	state.board[8] = Card.new("food", 1)
	state.board[3] = Card.new("food", 2)
	state.board[4] = Card.new("food", 2)

	var result := TurnResolver.resolve_move(state, 8, 2)
	_expect(result.ok, "连锁合成应当成功：%s" % result.error)
	if not result.ok:
		return

	var merges := result.steps.filter(func(step): return step.kind == TurnStep.MERGE)
	_expect(merges.size() == 2, "应当连播 2 段合成，实得 %d" % merges.size())
	_expect(result.state.food == 73, "粮食应为 50-4+9+18=73，实得 %d" % result.state.food)
	_expect(result.state.culture == 4, "文化应为 4，实得 %d" % result.state.culture)
	if result.state.board[2] != null:
		_expect(result.state.board[2].rank == 2, "封顶后结果应停在 2 级")
	print("[cascade] 步骤 %d（其中合成 %d），粮 %d，文化 %d" % [
		result.steps.size(), merges.size(), result.state.food, result.state.culture,
	])


func _check_rejects() -> void:
	var state := _blank_state()
	state.board[0] = Card.new("food", 1)
	var far_away := TurnResolver.resolve_move(state, 0, 20)
	_expect(not far_away.ok, "不相邻的交换应被拒绝")

	state.food = 0
	var no_food := TurnResolver.resolve_move(state, 0, 1)
	_expect(not no_food.ok, "粮食不足应被拒绝")
	print("[reject] 非法操作已拦截")


func _check_random_play() -> void:
	var state := GameState.create_default(4242)
	for _turn in 160:
		if state.food < state.move_food_cost():
			break
		var moves := _legal_moves(state)
		if moves.is_empty():
			break
		var picked: Array = moves[state.rng.randi_range(0, moves.size() - 1)]
		var result := TurnResolver.resolve_move(state, picked[0], picked[1])
		if not result.ok:
			_failures.append("随机局第 %d 回合被拒：%s" % [state.turn, result.error])
			return
		state = result.state

	_expect(state.turn > 0, "随机局应当推进若干回合")
	_expect(state.food >= 0, "粮食不应为负")
	_expect(state.culture >= 0, "文化不应为负")
	for index in state.board.size():
		var card: Card = state.board[index]
		if card != null:
			_expect(card.rank >= 1 and card.rank <= 5, "卡片等级越界：%d" % card.rank)
	print("[random] 推进 %d 回合，粮 %d，文化 %d，占用 %d 格" % [
		state.turn, state.food, state.culture, GameState.BOARD_CELLS - state.empty_cells().size(),
	])


func _legal_moves(state: GameState) -> Array:
	var moves: Array = []
	for index in state.board.size():
		if state.board[index] == null:
			continue
		for neighbor in BoardRules.neighbors(index):
			moves.append([index, neighbor])
	return moves


func _report() -> void:
	if _failures.is_empty():
		print("\n结算检查通过。")
		quit(0)
		return
	print("\n发现 %d 处问题：" % _failures.size())
	for failure in _failures:
		print("  - ", failure)
	quit(1)
