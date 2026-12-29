extends RefCounted

## In each placement string, L and R are the two lift pans. A dot means
## that parcel is on the dock. All arithmetic uses whole kilograms until
## the first gram lesson. From then on the scale always reports grams.
const JOURNEY := 24
const SETS := 3
const Mystery = preload("res://courier/mystery.gd")
const SECRET := JOURNEY + SETS
const LENGTH := SECRET + Mystery.SIZE * Mystery.PACKINGS
const MARKS := ".LR"
const ACTS := ["A starry quilt", "The sky oven", "Berry icing", "Breakfast in orbit"]
const SKILLS := ["Match kg", "Add and share kg", "Weigh in grams", "Mix kg and g"]
const MANIFEST := [
	{
		"name": "Blanket clips",
		"weights": [2, 1, 2, 3],
		"base": "L...",
		"target": 2,
		"tip": "2 kg tips the left pan down. Match it with 2 kg on the right.",
		"event": "Click! One corner of Nori’s blanket is tucked in.",
		"kilos": [],
	},
	{
		"name": "Moon wool",
		"weights": [3, 2, 3, 1],
		"base": "R...",
		"target": 3,
		"tip": "One 3 kg parcel works. So do 2 kg and 1 kg together.",
		"event": "The moon wool fluffs up in the starlight.",
		"kilos": [],
	},
	{
		"name": "Soft stuffing",
		"weights": [4, 1, 2, 3, 2],
		"base": "LR...",
		"target": 4,
		"tip": "One side has 1 kg. Count up to 4 kg. How much more?",
		"event": "The stuffing puffs into a cloud. Nori hugs it.",
		"kilos": [],
	},
	{
		"name": "Warm patches",
		"weights": [1, 2, 5, 4, 3],
		"base": "..L.R",
		"target": 5,
		"tip": "I can add 2 to 3, or swap 3 for 4 and 1.",
		"event": "The patches turn a toasty orange.",
		"kilos": [],
	},
	{
		"name": "One spare tassel",
		"weights": [4, 2, 4, 1, 3],
		"base": "LLR..",
		"target": 4,
		"tip": "Too heavy? Lift a parcel off and put it back on the dock.",
		"event": "That spare tassel makes a great tail brush!",
		"kilos": [],
	},
	{
		"name": "The quilt",
		"weights": [4, 2, 1, 3],
		"base": "....",
		"target": 0,
		"tip": "Try pairing the heaviest and lightest. Check both totals.",
		"event": "Snug at last! Was that thunder? No, it’s her tummy.",
		"kilos": [],
	},
	{
		"name": "Oven parts",
		"weights": [8, 5, 1, 3, 2],
		"base": "LR...",
		"target": 8,
		"tip": "Start at 5. Count up to 8. Which parcel fills the gap?",
		"event": "Nori’s bun oven starts to hum.",
		"kilos": [],
	},
	{
		"name": "Spark stones",
		"weights": [2, 6, 8, 2, 2, 3],
		"base": "LLR...",
		"target": 10,
		"tip": "Both pans need more. Find each gap from 10.",
		"event": "The stones light up. The oven is getting warm!",
		"kilos": [],
	},
	{
		"name": "The bent tray",
		"weights": [5, 4, 2, 8, 1],
		"base": "LLL.R",
		"target": 9,
		"tip": "If a pan goes past 9, return a parcel to the dock.",
		"event": "The tray pops straight. It’s as big as a house.",
		"kilos": [],
	},
	{
		"name": "Slide the mixer",
		"weights": [6, 4, 2, 8],
		"base": "LLLR",
		"target": 0,
		"tip": "Moving 2 kg takes 2 off one side and adds 2 to the other.",
		"event": "The mixer whisks up a tiny tornado!",
		"kilos": [],
	},
	{
		"name": "Rising dough",
		"weights": [7, 4, 3, 5, 5, 2],
		"base": "L..R..",
		"target": 12,
		"tip": "The left needs 5 kg. Can two small parcels finish the right?",
		"event": "The dough rises right up to the ceiling.",
		"kilos": [],
	},
	{
		"name": "Bake together",
		"weights": [9, 1, 6, 2, 4, 8],
		"base": "......",
		"target": 0,
		"tip": "All six weigh 30 kg. Share that into two equal loads.",
		"event": "The buns are golden. Nori sniffs. Something’s missing!",
		"kilos": [],
	},
	{
		"name": "A pinch of glitter",
		"weights": [100, 200, 100, 50],
		"base": "R...",
		"target": 100,
		"tip": "Look for the same number of grams. The same mass balances.",
		"event": "Sugar stars sparkle on the buns.",
		"kilos": [],
	},
	{
		"name": "Berry drops",
		"weights": [150, 50, 100, 200],
		"base": "L...",
		"target": 150,
		"tip": "Try two small parcels to match 150 g.",
		"event": "Pop! A trail of berry bubbles floats past Nori.",
		"kilos": [],
	},
	{
		"name": "Blue sugar",
		"weights": [250, 150, 50, 100, 200],
		"base": "LR...",
		"target": 250,
		"tip": "Count in 50 g steps from 150 g up to 250 g.",
		"event": "The icing turns the colour of the night sky.",
		"kilos": [],
	},
	{
		"name": "Lemon moons",
		"weights": [250, 100, 150, 300, 200],
		"base": "RR.L.",
		"target": 0,
		"tip": "Add to the lighter pan first. Recheck both totals after each lift.",
		"event": "Little moons gleam in the icing.",
		"kilos": [],
	},
	{
		"name": "Cloud cream",
		"weights": [300, 200, 100, 250, 250],
		"base": "LLR..",
		"target": 500,
		"tip": "A pan can get too full. Return its first parcel to try a pair.",
		"event": "Two enormous swirls. One for each bun!",
		"kilos": [],
	},
	{
		"name": "Last sprinkles",
		"weights": [500, 50, 350, 250, 150, 100],
		"base": "......",
		"target": 0,
		"tip": "Try starting with 500 g and 350 g on opposite sides.",
		"event": "Nori’s nose twitches. Can we float breakfast up to her?",
		"kilos": [],
	},
	{
		"name": "Breakfast lift",
		"weights": [1000, 500, 500, 250],
		"base": "L...",
		"target": 1000,
		"tip": "1 kg is 1,000 g. Two lots of 500 g make 1,000 g.",
		"event": "The breakfast lift unfolds its wings.",
		"kilos": [0],
	},
	{
		"name": "Jam jars",
		"weights": [1000, 250, 750, 500, 500],
		"base": "RL...",
		"target": 1000,
		"tip": "Read 1 kg as 1,000 g. What joins 250 g to get there?",
		"event": "The jars click into two little nests.",
		"kilos": [0],
	},
	{
		"name": "A double helping",
		"weights": [2000, 1000, 750, 250, 500],
		"base": "LR...",
		"target": 2000,
		"tip": "2 kg is 2,000 g. Both pans show their totals in grams.",
		"event": "A pair of glowing buns floats into the lift.",
		"kilos": [0, 1],
	},
	{
		"name": "The great teapot",
		"weights": [1000, 250, 750, 500, 1000],
		"base": "LL.R.",
		"target": 0,
		"tip": "One pan has 1,250 g. Each side needs 1,750 g.",
		"event": "The teapot sings. Nori’s ears wiggle.",
		"kilos": [0, 4],
	},
	{
		"name": "Cloud napkins",
		"weights": [2000, 500, 1000, 250, 750, 500],
		"base": "L.R...",
		"target": 2000,
		"tip": "One side is ready. Make another 2,000 g in two or three parcels.",
		"event": "Just one more load. Nori stirs under her quilt.",
		"kilos": [0, 2],
	},
	{
		"name": "Breakfast in orbit",
		"weights": [2000, 1000, 1000, 250, 750, 1000],
		"base": "......",
		"target": 0,
		"tip": "The lift holds 6,000 g. Find two ways to build 3,000 g.",
		"event": "Nori wakes up! She blows a whole sky of stars for you.",
		"kilos": [0, 1, 2],
	},
	{
		"name": "Big cargo",
		"weights": [1, 2, 3, 4, 5, 6],
		"base": "......",
		"target": 0,
		"tip": "Try three light parcels against a heavy one.",
		"event": "",
		"kilos": [],
	},
	{
		"name": "Star dust",
		"weights": [50, 100, 150, 200, 250, 300],
		"base": "......",
		"target": 0,
		"tip": "Can you match 300 g in two different ways?",
		"event": "",
		"kilos": [],
	},
	{
		"name": "Mixed cargo",
		"weights": [1000, 250, 750, 500, 500, 1000],
		"base": "......",
		"target": 0,
		"tip": "1 kg is 1,000 g. How many different pairs can you find?",
		"event": "",
		"kilos": [0],
	},
]

