extends RefCounted

## Nose first. Keep the web workshop starter separate from the first reward.
const STARTER := "0001000" + "0021200" + "0011100" + "0311130" + "4121214" + "0101010"
const CHASSIS := "0001000" + "0001000" + "0001000" + "0001000" + "0001000" + "0101010"
const NAMES := ["Sunbird", "Arrow", "Manta", "Kite", "Stingray", "Firefly", "Lobster", "Dragon", "Phoenix"]
const PLANS := [
	"0001000" + "0021200" + "0311130" + "4211124" + "4121214" + "3101013",
	"0001000" + "0301030" + "0411140" + "0211120" + "3111113" + "0101010",
	"0001000" + "0041400" + "0321230" + "1111111" + "3021203" + "0101010",
	"0001000" + "0031300" + "4121214" + "0211120" + "0011100" + "0131310",
	"0031300" + "0311130" + "4131314" + "2121212" + "0421240" + "0101010",
	"4001004" + "0211120" + "3011103" + "0211120" + "4301034" + "0111110",
	"3031303" + "4201024" + "0111110" + "0121210" + "4111114" + "3101013",
	"0021200" + "4131314" + "0311130" + "4311134" + "0211120" + "0141410",
	"0041400" + "2311132" + "3411143" + "0321230" + "4131314" + "3121213",
]
const MISSING := [
	[32, 33, 34],
	[25, 26, 32, 33, 34],
	[18, 19, 25, 26, 27, 32, 34],
	[20, 26, 32, 39],
	[4, 12, 18, 20, 26, 33],
	[6, 11, 20, 25, 33, 34, 39],
	[4, 6, 12, 18, 26, 33, 41],
	[13, 19, 25, 26, 27, 32, 33, 39],
	[11, 13, 19, 20, 26, 32, 33, 39, 41],
]
const HISTORY := 64
const REWARD := 5

var draft: String
var has_draft: bool
var ship: String
var paired := true
var brush := 1
var undo: Array[String] = []
var redo: Array[String] = []
var round_index: int
var pattern := -1
var repair := ""
var gaps: Array[int] = []
var hint := -1
var puzzle := false


func _init(config: Dictionary) -> void:
	ship = config.get("ship", "")
	draft = config.get("draft", "")
	round_index = maxi(0, int(config.get("round", 0)))
	if not valid(ship):
		ship = ""
	has_draft = valid(draft)
	if not has_draft:
		draft = ship if not ship.is_empty() else STARTER


static func fixed(index: int) -> bool:
	return index % 7 == 3 or index == 36 or index == 40


static func twin(index: int) -> int:
	return index + 6 - 2 * (index % 7)


static func valid(layout: String) -> bool:
	if layout.length() != 42:
		return false
	for i in 42:
		if layout[i] not in "01234" or (fixed(i) and layout[i] != CHASSIS[i]):
			return false
	return true


func active() -> String:
	return repair if puzzle else draft


func preview() -> String:
	return repair if puzzle else ship


func place(index: int) -> bool:
	if puzzle or fixed(index):
		return false
	var edit := draft
	edit[index] = str(brush)
	if paired:
		edit[twin(index)] = str(brush)
	return replace(edit)


func replace(edit: String) -> bool:
	if edit == draft and ship == draft:
		return false
	if edit != draft:
		undo.append(draft)
		if undo.size() > HISTORY:
			undo.pop_front()
		redo.clear()
	draft = edit
	ship = draft
	return true


func clear() -> bool:
	return replace(CHASSIS)


func select(layout: String) -> void:
	draft = layout
	ship = layout
	undo.clear()
	redo.clear()


func travel(backward: bool) -> bool:
	var source := undo if backward else redo
	var destination := redo if backward else undo
	if source.is_empty():
		return false
	destination.append(draft)
	draft = source.pop_back()
	ship = draft
	return true


func new_puzzle() -> void:
	pattern = round_index % PLANS.size()
	repair = PLANS[pattern]
	gaps.assign(MISSING[pattern])
	hint = gaps[0] if pattern == 0 else -1
	for index in gaps:
		repair[index] = "0"


func fit(index: int) -> bool:
	if not puzzle or not gaps.has(index):
		return false
	repair[index] = repair[twin(index)]
	gaps.erase(index)
	if hint == index:
		hint = -1
	if gaps.is_empty():
		round_index += 1
	return true
