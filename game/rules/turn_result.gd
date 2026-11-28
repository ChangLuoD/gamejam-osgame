class_name TurnResult
extends RefCounted
## 一次行动的结果：成功时带新状态与可播放的步骤列表，失败时只带原因。

var ok := true
var error := ""
var state: GameState = null
var steps: Array[TurnStep] = []


static func failed(message: String) -> TurnResult:
	var result := TurnResult.new()
	result.ok = false
	result.error = message
	return result


static func success(next_state: GameState, turn_steps: Array[TurnStep]) -> TurnResult:
	var result := TurnResult.new()
	result.state = next_state
	result.steps = turn_steps
	return result
