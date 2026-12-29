extends RefCounted

## One device, six independent story bookmarks. Complete the next stage on
## answer, before any optional celebration or cutscene can be interrupted.
const VERSION := 1
const REQUESTED := 1
const RETRY := 2
const MATHS_TOOL := 4
const DRAWING := 8
const OLDER_HINT := 16
const GUIDED := 32
const CLUES := 64
const SAVE := "user://captain.json"
const DEFAULTS := {
	"mute": false,
	"voice": true,
	"music": true,
	"effects": true,
	"assist": true,
	"reduced": false,
	"automatic_reading": false
}
const PHASES := ["intro", "brief", "flight", "walk", "task", "close", "reward", "complete"]
const MIRROR_TURN := 152
const ADDONS := ["ship", "draft", "paint", "round", "fleet"]
const CLUB := ["haven", "radio", "courier", "rail"]
var atlas: Dictionary
var options := DEFAULTS.duplicate()
var progress: Array[Dictionary] = []
var active := -1
var sparks := 0
var ship := ""
var fleet: Dictionary = {}
var projects: Dictionary = {}
var plays: Dictionary = {}
var replies: Dictionary = {}
var outfit: Dictionary = {}
var gadget := 0
var draft := ""
var paint := 0
var round := 0
var friends: Array[String] = []
var companion := ""
var counts: Dictionary = {}
# Keep retired revisions in the last 80 turns, but never offer a different
# question under their help record. A restored revision becomes visible again.
var _history: Array = []
var logbook: Array:
	get:
		return _history.filter(func(row: Dictionary) -> bool: return row.seed >= 0)
var path := SAVE
var saved := true
var can_write := true
var run: Dictionary:
	get:
		return progress[maxi(0, active)]


static func blank() -> Dictionary:
	return {
		"at": 0,
		"phase": "intro",
		"coins": [],
		"help": false,
		"support": 0,
		"started": false,
		"replays": 0,
		"start": 0,
		"earned": 0,
		"seed": 0
	}


func _init() -> void:
	atlas = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json"))
	assert(atlas.items.size() == 162)
	for topic: Dictionary in atlas.topics:
		var ids: Array[int] = []
		ids.assign(topic.ids)
		topic.ids = ids
	for i in atlas.books.size():
		progress.append(blank())


static func _integer(data: Dictionary, key: String, end: int, first: int = 0) -> int:
	var value: Variant = data.get(key, first)
	if value is float or value is int:
		return clampi(int(value), first, end)
	return first


static func _board(value: Variant) -> String:
	if value is String and value.length() == 42:
		for i in 42:
			if not value[i] in "01234" or ((i % 7 == 3 or i in [36, 40]) and value[i] != "1"):
				return ""
		return value
	return ""


static func read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	if not data.get("progress") is Array or data.progress.size() != 6:
		return {}
	return data


func _bind_question(row: Dictionary, id: int, slot: int) -> void:
	row.seed = slot
	row.revision = atlas.items[id].variants[slot].revision


func _saved_slot(id: int, row: Dictionary) -> int:
	var variants: Array = atlas.items[id].variants
	# Only legacy v1 saves without a revision may rely on the numeric slot.
	if not row.has("revision"):
		var slot: Variant = row.get("seed")
		if (slot is int or slot is float) and slot >= 0 and slot < variants.size() and slot == int(slot):
			return int(slot)
	elif row.revision is String:
		for slot in variants.size():
			if variants[slot].revision == row.revision:
				return slot
	return -1


