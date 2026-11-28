class_name BoardAnimator
extends RefCounted
## 把 TurnStep 翻译成 tween 动画。卡片节点归 BoardLayer 管，这里只借用。

const SWAP_TIME := 0.16
const MERGE_FLY_TIME := 0.18
const MERGE_POP_TIME := 0.22
const SPAWN_TIME := 0.2

var _layer: BoardLayer


func _init(layer: BoardLayer) -> void:
	_layer = layer


## 一段一段播：每段播完才轮到下一段，所以连锁合成会连续出动画。
func play_steps(steps: Array[TurnStep]) -> void:
	for step in steps:
		match step.kind:
			TurnStep.SWAP:
				await play_swap(step)
			TurnStep.MERGE:
				await play_merge(step)
			TurnStep.SPAWN:
				await play_spawn(step)


func play_swap(step: TurnStep) -> void:
	var moving: AssetCard = _layer.cards.get(step.from_index)
	var displaced: AssetCard = _layer.cards.get(step.to_index)
	var tween := _layer.create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if moving != null:
		tween.tween_property(moving, "position", _layer.card_position(step.to_index), SWAP_TIME)
		tween.tween_property(moving, "scale", Vector2.ONE, SWAP_TIME)
	if displaced != null:
		tween.tween_property(displaced, "position", _layer.card_position(step.from_index), SWAP_TIME)
	await tween.finished

	_layer.cards.erase(step.from_index)
	_layer.cards.erase(step.to_index)
	if moving != null:
		_layer.cards[step.to_index] = moving
	if displaced != null:
		_layer.cards[step.from_index] = displaced


func play_merge(step: TurnStep) -> void:
	var target := _layer.card_position(step.anchor_index)
	var anchor_node: AssetCard = _layer.cards.get(step.anchor_index)
	var flying: Array[AssetCard] = []
	for index in step.cells:
		if index == step.anchor_index:
			continue
		var node: AssetCard = _layer.cards.get(index)
		if node == null:
			continue
		flying.append(node)
		_layer.cards.erase(index)

	var tween := _layer.create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for node in flying:
		tween.tween_property(node, "position", target, MERGE_FLY_TIME)
		tween.tween_property(node, "scale", Vector2(0.25, 0.25), MERGE_FLY_TIME)
		tween.tween_property(node, "modulate:a", 0.0, MERGE_FLY_TIME)
	await tween.finished
	for node in flying:
		node.queue_free()

	if anchor_node != null:
		anchor_node.apply(step.series, step.result_rank)
		await pop_card(anchor_node)


func pop_card(node: AssetCard) -> void:
	node.scale = Vector2(1.22, 1.22)
	node.modulate = Color(1.6, 1.5, 1.15, 1.0)
	var tween := _layer.create_tween().set_parallel(true)
	tween.tween_property(node, "scale", Vector2.ONE, MERGE_POP_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate", Color.WHITE, MERGE_POP_TIME)
	await tween.finished


func play_spawn(step: TurnStep) -> void:
	var node := _layer.create_card_node(step.to_index, step.series, step.result_rank)
	_layer.cards[step.to_index] = node
	node.scale = Vector2(0.3, 0.3)
	node.modulate.a = 0.0
	var tween := _layer.create_tween().set_parallel(true)
	tween.tween_property(node, "scale", Vector2.ONE, SPAWN_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate:a", 1.0, SPAWN_TIME * 0.6)
	await tween.finished
