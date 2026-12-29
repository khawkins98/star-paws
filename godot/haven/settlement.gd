extends RefCounted

## A cell contains [piece key, paint index, quarter turns]. Empty means grass
## at ground level or air above. A drag is one transaction for undo and redo.
const Plan = preload("res://haven/plans.gd")
const Friend = preload("res://world/companion.gd")
const HALF := 5
const LEVELS := 6
const HISTORY := 48
const SIDE := 2.42
const SCALE := Vector3.ONE * SIDE
const COLOURS := ["ffb31c", "47cf73", "3f9cff", "ff526d", "ad69ff", "fff5dd"]
const TONES := ["Gold", "Leaf", "Blue", "Pink", "Violet", "Snow"]
const GROUPS := ["Build", "Garden", "Homes", "Toys"]
const KIT := [
	"brick",
	"timber",
	"path",
	"window",
	"roof",
	"deck",
	"pine",
	"apple",
	"flowers",
	"pond",
	"lamp",
	"fountain",
	"tent",
	"cottage",
	"tower",
	"gate",
	"fire",
	"windmill",
	"spring",
	"pinwheel",
	"stage",
	"rocket",
	"scope",
	"carousel",
]
const TITLES := [
	"Brick",
	"Wood",
	"Path",
	"Window",
	"Roof",
	"Deck",
	"Pine",
	"Apple",
	"Flowers",
	"Pond",
	"Light",
	"Fountain",
	"Tent",
	"Cottage",
	"Tower",
	"Gate",
	"Campfire",
	"Mill",
	"Spring",
	"Spinner",
	"Disco",
	"Rocket",
	"Scope",
	"Ride"
]
const MILESTONES := {"fountain": 20, "windmill": 45, "rocket": 75, "scope": 115, "carousel": 160}
const STACK := ["brick", "timber", "window", "deck"]
const HOUSES := ["cottage", "tent", "tower", "windmill", "roof"]

var worlds: Dictionary = {}
var cells: Dictionary = {}
var homes: Dictionary = {}
var earned: Array[String] = []
var current := "home"
var plans: Dictionary = {}
var dark := false
var changes: Dictionary = {}
var brushes: Array = []
var future: Array = []


func _init() -> void:
	for i in Plan.TASKS.size():
		var design := Plan.new(i)
		plans[design.key] = design


static func name_for(kind: String) -> String:
	return TITLES[maxi(0, KIT.find(kind))]


static func point(at: Vector3i) -> Vector3:
	return Vector3(at) * SIDE


static func column(at: Vector3) -> Vector3i:
	return Vector3i(roundi(at.x / SIDE), 0, roundi(at.z / SIDE))


static func valid(at: Vector3i) -> bool:
	return abs(at.x) <= HALF and abs(at.z) <= HALF and at.y >= 0 and at.y < LEVELS


static func _integer(v: Variant) -> bool:
	return v is int or (v is float and is_finite(v) and v == floorf(v) and absf(v) < 10000.)


static func _cell(row: Variant) -> bool:
	if not row is Array or row.size() < 3:
		return false
	for i in 3:
		if not _integer(row[i]):
			return false
		if row[i] < -HALF or row[i] > HALF:
			return false
	return row[1] >= 0 and row[1] < LEVELS


static func _piece(value: Variant) -> bool:
	if not value is Array:
		return false
	if value.is_empty():
		return true
	return (
		value.size() == 3
		and value[0] is String
		and value[0] in KIT
		and _integer(value[1])
		and value[1] >= 0
		and value[1] < COLOURS.size()
		and _integer(value[2])
		and value[2] >= 0
		and value[2] < 4
	)


static func _clean(v: Array) -> Array:
	return [] if v.is_empty() else [v[0], int(v[1]), int(v[2])]


static func _place(v: Array) -> Vector3i:
	return Vector3i(int(v[0]), int(v[1]), int(v[2]))


static func _history(rows: Variant) -> Array:
	var result: Array = []
	if not rows is Array:
		return result
	for batch in rows.slice(maxi(0, rows.size() - HISTORY)):
		if not batch is Array:
			continue
		var copy: Array = []
		for row in batch:
			if not _cell(row) or row.size() != 5 or not _piece(row[3]) or not _piece(row[4]):
				continue
			copy.append([int(row[0]), int(row[1]), int(row[2]), _clean(row[3]), _clean(row[4])])
		if not copy.is_empty():
			result.append(copy)
	return result


