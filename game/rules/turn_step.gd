class_name TurnStep
extends RefCounted
## 一次回合里的单个可动画步骤。视图层按顺序播放，不读 GameState。

const SWAP := "swap"
const MERGE := "merge"
const SPAWN := "spawn"

var kind := SWAP
var from_index := -1
var to_index := -1
var cells: Array[int] = []
var anchor_index := -1
var series := ""
var source_rank := 0
var result_rank := 0
var gain := 0
var culture_gain := 0


static func swap(from_cell: int, to_cell: int) -> TurnStep:
	var step := TurnStep.new()
	step.kind = SWAP
	step.from_index = from_cell
	step.to_index = to_cell
	return step


static func merge(merged_cells: Array[int], anchor: int, merged_series: String,
		highest_rank: int, new_rank: int, resource_gain: int, gained_culture: int) -> TurnStep:
	var step := TurnStep.new()
	step.kind = MERGE
	step.cells = merged_cells
	step.anchor_index = anchor
	step.series = merged_series
	step.source_rank = highest_rank
	step.result_rank = new_rank
	step.gain = resource_gain
	step.culture_gain = gained_culture
	return step


static func spawn(cell_index: int, spawned_series: String, spawned_rank: int) -> TurnStep:
	var step := TurnStep.new()
	step.kind = SPAWN
	step.to_index = cell_index
	step.series = spawned_series
	step.result_rank = spawned_rank
	return step
