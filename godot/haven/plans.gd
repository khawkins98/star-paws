extends RefCounted

## Each plan is a separate place. The outer village always stays intact.
## Coordinates are (east, layer, south). A paint of -1 accepts every colour.
const TASKS := [
	[
		"walk",
		"Lantern walk",
		"Bit needs a path home. Repeat the two colours.",
		"Read the pair from left to right. Gold, blue, gold…",
		"I can follow the colours home!"
	],
	[
		"party",
		"Party floor",
		"Lay 3 rows of 4 path tiles for a party.",
		"A row holds 4. Count 4, 8, 12 as you finish each row.",
		"Twelve tiles! Let’s try a new dance."
	],
	[
		"twins",
		"Twin towers",
		"Make both lookout towers 3 blocks tall.",
		"Count from the ground up. Fill the space above the shorter tower.",
		"Both lookouts can see the same stars!"
	],
	[
		"gate",
		"Moon gate",
		"Join two pillars. Leave space for Pip below.",
		"Stack each pillar 3 high, then bridge the top gap with one brick.",
		"A real doorway! Walk Pip through it."
	],
	[
		"mirror",
		"Mirror garden",
		"Copy the garden across the middle path.",
		"Count squares from the path. Match that distance on the other side.",
		"Our little forest has a twin!"
	],
	[
		"steps",
		"Sky steps",
		"Build steps 1, 2, 3 and 4 blocks tall.",
		"Each stack needs one more block than the stack before it.",
		"Four steps to the sky! Try the jump boots."
	],
	[
		"picnic",
		"Picnic lights",
		"Light the rim of a 4 by 4 picnic square.",
		"Each edge has 4 lights. Count each corner only once.",
		"Twelve lights! Now even the corners glow."
	],
	[
		"dance",
		"Star dance",
		"Start with blue. Alternate blue and pink both ways.",
		"Start each row with the other colour. Check down each column too.",
		"A perfect dance floor for the stars!"
	],
]

var key: String
var title: String
var goal: String
var hint: String
var finish: String
var targets: Dictionary = {}
var clear_cells: Array[Vector3i] = []
var seed: Dictionary = {}


func _init(id: int = 0) -> void:
	var row: Array = TASKS[id]
	key = row[0]
	title = row[1]
	goal = row[2]
	hint = row[3]
	finish = row[4]
	match key:
		"walk":
			for i in 6:
				_want(i - 3, 0, 0, "path", 0 if i % 2 == 0 else 2, i < 2)
		"party":
			for z in 3:
				for x in 4:
					_want(x - 2, 0, z - 1, "path", -1, z == 0)
		"twins":
			for x in [-2, 2]:
				for y in 3:
					_want(x, y, 0, "brick", -1, x < 0 or y == 0)
				for y in range(3, 6):
					clear_cells.append(Vector3i(x, y, 0))
		"gate":
			for y in 3:
				for x in [-1, 1]:
					_want(x, y, 0, "brick", -1, y == 0)
			_want(0, 2, 0, "brick", -1)
			for y in 2:
				clear_cells.append(Vector3i(0, y, 0))
		"mirror":
			for z in range(-2, 3):
				seed[Vector3i(0, 0, z)] = ["path", 2, 0]
			for i in 3:
				var x: int = [2, 1, 2][i]
				var plant: String = ["pine", "flowers", "apple"][i]
				_want(-x, 0, i * 2 - 2, plant, -1, true)
				_want(x, 0, i * 2 - 2, plant, -1)
		"steps":
			for x in 4:
				for y in x + 1:
					_want(x - 2, y, 0, "brick", -1, y == 0)
				for y in range(x + 1, 6):
					clear_cells.append(Vector3i(x - 2, y, 0))
		"picnic":
			for z in 4:
				for x in 4:
					if x in [0, 3] or z in [0, 3]:
						_want(x - 2, 0, z - 2, "lamp", -1, z == 0)
					else:
						clear_cells.append(Vector3i(x - 2, 0, z - 2))
		"dance":
			for z in 3:
				for x in 3:
					_want(x - 1, 0, z - 1, "path", 2 if (x + z) % 2 == 0 else 3, z == 0)


func _want(x: int, y: int, z: int, kind: String, paint: int, shown := false) -> void:
	var cell := Vector3i(x, y, z)
	targets[cell] = [kind, paint]
	if shown:
		seed[cell] = piece(cell)


func piece(cell: Vector3i) -> Array:
	if not targets.has(cell):
		return []
	var rule: Array = targets[cell]
	var tone: int = rule[1]
	if tone < 0:
		match rule[0]:
			"brick":
				tone = [0, 4, 1][cell.y % 3]
			"apple", "pine":
				tone = 1
			"flowers":
				tone = 3
			"lamp":
				tone = 0
			_:
				tone = 4
	return [rule[0], tone, 0]


func matches(cell: Vector3i, value: Array) -> bool:
	if not targets.has(cell):
		return value.is_empty()
	if value.is_empty():
		return false
	var rule: Array = targets[cell]
	return value[0] == rule[0] and (rule[1] < 0 or rule[1] == value[1])


func play_prompt() -> String:
	match key:
		"walk":
			return "Collect the stars to light Bit’s path."
		"party", "dance":
			return "Pick moves for Pip and Bit. Replay your dance!"
		"twins":
			return "Visit both towers to hang the flags!"
		"gate":
			return "Follow the stars through the gate!"
		"mirror":
			return "Find three pairs of butterflies!"
		"steps":
			return "Hop up the steps to light the way!"
		_:
			return "Add rings to 3 lamps with each star!"


func missing(cells: Dictionary) -> Array[Vector3i]:
	var todo: Array[Vector3i] = []
	for cell: Vector3i in clear_cells:
		if cells.has(cell):
			todo.append(cell)
	for cell: Vector3i in targets:
		if not matches(cell, cells.get(cell, [])):
			todo.append(cell)
	return todo


static func village() -> Dictionary:
	# Leave the middle of the meadow free for the player's first project.
	var out: Dictionary = {}
	for p in [
		[-4, -4, "pine", 1],
		[-3, -4, "cottage", 3],
		[-1, -4, "apple", 1],
		[1, -4, "tent", 0],
		[2, -4, "lamp", 0],
		[4, -4, "pine", 1],
		[-4, -2, "flowers", 3],
		[-3, -3, "path", 0],
		[-3, -2, "path", 0],
		[-2, -2, "path", 0],
		[-1, -2, "path", 0],
		[0, -2, "path", 0],
		[1, -2, "path", 0],
		[1, -3, "path", 0],
		[4, -1, "tower", 2],
		[4, 0, "path", 0],
		[4, 1, "path", 0],
		[3, 1, "flowers", 3],
		[-4, 1, "pond", 2],
		[-4, 2, "lamp", 0],
		[-3, 2, "flowers", 3],
		[-4, 4, "pine", 1],
		[3, 4, "spring", 4],
		[4, 3, "flowers", 0],
	]:
		out[Vector3i(p[0], 0, p[1])] = [p[2], p[3], 0]
	return out
