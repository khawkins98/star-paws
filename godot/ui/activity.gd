extends RefCounted

## Review the saves written by the games themselves. A stamp means a
## delivery arrived or a project was built. No hidden score for assistance.
const UI := preload("res://ui/kit.gd")
const Pilot := preload("res://game/pilot.gd")
const Homes := preload("res://haven/plans.gd")
const Book := preload("res://radio/messages.gd")
const Radio := preload("res://radio/repair.gd")
const Freight := preload("res://courier/order.gd")
const FreightBook := preload("res://courier/logbook.gd")
const Mystery := preload("res://courier/mystery.gd")
const Railway := preload("res://rail/tickets.gd")
const NAMES := ["Star Haven", "Word Works", "Star Freight", "Cloudline Express"]
const SYMBOLS := ["House", "Radio", "Magnet", "Route"]
const UNITS := ["projects built", "messages sent", "jobs delivered", "tickets stamped"]
const TOTAL := [8, 36, 24, 24]
const TITLES := ["Project", "Message", "Job", "Ticket"]
const HOME_ASK := [
	"What colour comes after blue? Can you continue the pattern for two more tiles?",
	"How many rows of four make twelve? Could you arrange twelve tiles another way?",
	"How tall would the towers be if we shared two more blocks equally?",
	"How many bricks can Pip walk under? What would change if we raised the roof?",
	"Which tree is closest to the middle? Where will its reflection be?",
	"Predict how many blocks a fifth step would need. How do you know?",
	"Why is twelve enough? What happens if we count all four corners twice?",
	"Look along a diagonal. What colour will the next tile be? Why?",
]
const WORD_ASK := [
	"Cover the first part. How does the meaning change when you put it back?",
	"Can you put this word into a sentence? How does the ending help?",
	"Write the base word. Which letter changes when you add the ending?",
	"Say the other word aloud. Why does only one spelling fit the story?",
	"Read it with and without the mark. What changes for the listener?",
	"Could you think up a new message for Bit that uses the same idea?"
]
const FREIGHT_ASK := [
	"Which way would the balance tip if the right pan lost 1 kg? How could we make it level again?",
	"Could two parcels replace one heavy parcel? Predict the new total before trying.",
	"What could you swap to keep the total the same? Explain your plan before moving a parcel.",
	"Which parcels could replace 1 kg? What would happen if we added 250 g to just one pan?"
]
const RAIL_ASK := [
	"Trace it in the air first. Where does the train turn and which way will it face?",
	"How would you explain where to turn to someone who can’t see your screen?",
	"How far does the train travel in two steps? How could you check the full distance?",
	"Can you make another route that visits the same stops? Which part would change?"
]

var which := 2
var slot := 0
var state: Dictionary
var cards: Array[Dictionary] = []
var mystery := false
var toy_count := 0


func selected() -> int:
	return slot + Freight.JOURNEY if mystery else slot


static func _has(data: Dictionary, key: String, id: Variant) -> bool:
	if not data.get(key) is Array:
		return false
	# JSON parses every number as a float, and Array.has is type-strict.
	for value: Variant in data[key]:
		if value is float and id is int and value == float(id):
			return true
		if typeof(value) == typeof(id) and value == id:
			return true
	return false


func prepare(pilot: Pilot, game: int, chosen: int = -1) -> void:
	which = game
	state = pilot.projects.get(Pilot.CLUB[game], {})
	var wave := Radio.new()
	if game == 1:
		wave.restore(state)
	slot = 0
	cards.clear()
	mystery = which == 2 and chosen >= Freight.JOURNEY
	if which == 2:
		var book := FreightBook.new(state)
		toy_count = book.discoveries.size()
		if mystery:
			for i in Mystery.SIZE:
				cards.append(_mystery(i, book))
			slot = clampi(chosen - Freight.JOURNEY, 0, Mystery.SIZE - 1)
			return
	for i in TOTAL[which]:
		var entry: Dictionary
		match game:
			0:
				entry = _home(i)
			1:
				entry = _radio(i, wave)
			2:
				entry = _cargo(i)
			_:
				entry = _track(i)
		cards.append(entry)
		if entry.done:
			slot = i
	if chosen >= 0:
		slot = clampi(chosen, 0, cards.size() - 1)


