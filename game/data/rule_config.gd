class_name RuleConfig
extends Resource
## 本局规则配置，与 H5 v1.7.0 的 DEFAULT_RULES 一一对应。
##
## 刻意用字典而不是成堆的 @export 字段：数值在代码里定义、随版本走，
## 存档只记 VERSION 和 seed，读出时对不上版本就拒绝载入。
## 所有调试与平衡改动都落在这个文件里，规则层不接受散落的魔法数字。

const VERSION := "yongchang-1.7.0"

var calendar := {
	"turns_per_year": 48,
	"start_year": 1558,
	"start_month": 10,
	"end_year": 1561,
	"end_month": 12,
}

var initial := {
	"food": 50,
	"silver": 24,
	"culture": 0,
	"engineering": 0,
	"workers": 8,
	"housing": 18,
	"guards": 0,
	"guard_lane": 2,
	"card_count": 8,
}

## 开局在棋盘上预置的各系列卡数。
var cards := {"food": 4, "silver": 2, "homes": 1, "build": 2}

## 随机生成时的系列权重。
var weights := {"food": 30, "silver": 22, "homes": 10, "build": 18}

## 每张参与卡贡献的资源值 = 等级 × 该系列系数。
var card_values := {"food": 3, "silver": 1, "homes": 1, "build": 1}

var labor := {"points_per_tile": 5, "merge_divisor": 2}

var economy := {
	"move_food": 1,
	"food_pity": 6,
	"supply_every": 3,
	"supply_food": 2,
	"supply_silver": 1,
	"min_workers": 8,
	"low_worker_factor": 0.5,
	"people_per_food": 10,
	"army_per_food": 5,
	"hunger_per_death": 2,
}

var infrastructure := {
	"civil_initial": 0,
	"culture_initial": 0,
	"economy_initial": 0,
	"upgrade_costs": [3, 8, 20, 50, 160],
	"civil_per_level": 2,
	"culture_per_level": 1,
	"economy_per_level": 1,
	"level_caps": [5, 5, 5, 5, 5],
}

var wall := {
	"initial_level": 1,
	"hp": [5, 8, 12, 18, 25],
	"repair_hp_per_point": 1,
	"capacities": [1, 3, 3, 5, 5],
	"grades": [1, 1, 2, 2, 3],
	"armor_base": 1,
	"armor_every": 3,
	"armor_per_step": 1,
}

var military := {
	"unit_population": 1,
	"hp": [5, 15, 40],
	"attack": [2, 4, 8],
	"boxing_per_rank": 1,
	"shot_range": 1,
	"min_wall_damage": 1,
}

var enemies := {
	"hp": [3, 6, 12, 24, 50],
	"attack": [1, 2, 4, 7, 10],
}

var culture := {
	"base_cost": 4,
	"cost_increment": 1,
	"choice_count": 3,
	"merge_per_rank": 1,
}

var skills := {
	"seed-food": 5, "seed-homes": 5, "seed-silver": 5, "seed-build": 5,
	"promote-2": 8, "promote-3": 15, "promote-4": 28,
	"clear": 10,
	"merge-food": 12, "merge-silver": 12, "merge-homes": 12, "merge-build": 12,
	"sortie-1": 6, "sortie-2": 15, "sortie-3": 40,
}

var waves := [
	{"year": 1559, "month": 3, "end_year": 1559, "end_month": 8, "count": 3, "interval": 4, "rank_start": 1, "rank_every": 2},
	{"year": 1560, "month": 3, "end_year": 1560, "end_month": 11, "count": 6, "interval": 3, "rank_start": 2, "rank_every": 2},
	{"year": 1561, "month": 6, "end_year": 1561, "end_month": 12, "count": 9, "interval": 2, "rank_start": 3, "rank_every": 2},
]

var disasters := {
	"chance": 0.05,
	"fade_to_two": 1,
	"fade_to_one": 4,
	"grace_turns": 15,
	"min_gap": 5,
	"max_active": 8,
	"population_divisor": 5,
	"max_population_loss": 3,
}

## 表现层时长，单位毫秒。规则层不读，只给事件播放器用。
var feedback := {
	"move": 300, "gather": 480, "promote": 480, "resource": 1050,
	"new_card": 300, "march": 580, "attack": 850, "new_unit": 350,
	"count": 550, "gain": 1150, "labor_flight": 500, "labor_stagger": 100,
	"reward_scatter": 300, "reward_flight": 500, "food_per_icon": 3,
}


static func make_default() -> RuleConfig:
	return RuleConfig.new()


func upgrade_cost(current_level: int) -> int:
	var costs: Array = infrastructure["upgrade_costs"]
	return int(costs[current_level]) if current_level >= 0 and current_level < costs.size() else -1


func wall_hp(level: int) -> int:
	return int(wall["hp"][clampi(level - 1, 0, wall["hp"].size() - 1)])


func wall_capacity(level: int) -> int:
	return int(wall["capacities"][clampi(level - 1, 0, wall["capacities"].size() - 1)])


func wall_grade(level: int) -> int:
	return int(wall["grades"][clampi(level - 1, 0, wall["grades"].size() - 1)])


func wall_armor(level: int) -> int:
	@warning_ignore("integer_division")
	return int(wall["armor_base"]) + (level / int(wall["armor_every"])) * int(wall["armor_per_step"])


func skill_cost(skill_id: String) -> int:
	return int(skills.get(skill_id, -1))


func enemy_hp(rank: int) -> int:
	return int(enemies["hp"][clampi(rank - 1, 0, enemies["hp"].size() - 1)])


func enemy_attack(rank: int) -> int:
	return int(enemies["attack"][clampi(rank - 1, 0, enemies["attack"].size() - 1)])


func militia_hp(rank: int) -> int:
	return int(military["hp"][clampi(rank - 1, 0, military["hp"].size() - 1)])


func militia_attack(rank: int) -> int:
	return int(military["attack"][clampi(rank - 1, 0, military["attack"].size() - 1)])


## 从开局月到结束月的总回合数，含首尾两个月。
func total_turns() -> int:
	var months := (int(calendar["end_year"]) - int(calendar["start_year"])) * 12 \
			+ (int(calendar["end_month"]) - int(calendar["start_month"])) + 1
	@warning_ignore("integer_division")
	return months * int(calendar["turns_per_year"]) / 12


func is_compatible(version: String) -> bool:
	return version == VERSION


func to_dict() -> Dictionary:
	return {
		"version": VERSION,
		"calendar": calendar, "initial": initial, "cards": cards, "weights": weights,
		"card_values": card_values, "labor": labor, "economy": economy,
		"infrastructure": infrastructure, "wall": wall, "military": military,
		"enemies": enemies, "culture": culture, "skills": skills,
		"waves": waves, "disasters": disasters, "feedback": feedback,
	}
