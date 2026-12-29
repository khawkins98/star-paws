extends RefCounted

## No purchases, pass requirements or consumables. Every style is available
## for fitting. A spark milestone adds a permanent souvenir for travelling.
const HATS := [
	"Headset",
	"Sky captain",
	"Rotor cap",
	"Star goggles",
	"Froggy",
	"Baker",
	"Steam driver",
	"Moon wizard",
	"Coral reef",
	"Tall stories",
	"Crown",
	"Dragon rider"
]
const EARN := [0, 0, 0, 0, 0, 0, 3, 15, 45, 90, 160, 300]
const SHADES := ["Snow", "Ocean", "Mint", "Grape", "Cherry", "Sun", "Night", "Rose"]
const SUITS := [0xeef4ff, 0x2887ff, 0x38eed2, 0xa96cff, 0xe52348, 0xffcb29, 0x302a66, 0xff70bc]
const ACCENTS := [0x1b7abe, 0xffc833, 0x0b6586, 0xffbc41, 0x67efff, 0x843d9f, 0xffce52, 0x502f88]
const DYES := [0x0b1842, 0xffffff, 0x46f1ff, 0x21e698, 0xa46bff, 0xff405d, 0xffd532, 0xff85cd, 0xff8934]
const PENS := ["Eraser", "Snow", "Sky", "Mint", "Grape", "Cherry", "Sun", "Rose", "Orange"]
const STAMPS := [
	[
		"Paw",
		"000000000",
		"002202200",
		"002202200",
		"220000022",
		"220666022",
		"006666600",
		"066666660",
		"066606660",
		"000000000"
	],
	[
		"Rocket",
		"000010000",
		"000111000",
		"001111100",
		"001222100",
		"051222150",
		"551111155",
		"551111155",
		"000868000",
		"000060000"
	],
	[
		"Heart",
		"000000000",
		"055505550",
		"511555555",
		"515555555",
		"555555555",
		"055555550",
		"005555500",
		"000555000",
		"000050000"
	],
	[
		"Fox",
		"800000008",
		"880000088",
		"878888878",
		"888888888",
		"110888011",
		"110888011",
		"011000110",
		"001101100",
		"000111000"
	],
	[
		"Star",
		"000060000",
		"000666000",
		"000666000",
		"666666666",
		"066060660",
		"006666600",
		"066666660",
		"066606660",
		"660000066"
	],
	[
		"Comet",
		"000000003",
		"000000033",
		"000000332",
		"000062320",
		"006662200",
		"066666200",
		"066666000",
		"066660000",
		"006600000"
	]
]
const SIDE := 9
const AREA := SIDE * SIDE
const SLOTS := 3
const MAX_UNDO := 42
var hat := 0
var tone := 0
var page := 0
var pens := 6
var paired := false
var sparks := 0
var patterns: Array[String] = []
var before := ""
var past := [[], [], []]
var future := [[], [], []]
var cells: String:
	get:
		return patterns[page]
	set(value):
		patterns[page] = value


static func ink(code: int) -> Color:
	return Color.hex((code << 8) | 255)


static func _number(data: Dictionary, key: String, last: int) -> int:
	var n: Variant = data.get(key, 0)
	if (n is float or n is int) and n >= 0 and n <= last and n == floor(n):
		return int(n)
	return 0


static func valid(grid: Variant) -> bool:
	if not grid is String or grid.length() != AREA:
		return false
	for c in grid:
		if c not in "012345678":
			return false
	return true


static func equipped(data: Dictionary) -> String:
	var drawings: Variant = data.get("patterns")
	var index := _number(data, "page", SLOTS - 1)
	if (
		drawings is Array
		and drawings.size() > index
		and valid(drawings[index])
		and drawings[index].count("0") < AREA
	):
		return drawings[index]
	return ""


static func unlocked(old: int, now: int) -> String:
	var name := ""
	for i in HATS.size():
		if old < EARN[i] and now >= EARN[i]:
			name = HATS[i]
	return name


func _init(data: Dictionary = {}, total: int = 0) -> void:
	sparks = total
	page = _number(data, "page", SLOTS - 1)
	tone = _number(data, "tone", SUITS.size() - 1)
	hat = _number(data, "hat", HATS.size() - 1)
	if sparks < EARN[hat]:
		hat = 0
	paired = data.get("paired") == true
	var drawings: Variant = data.get("patterns")
	for i in SLOTS:
		if drawings is Array and drawings.size() > i and valid(drawings[i]):
			patterns.append(drawings[i])
		else:
			patterns.append("0".repeat(AREA))


func save() -> Dictionary:
	return {"hat": hat, "tone": tone, "page": page, "patterns": patterns.duplicate(), "paired": paired}


func _remember(stack: Array, value: String) -> void:
	stack.append(value)
	if stack.size() > MAX_UNDO:
		stack.pop_front()


func finish() -> bool:
	var start := before
	before = ""
	if not start or start == cells:
		return false
	_remember(past[page], start)
	future[page].clear()
	return true


func history(undo: bool) -> void:
	finish()
	var source: Array = past[page] if undo else future[page]
	if source.is_empty():
		return
	_remember(future[page] if undo else past[page], cells)
	cells = source.pop_back()


func stamp(n: int) -> void:
	finish()
	before = cells
	cells = "".join(STAMPS[n].slice(1)) if n >= 0 else "0".repeat(AREA)
	finish()


func draw(p: Vector2i) -> void:
	if not Rect2i(0, 0, SIDE, SIDE).has_point(p):
		return
	if before.is_empty():
		before = cells
	var paint := str(pens)
	var strokes := cells
	strokes[p.y * SIDE + p.x] = paint
	if paired:
		strokes[p.y * SIDE + (SIDE - 1 - p.x)] = paint
	cells = strokes