var index: int
var sandbox: bool
var mystery: bool
var toy: int
var grams: bool
var mixed: bool
var name: String
var weights: Array
var base: String
var target: int
var every: bool
var tip: String
var event: String
var kilos: Array
var _routes := {}


func _init(which: int) -> void:
	index = which
	mystery = index >= SECRET
	toy = (index - SECRET) % Mystery.SIZE if mystery else -1
	var row: Dictionary = Mystery.pack(index - SECRET) if mystery else MANIFEST[index]
	sandbox = index >= JOURNEY
	grams = toy >= 4 if mystery else index >= 12 and index != JOURNEY
	mixed = not row.kilos.is_empty()
	name = row.name
	weights = row.weights
	base = row.base
	tip = row.tip
	event = row.event
	kilos = row.kilos
	target = row.target
	every = target == 0 and not sandbox
	if every:
		for mass: int in weights:
			target += mass
		target = floori(target / 2.0)


func goal() -> String:
	if mystery:
		return "How heavy is the mystery parcel?"
	if sandbox:
		return "Try any load. Watch the two pans."
	if every:
		return "Use every parcel. Match the two pans."
	return "Load %s on each pan." % units(target)


func units(amount: int) -> String:
	return number(amount) + (" g" if grams else " kg")


static func number(amount: int) -> String:
	var raw := str(amount)
	return raw.insert(raw.length() - 3, ",") if amount >= 1000 else raw


