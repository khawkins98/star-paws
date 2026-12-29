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
	_check(not replay.unwrap() and replay.weighings.is_empty(), "no unbalanced record")
	_check(replay.request_hint(order) and not replay.request_hint(order), "a hint request is a single flag")
	replay.boards[str(order.index)] = "LRR.."
	_check(replay.unwrap() and not replay.unwrap(), "record a new seal only once")
	var receipt := {
		"target": 4, "grams": false, "loads": ["3 kg", "1 kg"], "lower": 3, "upper": 5, "hint": true
	}
	_check(replay.weighing(1) == receipt, "actual combination and strongest comparisons")
	_check(replay.weighings == {"1": receipt} and replay.assisted.is_empty(), "separate from delivery hints")
	var archive := replay.snapshot()
	var restored := Book.new(JSON.parse_string(JSON.stringify(archive)))
	_check(restored.snapshot() == archive and restored.weighing(1) == receipt, "saved seal round trip")
	archive.erase("lighter")
	archive.erase("heavier")
	_check(Book.new(archive).weighing(1) == receipt, "record retains clues without a live board history")
	archive.weighings["1"].board = ""
	_check(Book.new(archive).weighing(1).hint == null, "an unrelated record cannot prove hint use")
	restored.weighings["1"].loads.clear()
	_check(replay.weighing(1) == receipt and restored.weighing(1) == receipt, "accessors are detached")
	replay.repack()
	replay = Book.new(JSON.parse_string(JSON.stringify(replay.snapshot())))
	_check(replay.weighing(1) == receipt, "new packing preserves previous weighing")
	_check(not replay.observe(order, "L.R.."), "previous packing cannot supply new clues")
	_check(not replay.observe(Order.new(replay.current()), "LRRRR"), "reject impossible loads")
	replay.boards[str(replay.current())] = "LR.R."
	_check(replay.unwrap(), "second packing solved")
	_check(
		(
			replay.weighing(1)
			== {"target": 5, "grams": false, "loads": ["3 kg", "2 kg"], "lower": 0, "upper": 0, "hint": false}
		),
		"replace a single record, clear hint and clues"
	)
	_validate_legacy()
	_validate_mixed()


func _validate_legacy() -> void:
	var old := {
		"sandbox": true,
		"mystery": true,
		"discoveries": [0, 1, 2],
		"unwrapped": [0, 2],
		"boards": {"27": "L.R.", "29": "L.R..", "30": "LR...."},
		"lighter": {"0": "LR.."},
		"heavier": {"0": "LRR."},
	}
	var loaded := Book.new(old)
	var expected := {"target": 2, "grams": false, "loads": ["2 kg"], "lower": 1, "upper": 3, "hint": null}
	_check(loaded.weighings == {"0": expected}, "legacy only reports an intact open balance")
	_check(loaded.weighing(-1).is_empty() and loaded.weighing(12).is_empty(), "unknown toy")
	loaded = Book.new(JSON.parse_string(JSON.stringify(loaded.snapshot())))
	_check(loaded.weighing(0) == expected, "migrated hints remain unknown")
	loaded.box = 3
	loaded.boards[str(loaded.current())] = "L..R.R"
	_check(loaded.unwrap() and loaded.weighing(3).hint == null, "in-progress legacy hint unknown")
	var damaged := {
		"discoveries": [0, 1, 2, 3, 4, 5, 6, 8],
		"cargo_hints": {"34": true, "-1": true, "other": true},
		"weighings":
		{
			"0": {"packing": 0, "board": "L.R.", "hint": "true", "lower": "LRR.", "upper": "LR.."},
			"1": {"packing": 0, "board": "L...R", "hint": false, "lower": "L....", "upper": 42},
			"2": {"packing": .5, "board": "LR.R."},
			"3": {"packing": 3, "board": "L..R.R"},
			"4": {"packing": 0, "board": "LR.."},
			"5": {"packing": 0, "board": false},
			"6": null,
			"7": {"packing": 0, "board": "L.R.R."},
			"8": {"packing": 0, "board": "R.L.."},
		}
	}
	var repaired := Book.new(damaged)
	_check(repaired.weighings.size() == 2, "discard unverified or undiscovered results")
	_check(repaired.snapshot().cargo_hints.is_empty(), "discard unknown hint IDs")
	for i in 2:
		var row := repaired.weighing(i)
		_check(row.lower == 0 and row.upper == 0, "discard implausible comparisons")
	_check(repaired.weighing(0).hint == null and repaired.weighing(1).hint == false, "type-check hints")


func _validate_mixed() -> void:
	var book := Book.new({})
	book.sandbox = true
	book.mystery = true
	book.box = 8
	book.boards[str(book.current())] = "LR..R"
	_check(book.unwrap() and book.weighing(8).loads == ["500 g", "500 g"], "retain actual duplicate labels")
	book.repack()
	var order := Order.new(book.current())
	book.observe(order, "L.R..")
	book.observe(order, "LRR..")
	book.boards[str(book.current())] = "L.RR."
	_check(book.unwrap(), "weigh mixed cargo")
	book.repack()
	book.request_hint(Order.new(book.current()))
	var copy := Book.new(JSON.parse_string(JSON.stringify(book.snapshot())))
	var expected := {
		"target": 1250, "grams": true, "loads": ["1 kg", "250 g"], "lower": 1000, "upper": 1500, "hint": false
	}
	_check(copy.weighing(8) == expected, "mixed labels, gram comparisons and an independent pending hint")


func _check(ok: bool, label: String) -> void:
	if not ok:
		if failures < 6:
			push_error(label)
		failures += 1
