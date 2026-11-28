class_name GridSpec
extends RefCounted
## 逻辑坐标的唯一出处。
##
## 整张地图是 16×8 的统一网格，共 128 格：
##   列 2–7 / 行 1–6   6×6 棋盘，36 格，放普通卡与灾卡
##   列 8 / 行 0–7     8 段城墙，每行一段
##   列 9–15           战场，7 列纵深 × 8 条通道
##   列 0              河岸装饰带，不放内容
##   其余 20 格         环带，放民营／文化／经济基建与地标
##
## 单位坐标沿用原型的写法：x = 0 表示墙内，x = 1 贴墙，x = 7 为远端；y = 1–8 为通道。

enum Kind { RING, BOARD, WALL, FIELD }

const COLS := 16
const ROWS := 8
const CELL_COUNT := COLS * ROWS  # 128

const BOARD_ORIGIN := Vector2i(2, 1)
const BOARD_SIZE := Vector2i(6, 6)
const BOARD_CELLS := 36

const WALL_COL := 8
const WALL_SEGMENTS := 8

const FIELD_COL := 9
const FIELD_DEPTH := COLS - FIELD_COL  # 7
const LANES := 8

const SCENERY_COL := 0

## 美术侧参数：3 张原始底图与拆图包都按这套尺寸绘制，仅供视图层换算，不参与逻辑。
const ART_TILE := 120
const ART_SCENE_SIZE := Vector2i(2040, 1320)

const LANDMARKS := {
	Vector2i(5, 0): "北通市楼",
	Vector2i(5, 7): "南迎川楼",
	Vector2i(1, 4): "西镇山楼",
	Vector2i(9, 0): "东瓮城",
}


static func index_of(cell: Vector2i) -> int:
	return cell.y * COLS + cell.x


static func cell_of(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % COLS, index / COLS)


static func contains(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLS and cell.y >= 0 and cell.y < ROWS


static func kind_of(cell: Vector2i) -> Kind:
	if cell.x >= FIELD_COL:
		return Kind.FIELD
	if cell.x == WALL_COL:
		return Kind.WALL
	if cell.x >= BOARD_ORIGIN.x and cell.x < BOARD_ORIGIN.x + BOARD_SIZE.x \
			and cell.y >= BOARD_ORIGIN.y and cell.y < BOARD_ORIGIN.y + BOARD_SIZE.y:
		return Kind.BOARD
	return Kind.RING


static func is_board(cell: Vector2i) -> bool:
	return kind_of(cell) == Kind.BOARD


static func is_wall(cell: Vector2i) -> bool:
	return kind_of(cell) == Kind.WALL


static func is_field(cell: Vector2i) -> bool:
	return kind_of(cell) == Kind.FIELD


static func is_ring(cell: Vector2i) -> bool:
	return kind_of(cell) == Kind.RING


## 棋盘格 → 0–35 的行优先下标，非棋盘格返回 -1。
static func board_index(cell: Vector2i) -> int:
	if not is_board(cell):
		return -1
	var local := cell - BOARD_ORIGIN
	return local.y * BOARD_SIZE.x + local.x


static func board_cell(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return BOARD_ORIGIN + Vector2i(index % BOARD_SIZE.x, index / BOARD_SIZE.x)


## 城墙段编号即所在行 0–7。
static func wall_index(cell: Vector2i) -> int:
	return cell.y if is_wall(cell) else -1


static func wall_cell(segment: int) -> Vector2i:
	return Vector2i(WALL_COL, segment)


## 单位坐标 (x, y) → 地图格。x 从 1 起，x = 0 的墙内单位落在城墙格上。
static func unit_cell(x: int, y: int) -> Vector2i:
	if x <= 0:
		return Vector2i(WALL_COL, y - 1)
	return Vector2i(WALL_COL + x, y - 1)


## 地图格 → 单位坐标；非战场格返回 Vector2i(-1, -1)。
static func cell_to_unit(cell: Vector2i) -> Vector2i:
	if not is_field(cell):
		return Vector2i(-1, -1)
	return Vector2i(cell.x - WALL_COL, cell.y + 1)


static func landmark(cell: Vector2i) -> String:
	return LANDMARKS.get(cell, "")


## 20 格环带的默认用途：左起第一列民营 8、上排文化 6、下排经济 6。
## 最左侧的 col 0 留给河岸装饰，不放基建。
static func default_infrastructure() -> Array[Dictionary]:
	var cells: Array[Dictionary] = []
	var civil_rows := [1, 2, 3, 4, 5, 6, 0, 7]
	for index in civil_rows.size():
		cells.append({"id": "civil-%d" % index, "type": "civil", "cell": Vector2i(1, civil_rows[index])})
	for column in range(2, 8):
		cells.append({"id": "culture-%d" % (column - 2), "type": "culture", "cell": Vector2i(column, 0)})
		cells.append({"id": "economy-%d" % (column - 2), "type": "economy", "cell": Vector2i(column, 7)})
	return cells


## 自检：分区数量与往返换算。
static func self_check() -> Array[String]:
	var errors: Array[String] = []
	var counts := {Kind.RING: 0, Kind.BOARD: 0, Kind.WALL: 0, Kind.FIELD: 0}
	for i in CELL_COUNT:
		counts[kind_of(cell_of(i))] += 1
	if counts[Kind.BOARD] != BOARD_CELLS:
		errors.append("棋盘格数 %d，应为 %d" % [counts[Kind.BOARD], BOARD_CELLS])
	if counts[Kind.WALL] != WALL_SEGMENTS:
		errors.append("城墙段数 %d，应为 %d" % [counts[Kind.WALL], WALL_SEGMENTS])
	if counts[Kind.FIELD] != FIELD_DEPTH * LANES:
		errors.append("战场格数 %d，应为 %d" % [counts[Kind.FIELD], FIELD_DEPTH * LANES])
	if counts[Kind.RING] < default_infrastructure().size():
		errors.append("环带格数 %d 少于基建数 %d" % [counts[Kind.RING], default_infrastructure().size()])

	for i in BOARD_CELLS:
		if board_index(board_cell(i)) != i:
			errors.append("棋盘下标 %d 往返失败" % i)
		if not contains(board_cell(i)):
			errors.append("棋盘下标 %d 越界" % i)
	for y in range(1, LANES + 1):
		for x in range(1, FIELD_DEPTH + 1):
			var cell := unit_cell(x, y)
			if cell_to_unit(cell) != Vector2i(x, y):
				errors.append("单位坐标 (%d,%d) 往返失败" % [x, y])
	for cell: Vector2i in LANDMARKS.keys():
		if kind_of(cell) == Kind.BOARD:
			errors.append("地标 %s 落在棋盘上" % LANDMARKS[cell])
	return errors