func resume() -> void:
	var data := read_file(path)
	if data.is_empty():
		data = read_file(path + ".new")
	if data.is_empty():
		data = read_file(path + ".bak")
	if data.is_empty():
		return
	if data.get("version") != VERSION:
		can_write = false
		saved = false
		return
	active = _integer(data, "active", 5, -1)
	sparks = _integer(data, "sparks", 9999999)
	gadget = _integer(data, "gadget", 2)
	if data.get("outfit") is Dictionary:
		outfit = preload("res://locker/wardrobe.gd").new(data.outfit, sparks).save()
	if data.get("plays") is Dictionary:
		plays = preload("res://theatre/reel.gd").valid(data.plays)
	if data.get("replies") is Dictionary:
		for i in 18:
			var choice: Variant = data.replies.get(str(i))
			if (choice is float or choice is int) and (choice == 0 or choice == 1):
				replies[str(i)] = int(choice)
	paint = _integer(data, "paint", 4)
	round = _integer(data, "round", 999999)
	ship = _board(data.get("ship"))
	draft = _board(data.get("draft"))
	if data.get("fleet") is Dictionary:
		fleet = data.fleet
	if data.get("projects") is Dictionary:
		for key: String in CLUB:
			if data.projects.get(key) is Dictionary:
				projects[key] = data.projects[key]
	if data.get("friends") is Array:
		for id in data.friends:
			if id is String and not id in friends:
				friends.append(id)
	if data.get("companion") in friends:
		companion = data.companion
	if data.get("options") is Dictionary:
		for key: String in options:
			if data.options.get(key) is bool:
				options[key] = data.options[key]
	if data.get("counts") is Dictionary:
		for i in atlas.items.size():
			var n := _integer(data.counts, str(i), 999999)
			if n > 0:
				counts[str(i)] = n
	if data.get("logbook") is Array:
		for item in data.logbook.slice(-80):
			if (
				item is Dictionary
				and item.get("id") is float
				and item.id >= 0
				and item.id < atlas.items.size()
				and item.id == int(item.id)
				and item.get("help") is bool
			):
				var id := int(item.id)
				var slot := _saved_slot(id, item)
				var row := {"id": id, "help": item.help, "support": _support_from(item)}
				if slot >= 0:
					_bind_question(row, id, slot)
				elif item.get("revision") is String and not item.revision.is_empty():
					row.seed = -1
					row.revision = item.revision
				else:
					continue
				_history.append(row)
	for i in progress.size():
		if not data.progress[i] is Dictionary:
			continue
		var point: Dictionary = data.progress[i]
		var cursor := _integer(point, "at", 27)
		var stage_name: Variant = point.get("phase")
		if stage_name not in PHASES:
			continue
		var page := progress[i]
		page.at = cursor
		page.phase = stage_name
		if cursor == 27 and not page.phase in ["close", "reward", "complete"]:
			page.phase = "complete"
		if cursor == 0 and page.phase in ["close", "reward", "complete"]:
			page.phase = "intro"
		page.start = _integer(point, "start", sparks)
		page.earned = _integer(point, "earned", sparks) if point.has("earned") else sparks - page.start
		page.replays = _integer(point, "replays", 99999)
		page.started = point.get("started") == true
		page.help = point.get("help") == true
		page.support = _support_from(point)
		var station := i * 27 + cursor
		if page.phase == "task" or (page.phase == "walk" and station == MIRROR_TURN):
			var slot := _saved_slot(station, point)
			if slot < 0:
				# This attempt no longer exists. Start a fresh one at the same station.
				page.help = false
				page.support = 0
				slot = 0
			_bind_question(page, station, slot)
		if point.get("coins") is Array:
			for id in point.coins:
				if id is String:
					page.coins.append(id)


static func _support_from(row: Dictionary) -> int:
	if row.has("support"):
		return _integer(row, "support", 127)
	return OLDER_HINT if row.get("help") == true else 0


static func support_label(flags: int) -> String:
	if flags & CLUES:
		return "Retry and clues" if flags & RETRY else "Pip’s clues"
	if flags & GUIDED:
		return "Retry and Pip" if flags & RETRY else "Try with Pip"
	var hint: int = flags & (REQUESTED | RETRY)
	if hint == (REQUESTED | RETRY):
		return "Hint and retry"
	if hint == REQUESTED:
		return "Hint requested"
	if hint == RETRY:
		return "Retry clue"
	if flags & OLDER_HINT:
		return "Clue shown"
	if flags & (MATHS_TOOL | DRAWING):
		return "Tool opened"
	return "No clue shown"