func read(data: Dictionary) -> void:
	worlds.clear()
	changes.clear()
	earned.clear()
	if data.get("earned") is Array:
		for key in data.earned:
			if key is String and plans.has(key) and key not in earned:
				earned.append(key)
	if data.get("plots") is Dictionary:
		for key in data.plots:
			if key != "home" and not plans.has(key):
				continue
			var plot: Variant = data.plots[key]
			if not plot is Dictionary or not plot.get("cells") is Array:
				continue
			var loaded: Dictionary = {}
			for row in plot.cells:
				if not _cell(row) or row.size() != 4 or not _piece(row[3]) or row[3].is_empty():
					continue
				loaded[_place(row)] = _clean(row[3])
			var residents: Dictionary = {}
			if plot.get("homes") is Array:
				for row in plot.homes:
					if not _cell(row) or row.size() != 4 or not _resident(row[3]):
						continue
					var place := _place(row)
					if not residents.values().has(place):
						residents[row[3]] = place
			worlds[key] = {
				"cells": loaded,
				"homes": residents,
				"undo": _history(plot.get("undo")),
				"redo": _history(plot.get("redo"))
			}
	dark = data.get("dark") is bool and data.dark
	var key: Variant = data.get("current", "home")
	visit(key if key is String and plans.has(key) else "home")


func snapshot() -> Dictionary:
	var plots: Dictionary = {}
	for key in worlds:
		var plot: Dictionary = worlds[key]
		var records: Array = []
		for pos: Vector3i in plot.cells:
			records.append([pos.x, pos.y, pos.z, plot.cells[pos].duplicate()])
		var residents: Array = []
		for person: String in plot.homes:
			var house: Vector3i = plot.homes[person]
			residents.append([house.x, house.y, house.z, person])
		plots[key] = {
			"cells": records,
			"homes": residents,
			"undo": plot.undo.duplicate(true),
			"redo": plot.redo.duplicate(true)
		}
	return {"v": 1, "plots": plots, "earned": earned.duplicate(), "dark": dark, "current": current}


func visit(key: String) -> void:
	close_stroke()
	current = key if plans.has(key) else "home"
	if not worlds.has(current):
		var initial: Dictionary = Plan.village() if current == "home" else plans[current].seed.duplicate(true)
		worlds[current] = {"cells": initial, "homes": {}, "undo": [], "redo": []}
	var local: Dictionary = worlds[current]
	cells = local.cells
	homes = local.homes
	brushes = local.undo
	future = local.redo


func plan() -> Plan:
	return plans.get(current)


# Addresses stay attached to the land so undo can also bring a family home.
static func _resident(id: Variant) -> bool:
	return id is String and (id in ["bit", "pip"] or id in Friend.IDS)


func house_at(cell: Vector3i) -> bool:
	return cells.has(cell) and cells[cell][0] in HOUSES


func housed(id: String) -> bool:
	return homes.has(id) and house_at(homes[id])


func who_lives_at(cell: Vector3i) -> String:
	var key: Variant = homes.find_key(cell)
	return key if key is String and house_at(cell) else ""


func invite(id: String, cell: Vector3i) -> bool:
	if not house_at(cell) or (not id.is_empty() and not _resident(id)):
		return false
	var old := who_lives_at(cell)
	if old == id:
		return false
	homes.erase(old)
	if not id.is_empty():
		homes[id] = cell
	return true


func recognise() -> bool:
	if current == "home" or current in earned:
		return false
	if not plan().missing(cells).is_empty():
		return false
	earned.append(current)
	return true


func highest(cell: Vector3i) -> int:
	for y in range(LEVELS - 1, -1, -1):
		cell.y = y
		if cells.has(cell):
			return y
	return -1


func site(column_cell: Vector3i, level: int, erase: bool, kind: String) -> Vector3i:
	if level >= 0:
		column_cell.y = level
		return column_cell
	var y := highest(column_cell)
	column_cell.y = maxi(0, y)
	if erase or y < 0:
		return column_cell
	var value: Array = cells[column_cell]
	if value[0] in STACK:
		column_cell.y += 1
	elif kind in STACK and value[0] == "tower":
		column_cell.y += 1
	return column_cell


func _write(cell: Vector3i, piece: Array) -> void:
	if piece.is_empty():
		cells.erase(cell)
	else:
		cells[cell] = piece


func brush(cell: Vector3i, piece: Array) -> bool:
	if not valid(cell) or not _piece(piece):
		return false
	var old: Array = cells.get(cell, [])
	if old == piece:
		return false
	if not changes.has(cell):
		changes[cell] = old
	_write(cell, piece.duplicate())
	return true


func close_stroke() -> bool:
	if changes.is_empty():
		return false
	var batch: Array = []
	for cell: Vector3i in changes:
		var last: Array = cells.get(cell, [])
		if last != changes[cell]:
			batch.append([cell.x, cell.y, cell.z, changes[cell], last])
	changes.clear()
	if batch.is_empty():
		return false
	brushes.append(batch)
	if brushes.size() > HISTORY:
		brushes.pop_front()
	future.clear()
	return true


func history(redo: bool) -> bool:
	close_stroke()
	var source := future if redo else brushes
	if source.is_empty():
		return false
	var batch: Array = source.pop_back()
	for delta: Array in batch:
		_write(_place(delta), delta[4] if redo else delta[3])
	var dest := brushes if redo else future
	dest.append(batch)
	return true
