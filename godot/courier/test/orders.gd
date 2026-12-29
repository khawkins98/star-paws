extends SceneTree

const Order = preload("res://courier/order.gd")
const Book = preload("res://courier/logbook.gd")
const KEY := [
	"L.R.",
	"RL.L",
	"LR.R.",
	".RL.R",
	"L.R..",
	"LRLR",
	"LR.R.",
	"LLRLR.",
	"LL.RR",
	"LLRR",
	"LRRRL.",
	"LRRLLR",
	"R.L.",
	"LRR.",
	"LR.R.",
	"RRRLL",
	"LL.RR",
	"LLRRLR",
	"LRR.",
	"RLL..",
	"LRRR.",
	"LLRLR",
	"L.RRR.",
	"LRRLLR"
]
var failures := 0
var states := 0
var solutions := 0
var max_moves := 0


func _initialize() -> void:
	for id in Order.LENGTH:
		var order := Order.new(id)
		_check(order.valid(order.base), "base %d" % id)
		_check(not order.matches(order.base), "unfinished start %d" % id)
		if id < Order.JOURNEY:
			_check(order.valid(KEY[id]) and order.matches(KEY[id]), "answer key %d" % id)
		if order.mystery:
			_check(order.label(0) == "?" and order.valid(order.base), "sealed box")
			_check(order.weights[0] == order.target, "mystery mass")
			_check(order.grams == (order.toy >= 4) and order.mixed == (order.toy >= 8), "toy units")
		# Independently enumerate placements and check the arithmetic.
		for encoded in int(pow(3, order.weights.size())):
			var code := encoded
			var state := ""
			var sums := [0, 0, 0]
			for i in order.weights.size():
				var position := code % 3
				state += Order.MARKS[position]
				sums[position] += order.weights[i]
				code = floori(code / 3.0)
			var legal := state.count("L") <= 3 and state.count("R") <= 3
			if order.mystery:
				legal = legal and state[0] == "L" and state.count("L") == 1
				_check(legal or not order.matches(state), "mystery crate anchored")
			_check(order.valid(state) == legal, "capacity")
			if not legal:
				continue
			states += 1
			var good: bool = sums[1] != 0 and sums[1] == sums[2]
			if order.every:
				good = good and sums[0] == 0
			elif not order.sandbox:
				good = good and sums[1] == order.target
			_check(good == order.matches(state), "exact acceptance")
			if good:
				solutions += 1
				_check(order.hint(state) == Vector2i(-1, -1), "solved board needs no hint")
				if order.mystery:
					_check(order.units(order.target) in order.equation(state), "measurement statement")
				continue
			var moves := 0
			while not order.matches(state) and moves < 16:
				var hint := order.hint(state)
				if hint.x < 0:
					_check(false, "missing hint %d %s" % [id, state])
					break
				var next := order.change(state, hint.x, hint.y)
				if order.mystery:
					_check(hint.x > 0 and hint.y != 1, "no hint moves sealed parcel")
				_check(order.valid(next) and state != next, "legal step")
				state = next
				moves += 1
			_check(order.matches(state), "hint completes")
			max_moves = maxi(max_moves, moves)
		for index: int in order.kilos:
			_check(order.weights[index] % 1000 == 0 and order.label(index).ends_with(" kg"), "whole kilogram")
	_check(
		Order.new(23).label(5) == "1,000 g" and Order.new(23).label(1) == "1 kg", "same mass different labels"
	)
	_check(Order.new(19).units(1000) == "1,000 g", "unit transition")
	_validate_log()
	print(
		"Star Freight • ",
		states,
		" boards • ",
		solutions,
		" solutions • ",
		max_moves,
		" moves or fewer • ",
		failures,
		" failures"
	)
	quit(1 if failures > 0 else 0)


func _validate_log() -> void:
	var input := {
		"active": 23.0,
		"preset": 1.5,
		"opened": [0.0, 0.0, true, "1", 9, -1, INF],
		"completed": [3.0, 2.1, 23.0],
		"boards": {"0": "L..", "2": "LR.R.", "23": "LLLLRR", "25": false},
		"sent": {"2": "LR.R.", "3": "LLRRR", "4": null, "23": "LRRLLR"},
		"hints": {"3": "true", "23": false, "5": true},
		"assisted": [0.0, 1.0, 1, 50, "4"],
		"receipt": true,
		"sandbox": 1
	}
	var logbook := Book.new(input)
	_check(logbook.active == 23 and not logbook.receipt and logbook.preset == 0, "reject malformed numbers")
	_check(
		logbook.opened == [0] and logbook.completed == [3, 23] and not logbook.sandbox,
		"reject malformed lists"
	)
	_check(logbook.boards == {"2": "LR.R."}, "validate boards")
	_check(logbook.sent == {"23": "LRRLLR"} and logbook.hints == {"23": false}, "delivery records")
	_check(logbook.assisted == [0, 1], "active hint flags")
	var safe := Book.new(JSON.parse_string(JSON.stringify(logbook.snapshot())))
	_check(safe.snapshot() == logbook.snapshot(), "JSON numbers")
	for bad in [
		null,
		0,
		"bad",
		[],
		{
			"mystery": true,
			"box": 32,
			"versions": true,
			"unwrapped": ["a"],
			"discoveries": [true, 200, -1],
			"lighter": {"0": "L..."},
			"heavier": {"2": false}
		},
		{"active": true, "preset": -1.0, "completed": null, "boards": [], "opened": [99], "receipt": true}
	]:
		_check(Book.new(bad).snapshot() == Book.new({}).snapshot(), "empty fallback")
	var old := Book.new({"receipt": true, "completed": [0], "boards": {"0": "L.R."}})
	_check(old.sent == {"0": "L.R."} and old.hints.is_empty(), "old receipt, unknown hint history")
	var book := Book.new({"sandbox": true, "mystery": true, "box": 1})
	var order := Order.new(book.current())
	_check(order.target == 4 and book.clues(order) == order.goal(), "fresh clues")
	_check(book.observe(order, "L.R..") and book.observe(order, "LR..."), "heavier than 1 then 3")
	_check(not book.observe(order, "L..R.") and not book.observe(order, "L...R"), "keep best lower bound")
	_check(book.observe(order, "L..RR") and book.observe(order, "LR.R."), "lighter than 6 then 5")
	var replay := Book.new(JSON.parse_string(JSON.stringify(book.snapshot())))
	_check("Over 3 kg" in replay.clues(order) and "Under 5 kg" in replay.clues(order), "best clues reload")


func _check(ok: bool, label: String) -> void:
	if not ok:
		if failures < 6:
			push_error(label)
		failures += 1