func _home(i: int) -> Dictionary:
	var row: Array = Homes.TASKS[i]
	return {
		"done": _has(state, "earned", row[0]),
		"title": row[1],
		"goal": row[2],
		"detail": row[3],
		"ask": HOME_ASK[i]
	}


func _radio(i: int, wave: Radio) -> Dictionary:
	var row := Book.job(i, wave.trip)
	var sent := i < wave.index or (i == wave.index and wave.stage in ["sent", "sky"])
	return {
		"done": sent,
		"title": row.title,
		"goal": row.goal,
		"detail": "Model answer   •   " + Book.message(row, row.answer),
		"ask": WORD_ASK[i / 6]
	}


func _cargo(i: int) -> Dictionary:
	var job := Freight.new(i)
	var sent := _has(state, "completed", i)
	var status := ""
	var note := "Tip   •   " + job.tip
	var key := str(i)
	if sent:
		if state.get("hints") is Dictionary and state.hints.get(key) is bool:
			status = "Delivered   •   Hint used" if state.hints[key] else "Delivered   •   No hint requested"
		else:
			status = "Delivered   •   Hint use unknown"
		if state.get("sent") is Dictionary and job.valid(state.sent.get(key)):
			var loadout: String = state.sent[key]
			if job.matches(loadout):
				var pans := [[], []]
				for n in loadout.length():
					if loadout[n] != ".":
						pans[0 if loadout[n] == "L" else 1].append(job.label(n))
				note = "Last delivery\n%s  =  %s" % [" + ".join(pans[0]), " + ".join(pans[1])]
	return {
		"done": sent,
		"status": status,
		"title": job.name,
		"goal": job.goal(),
		"detail": note,
		"ask": FREIGHT_ASK[i / 6]
	}


func _mystery(i: int, book: FreightBook) -> Dictionary:
	var revealed := i in book.discoveries
	var case := book.weighing(i)
	var card := {
		"title": Mystery.TOYS[i][0] if revealed else "Mystery parcel",
		"done": revealed,
		"goal": "Match the hidden mass using known parcels.",
		"detail":
		(
			"The toy is in the collection. There are no earlier clues on file."
			if revealed
			else "The first load is a guess. Each tilt gives us a bound to test."
		),
		"ask":
		"Would you try a small parcel first, or a heavy one? How will you know whether to add or remove a parcel?"
	}
	if case.is_empty():
		return card
	var unit := " g" if case.grams else " kg"
	var mass := str(case.target) + unit
	card.status = "Revealed   •   Hint use unknown"
	if case.hint is bool:
		card.status = "Revealed   •   Hint used" if case.hint else "Revealed   •   No hint requested"
	var bounds: PackedStringArray = []
	if case.lower > 0:
		bounds.append("more than " + str(case.lower) + unit)
	if case.upper > 0:
		bounds.append("less than " + str(case.upper) + unit)
	card.goal = (
		"Closest clues   •   " + " and ".join(bounds)
		if bounds.size()
		else "A match with no recorded comparison."
	)
	card.detail = "Last match\n%s  =  %s" % [mass, " + ".join(case.loads)]
	card.ask = (
		"Before moving a parcel, can you predict which pan would sink if we took %s off the right? What could we put back?"
		% case.loads.back()
	)
	return card


func _track(i: int) -> Dictionary:
	var row: Array = Railway.ROWS[i]
	return {
		"done": _has(state, "medals", i),
		"title": row[0],
		"goal": row[1],
		"detail": "One route   •   " + row[4].replace(" ", " → "),
		"ask": RAIL_ASK[i / 6]
	}


