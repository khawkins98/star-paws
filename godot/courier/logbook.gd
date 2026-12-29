extends RefCounted

const Order = preload("res://courier/order.gd")

var active := 0
var preset := 0
var sandbox := false
var receipt := false
var completed: Array[int] = []
var opened: Array[int] = []
var boards := {}


func _init(data: Variant) -> void:
	if not data is Dictionary:
		return
	active = _number(data.get("active"), Order.JOURNEY, 0)
	preset = _number(data.get("preset"), Order.SETS, 0)
	sandbox = data.get("sandbox") is bool and data.sandbox
	_read_ids(data.get("completed"), completed, Order.JOURNEY)
	_read_ids(data.get("opened"), opened, 4)
	if data.get("boards") is Dictionary:
		for i in Order.MANIFEST.size():
			var board: Variant = data.boards.get(str(i))
			if board is String and Order.new(i).valid(board):
				boards[str(i)] = board
	if data.get("receipt") is bool and data.receipt and active in completed:
		receipt = Order.new(active).matches(layout(active))


static func _number(value: Variant, exclusive: int, fallback: int) -> int:
	if value is float or value is int:
		if value >= 0 and value < exclusive and value == floor(value):
			return int(value)
	return fallback


static func _read_ids(list: Variant, into: Array[int], limit: int) -> void:
	if list is Array:
		for entry: Variant in list:
			var id := _number(entry, limit, -1)
			if id >= 0 and id not in into:
				into.append(id)


func current() -> int:
	return Order.JOURNEY + preset if sandbox else active


func layout(index: int) -> String:
	return boards.get(str(index), Order.MANIFEST[index].base)


func snapshot() -> Dictionary:
	return {
		"active": active,
		"preset": preset,
		"sandbox": sandbox,
		"receipt": receipt,
		"completed": completed.duplicate(),
		"opened": opened.duplicate(),
		"boards": boards.duplicate(),
	}
