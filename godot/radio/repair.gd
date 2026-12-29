extends RefCounted
## Pure puzzle state. Reward is returned by send exactly once for each edit → sent transition.

const Book := preload("res://radio/messages.gd")
const VERSION := 1
const TOOLS := ["Drop e", "Keep e", "Double p", "Keep one p", "y to i", "Keep y"]

var index := 0
var trip := 0
var channel := 0
var stage := "story"
var task: Dictionary
var filled: Array = []
var help := false
var focus := 0
var history: Array[Array] = []
var feedback := ""


func restore(data: Dictionary) -> void:
	index = 0
	trip = 0
	stage = "story"
	var version: Variant = data.get("version")
	if (version is int or version is float) and version == VERSION:
		index = _number(data.get("index"), Book.TOTAL - 1)
		trip = _number(data.get("trip"), 999999)
		var saved: Variant = data.get("stage")
		if saved is String and (saved in ["edit", "sent"] or (saved == "sky" and index == Book.TOTAL - 1)):
			stage = saved
		elif index % Book.PER_CHANNEL:
			stage = "edit"
	_load()
	if stage == "edit":
		var previous: Variant = data.get("pieces", [])
		if previous is Array and previous.size() == filled.size():
			for i in previous.size():
				var part: Variant = previous[i]
				if part is String and part in task.pieces and not part in filled and compatible(part, i):
					filled[i] = part
		help = data.get("help") is bool and data.help
		focus = filled.find("")
		if help:
			feedback = task.clue
	elif stage in ["sent", "sky"]:
		filled = task.answer.duplicate()
		focus = -1
		feedback = task.result


func _number(value: Variant, top: int) -> int:
	if value is int or value is float:
		return clampi(int(value), 0, top)
	return 0


func _load() -> void:
	channel = floori(index / float(Book.PER_CHANNEL))
	task = Book.job(index, trip)
	filled.resize(task.answer.size())
	filled.fill("")
	help = false
	focus = 0
	feedback = ""
	history.clear()


func snapshot() -> Dictionary:
	return {
		"version": VERSION,
		"index": index,
		"trip": trip,
		"stage": stage,
		"pieces": filled.duplicate(),
		"help": help,
	}


func advance() -> void:
	match stage:
		"story":
			stage = "edit"
		"sent":
			if index == Book.TOTAL - 1:
				stage = "sky"
			else:
				index += 1
				stage = "story" if index % Book.PER_CHANNEL == 0 else "edit"
				_load()
		"sky":
			trip = (trip + 1) % 1000000
			index = 0
			stage = "story"
			_load()


func sentence() -> String:
	return Book.message(task, filled)


func compatible(part: String, slot: int) -> bool:
	return task.stem.is_empty() or (slot == 0) == (part in TOOLS)


func _remember() -> void:
	history.append(filled.duplicate())
	if history.size() > 32:
		history.pop_front()


func undo() -> String:
	if stage != "edit":
		return ""
	if history.is_empty():
		feedback = "Try fitting a part. Undo will bring it back."
		return "click"
	filled = history.pop_back()
	focus = filled.find("")
	feedback = ""
	return "undo"


func open_slot(slot: int) -> String:
	if stage != "edit":
		return ""
	focus = slot
	feedback = ""
	if filled[slot] != "":
		_remember()
		filled[slot] = ""
		return "undo"
	return "click"


func put(part: String, slot: int = -1) -> String:
	if stage != "edit" or not part in task.pieces:
		return ""
	var old_slot := filled.find(part)
	if slot == -1:
		if old_slot != -1:
			return open_slot(old_slot)
		slot = focus
	if not task.stem.is_empty():
		# A suffix always snaps to the end, even if a child reaches for it first.
		slot = 0 if part in TOOLS else 1
	if slot < 0:
		feedback = "Tap a fitted piece to replace it, or send your message."
		return "click"
	if slot == old_slot:
		return ""
	_remember()
	if old_slot >= 0:
		filled[old_slot] = filled[slot]
	filled[slot] = part
	focus = filled.find("")
	feedback = ""
	return "place"


func assist() -> String:
	if stage != "edit":
		return ""
	if filled == task.answer:
		feedback = "The words fit. Send the message to see what happens!"
		return "click"
	if not help:
		help = true
		feedback = task.clue
		return "click"
	for i in filled.size():
		if filled[i] != task.answer[i]:
			put(task.answer[i], i)
			feedback = "Bit fitted one piece. Look at the message, then try the next part."
			if filled == task.answer:
				feedback = "All the parts fit. Send your message!"
			return "place"
	return ""


func send() -> int:
	if stage != "edit":
		return 0
	if filled == task.answer:
		stage = "sent"
		feedback = task.result
		history.clear()
		return 3 if (index + 1) % Book.PER_CHANNEL == 0 else 1
	if "" in filled:
		feedback = "Slot %d still needs a piece. Tap one below or ask for a clue." % (filled.find("") + 1)
		focus = filled.find("")
		return 0
	_remember()
	feedback = Book.reply(index, task, filled)
	for i in filled.size():
		if filled[i] != task.answer[i]:
			filled[i] = ""
	focus = filled.find("")
	help = true
	return 0