func draw(page: Control, choose: Callable, play: Callable, focus_tabs: bool) -> void:
	for i in 4:
		var tab := UI.button(
			page,
			Rect2(68 + 370 * i, 147, 351, 70),
			NAMES[i],
			choose.bind(i, -1),
			SYMBOLS[i],
			"mint" if i == which else "blue",
			30
		)
		if focus_tabs and i == which:
			UI.focus(tab)
	var box := UI.panel(page, Rect2(69, 244, 600, 542))
	var done := cards.filter(func(row: Dictionary) -> bool: return row.done).size()
	var units: String = "toys found" if mystery else UNITS[which]
	var title: String = "Toy" if mystery else TITLES[which]
	UI.label(box, Rect2(24, 16, 552, 62), "%d of %d %s" % [done, cards.size(), units], 34, UI.MINT, UI.TITLE)
	var rows := ceili(cards.size() / 6.)
	var cols := 6 if which else 4
	var width := 90 if which else 135
	var height := 69 if rows == 6 else 89
	var origin := (263 if which == 2 else 279) - (rows * height) * .5
	for i in cards.size():
		var card := cards[i]
		var status := "Finished" if card.done else "Open"
		var btn := UI.button(
			box,
			Rect2(
				36 + (i % cols) * width, origin + floori(float(i) / cols) * height, width - 11, height - 10
			),
			str(i + 1),
			choose.bind(which, i + Freight.JOURNEY if mystery else i),
			"",
			"gold" if i == slot else ("mint" if card.done else "blue"),
			31,
			"%s %d. %s. %s" % [title, i + 1, card.title, status]
		)
		if card.done:
			UI.icon(btn, Rect2(width - 39, 7, 21, 21), "Check", UI.INK)
		if not focus_tabs and i == slot:
			UI.focus(btn)
	if which == 2:
		var jump := "Delivery jobs" if mystery else "Mystery cargo   •   %d toys" % toy_count
		if not mystery and toy_count == 1:
			jump = "Mystery cargo   •   1 toy"
		var records := FreightBook.new(state)
		var target := 0 if not toy_count else int(records.discoveries.back())
		UI.button(
			box,
			Rect2(34, 456, 531, 65),
			jump,
			choose.bind(2, -1 if mystery else Freight.JOURNEY + target),
			"Box",
			"violet",
			29
		)
	else:
		UI.label(box, Rect2(24, 482, 552, 45), "Choose a number to see the task.", 26, UI.PALE)
	var review := UI.panel(page, Rect2(698, 244, 831, 542), UI.NAVY, UI.LINE)
	var c := cards[slot]
	var badge: String = c.get("status", "")
	if badge.is_empty():
		badge = "Finished" if c.done else "Open"
	UI.label(
		review,
		Rect2(34, 17, 762, 45),
		"%s %d    •    %s" % [title, slot + 1, badge],
		25,
		UI.MINT if c.done else UI.PALE,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	UI.label(review, Rect2(34, 65, 762, 53), c.title, 39, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	UI.label(review, Rect2(34, 119, 762, 71), c.goal, 29, UI.PALE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI.label(review, Rect2(34, 195, 762, 90), c.detail, 27, UI.GOLD, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI.panel(review, Rect2(30, 303, 770, 2), UI.LINE, Color.TRANSPARENT, 0, 0)
	UI.label(
		review, Rect2(34, 317, 762, 100), c.ask, 27, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true
	)
	UI.button(
		review, Rect2(35, 443, 760, 68), "Open " + NAMES[which], play.bind(which), "Gamepad2", "gold", 31
	)
	(
		UI
		. label(
			page,
			Rect2(70, 806, 1460, 64),
			"The game opens at Lucian’s saved place. Playing together can earn sparks. A tick records a finish, even with help.",
			25,
			UI.PALE
		)
	)