func label(i: int) -> String:
	if mystery and i == 0:
		return "?"
	if kilos.has(i):
		return "%d kg" % floori(weights[i] / 1000.0)
	return units(weights[i])


func valid(loadout: Variant) -> bool:
	if not loadout is String or loadout.length() != weights.size():
		return false
	if mystery and (loadout[0] != "L" or loadout.count("L") != 1):
		return false
	if loadout.count("L") > 3 or loadout.count("R") > 3:
		return false
	for mark: String in loadout:
		if mark not in MARKS:
			return false
	return true


func totals(loadout: String, omit: int = -1) -> Vector2i:
	var result := Vector2i.ZERO
	for i in weights.size():
		if omit == i:
			continue
		if loadout[i] == "L":
			result.x += weights[i]
		elif loadout[i] == "R":
			result.y += weights[i]
	return result


func matches(loadout: String) -> bool:
	if mystery and not valid(loadout):
		return false
	var amounts := totals(loadout)
	if amounts.x == 0 or amounts.x != amounts.y:
		return false
	if sandbox:
		return true
	return amounts.x == target and (not every or "." not in loadout)


func change(loadout: String, i: int, side: int) -> String:
	if mystery and (i == 0 or side == 1):
		return loadout
	if side < 0 or side > 2 or i < 0 or i >= weights.size():
		return loadout
	if side > 0 and loadout.count(MARKS[side]) >= 3:
		return loadout
	loadout[i] = MARKS[side]
	return loadout


## A reverse breadth-first search marks every legal load with a shortest
## first move. It honours the three sockets per pan, even with no free
## space. Suggested moves are never restricted to an example answer.
func hint(loadout: String) -> Vector2i:
	if _routes.is_empty():
		var queue: Array[String] = []
		_collect("", queue)
		var cursor := 0
		while cursor < queue.size():
			var state := queue[cursor]
			cursor += 1
			for i in weights.size():
				for side in 3:
					var trial := change(state, i, side)
					if not _routes.has(trial):
						_routes[trial] = Vector2i(i, MARKS.find(state[i]))
						queue.append(trial)
	return _routes.get(loadout, Vector2i(-1, -1))


func _collect(state: String, queue: Array[String]) -> void:
	if state.length() == weights.size():
		if matches(state):
			queue.append(state)
			_routes[state] = Vector2i(-1, -1)
		return
	var options := ("L" if state.is_empty() else ".R") if mystery else MARKS
	for mark: String in options:
		if mark == "." or state.count(mark) < 3:
			_collect(state + mark, queue)


func equation(loadout: String) -> String:
	var terms := PackedStringArray()
	for i in weights.size():
		if loadout[i] == "R":
			terms.append(label(i))
	if terms.size() == 1 and terms[0] == units(target):
		return "One " + terms[0] + " weight matched."
	return " + ".join(terms) + " = " + units(target)
