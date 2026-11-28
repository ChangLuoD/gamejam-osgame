extends SceneTree
## 无头自检：网格坐标与规则配置。
## 用法：godot --headless --path <项目目录> --script res://tests/grid_check.gd

var _failures: Array[String] = []


func _initialize() -> void:
	_check_grid()
	_check_rules()
	_check_art()
	_report()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _check_grid() -> void:
	for error in GridSpec.self_check():
		_failures.append(error)

	_expect(GridSpec.CELL_COUNT == 128, "总格数应为 128")
	_expect(GridSpec.is_board(Vector2i(2, 1)), "(2,1) 应为棋盘格")
	_expect(GridSpec.is_board(Vector2i(7, 6)), "(7,6) 应为棋盘格")
	_expect(not GridSpec.is_board(Vector2i(1, 3)), "(1,3) 应为环带")
	_expect(not GridSpec.is_board(Vector2i(8, 3)), "(8,3) 应为城墙")
	_expect(GridSpec.is_field(Vector2i(9, 0)), "(9,0) 应为战场")
	_expect(GridSpec.landmark(Vector2i(5, 0)) == "北通市楼", "北通市楼位置错误")
	_expect(GridSpec.landmark(Vector2i(5, 7)) == "南迎川楼", "南迎川楼位置错误")
	_expect(GridSpec.landmark(Vector2i(1, 4)) == "西镇山楼", "西镇山楼位置错误")
	_expect(GridSpec.landmark(Vector2i(9, 0)) == "东瓮城", "东瓮城位置错误")

	var infra := GridSpec.default_infrastructure()
	var civil := infra.filter(func(c): return c["type"] == "civil")
	var culture_cells := infra.filter(func(c): return c["type"] == "culture")
	var economy := infra.filter(func(c): return c["type"] == "economy")
	_expect(civil.size() == 8, "民营基建应为 8 格")
	_expect(culture_cells.size() == 6, "文化基建应为 6 格")
	_expect(economy.size() == 6, "经济基建应为 6 格")

	for entry in infra:
		_expect(GridSpec.is_ring(entry["cell"]), "基建 %s 不在环带上" % entry["id"])

	_expect(GridSpec.unit_cell(1, 1) == Vector2i(9, 0), "u(1,1) 应贴墙于 (9,0)")
	_expect(GridSpec.unit_cell(GridSpec.FIELD_DEPTH, GridSpec.LANES) == Vector2i(15, 7),
			"u(%d,8) 应在远端 (15,7)" % GridSpec.FIELD_DEPTH)
	print("[grid] 128 格：棋盘 %d / 城墙 %d / 战场 %d / 环带 %d" % [
		GridSpec.BOARD_CELLS, GridSpec.WALL_SEGMENTS,
		GridSpec.FIELD_DEPTH * GridSpec.LANES, infra.size(),
	])


func _check_rules() -> void:
	var rules := RuleConfig.make_default()
	_expect(rules.total_turns() == 156, "总回合数应为 156，实得 %d" % rules.total_turns())
	_expect(rules.initial["food"] == 50, "开局粮食应为 50")
	_expect(rules.initial["workers"] == 8, "开局劳作应为 8")
	_expect(rules.initial["housing"] == 18, "开局人口上限应为 18")
	_expect(rules.skills.size() == 15, "技能应为 15 项，实有 %d" % rules.skills.size())
	_expect(rules.waves.size() == 3, "入侵应为 3 轮")
	_expect(rules.skill_cost("sortie-3") == 40, "3 级出兵费用应为 40")
	_expect(rules.wall_hp(1) == 5 and rules.wall_hp(5) == 25, "城墙血量表错误")
	_expect(rules.wall_armor(1) == 1 and rules.wall_armor(4) == 2, "城墙护甲曲线错误")
	_expect(rules.upgrade_cost(0) == 3 and rules.upgrade_cost(4) == 160, "工程升级费用表错误")
	_expect(rules.enemy_hp(5) == 50 and rules.enemy_attack(5) == 10, "五级敌军数值错误")
	_expect(rules.militia_hp(3) == 40 and rules.militia_attack(3) == 8, "三级民兵数值错误")
	_expect(rules.is_compatible("yongchang-1.7.0"), "版本判定错误")
	print("[rules] v%s，%d 回合，%d 项技能，%d 轮入侵" % [
		RuleConfig.VERSION, rules.total_turns(), rules.skills.size(), rules.waves.size(),
	])


func _check_art() -> void:
	var expected := [
		"res://assets/art/map/farm_01.png",
		"res://assets/art/map/salt_05.png",
		"res://assets/art/map/house_03.png",
		"res://assets/art/map/build_02.png",
		"res://assets/art/map/backdrop.png",
		"res://assets/art/map/wall/gate.png",
		"res://assets/art/ui/topbar.png",
	]
	for path in expected:
		_expect(FileAccess.file_exists(path), "缺少素材 %s" % path)
	print("[art] 关键素材检查完成")


func _report() -> void:
	if _failures.is_empty():
		print("\n检查通过。")
		quit(0)
		return
	print("\n发现 %d 处问题：" % _failures.size())
	for failure in _failures:
		print("  - ", failure)
	quit(1)
