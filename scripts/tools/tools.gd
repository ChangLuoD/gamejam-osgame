class_name Tools
extends RefCounted
## 通用小工具。保持无状态，只放与游戏规则无关的格式转换。

const ROMAN_TABLE: Array = [
	[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"],
	[100, "C"], [90, "XC"], [50, "L"], [40, "XL"],
	[10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"],
]


## 1–3999 转罗马数字，超出范围返回空串。
static func int_to_roman_numerals_string(value: int) -> String:
	if value < 1 or value > 3999:
		return ""
	var result := ""
	var remaining := value
	for pair: Variant in ROMAN_TABLE:
		while remaining >= pair[0]:
			result += pair[1]
			remaining -= pair[0]
	return result