func store() -> void:
	if not can_write:
		return
	var file := FileAccess.open(path + ".new", FileAccess.WRITE)
	saved = false
	if not file:
		return
	file.store_string(
		JSON.stringify(
			{
				"version": VERSION,
				"active": active,
				"progress": progress,
				"options": options,
				"sparks": sparks,
				"friends": friends,
				"companion": companion,
				"ship": ship,
				"draft": draft,
				"paint": paint,
				"fleet": fleet,
				"projects": projects,
				"plays": plays,
				"replies": replies,
				"outfit": outfit,
				"gadget": gadget,
				"round": round,
				"counts": counts,
				"logbook": _history
			}
		)
	)
	file.flush()
	if file.get_error() != OK:
		file.close()
		return
	file.close()
	var dir := DirAccess.open("user://")
	if not dir:
		return
	if FileAccess.file_exists(path) and not read_file(path).is_empty():
		if dir.rename(path, path + ".bak") != OK:
			return
	saved = dir.rename(path + ".new", path) == OK


func start(episode: int) -> void:
	active = episode
	if run.phase == "complete":
		var past: int = run.replays + 1
		progress[active] = blank()
		run.replays = past
	run.started = true
	store()


func set_phase(phase: String) -> void:
	assert(phase in PHASES)
	run.phase = phase
	if phase == "flight":
		run.start = sparks
		run.earned = 0
		run.coins = []
	if phase == "task":
		var id := active * 27 + int(run.at)
		# Mirror Vale follows the very same flash for two stations. A
		# separate practice turn must never move the hands of that clock.
		var slot := seed_for(id)
		if id == MIRROR_TURN:
			slot = posmod(int(run.seed), atlas.items[id].variants.size())
		# A voice-guided first demonstration belongs in the adventure even if
		# someone has already tried the same exercise through Quick play.
		if active == 0 and run.replays == 0 and run.at in [0, 9, 18]:
			slot = 0
		_bind_question(run, id, slot)
	store()


func seed_for(id: int) -> int:
	var size: int = atlas.items[id].variants.size()
	var seen := int(counts.get(str(id), 0))
	for i in range(_history.size() - 1, -1, -1):
		var entry: Dictionary = _history[i]
		if entry.id == id and entry.seed >= 0:
			return (int(entry.seed) + 1) % size
	return seen % size


func solve(id: int, seed_index: int, help: bool, practice: bool, support: int = 0) -> void:
	if not practice:
		assert(id == active * 27 + int(run.at))
		run.at += 1
		run.earned += 3
		run.phase = "walk"
		if int(run.at) % 3 == 0:
			run.phase = "close" if int(run.at) % 9 == 0 else "reward"
		run.help = false
		run.support = 0
		run.erase("revision")
		if id == MIRROR_TURN - 1:
			# A restart can happen on the walk between the two clock questions.
			_bind_question(run, MIRROR_TURN, seed_index % atlas.items[MIRROR_TURN].variants.size())
	sparks += 3
	counts[str(id)] = int(counts.get(str(id), 0)) + 1
	var row := {"id": id, "help": help, "support": support}
	_bind_question(row, id, seed_index)
	_history.append(row)
	if _history.size() > 80:
		_history.pop_front()
	store()


func completed(i: int) -> bool:
	return progress[i].at == 27 or progress[i].replays > 0


func project_label(index: int) -> String:
	var data: Dictionary = projects.get(CLUB[index], {})
	if data.is_empty():
		return ""
	match CLUB[index]:
		"haven":
			return "My village" if data.get("current", "home") == "home" else "My project"
		"radio":
			var channel := floori(_integer(data, "index", 35) / 6.0) + 1
			return "Fireworks" if data.get("stage") == "sky" else "Channel %d" % channel
		"courier":
			if data.get("mystery") == true:
				return "Mystery cargo"
			return (
				"Free play" if data.get("sandbox") == true else "Job %d" % (_integer(data, "active", 23) + 1)
			)
		"rail":
			var row := _integer(data, "level", 24)
			return "Train table" if row == 24 else "Ticket %d" % (row + 1)
	return ""


func config(episode: int, index: int, free: bool = false) -> Dictionary:
	return {
		"episode": episode,
		"zone": floori(index / 9.0),
		"leg": floori(index / 3.0) % 3,
		"stage": index % 3,
		"paint": paint,
		"ship": ship,
		"outfit": outfit.duplicate(true),
		"gadget": gadget,
		"reduced": options.reduced,
		"free": free,
		"assist": options.assist,
		"collected": [] if free else run.coins,
		"friends": friends.duplicate(),
		"selected_friend": companion
	}
