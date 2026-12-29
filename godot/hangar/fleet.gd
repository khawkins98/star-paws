extends RefCounted

## Each entry has its own blocks and paint. The active index remembers the
## selected block ship even when the pilot temporarily flies the Classic.
const Blueprint := preload("res://hangar/blueprint.gd")

var ships: Array[Dictionary] = []
var active := -1
var classic_paint := 0


func _init(data: Variant, plan: Blueprint, paint: int, paints: Array, sparks: int) -> void:
	classic_paint = paint
	if data is Dictionary:
		classic_paint = _paint(data.get("classic_paint"), paints, sparks, paint)
		if data.get("ships") is Array:
			var selected := _number(data.get("active"), data.ships.size(), -1)
			for index in data.ships.size():
				var slot: Variant = data.ships[index]
				if not slot is Dictionary or not slot.get("layout") is String or not Blueprint.valid(slot.layout):
					continue
				var pattern := _number(slot.get("pattern"), Blueprint.PLANS.size(), -1)
				if index == selected:
					active = ships.size()
				add(slot.layout, _paint(slot.get("paint"), paints, sparks, 0), pattern)
	# Preserve a pilot's old draft, including saves made before the fleet.
	# In an interrupted write the equipped ship may differ from the draft.
	if active >= 0 and not plan.has_draft:
		plan.draft = ships[active].layout
	if active == -1 or ships[active].layout != plan.draft:
		active = _recover(plan.draft, paint)
	if not plan.ship.is_empty() and plan.ship != plan.draft:
		active = _recover(plan.ship, paint)
		plan.select(plan.ship)
	if plan.ship.is_empty():
		classic_paint = paint


static func _number(value: Variant, upper: int, fallback: int) -> int:
	# JSON.parse_string returns floats. Validate before narrowing to an int.
	if value is int or value is float:
		if value >= 0 and value < upper and value == floor(value):
			return int(value)
	return fallback


static func _paint(value: Variant, paints: Array, sparks: int, fallback: int) -> int:
	var code := _number(value, paints.size(), fallback)
	return code if int(paints[code].cost) <= sparks else fallback


func _recover(layout: String, paint: int) -> int:
	for i in ships.size():
		if ships[i].layout == layout:
			return i
	return add(layout, paint)


func add(layout: String, paint: int, pattern: int = -1) -> int:
	ships.append({"layout": layout, "paint": paint, "pattern": pattern})
	return ships.size() - 1


func reward(pattern: int, paint: int) -> int:
	var layout: String = Blueprint.PLANS[pattern]
	# Replaying the same puzzle does not fill the fleet with duplicates.
	# If a pilot has customised the original, give them a separate ship.
	for i in ships.size():
		if ships[i].pattern == pattern and ships[i].layout == layout and ships[i].paint == paint:
			return i
	return add(layout, paint, pattern)


func title(index: int) -> String:
	var pattern: int = ships[index].pattern
	var number := 1
	for i in index:
		if ships[i].pattern == pattern:
			number += 1
	if pattern < 0:
		return "Ship %d" % number
	var name: String = Blueprint.NAMES[pattern]
	return name if number == 1 else "%s %d" % [name, number]


func snapshot() -> Dictionary:
	return {"active": active, "classic_paint": classic_paint, "ships": ships.duplicate(true)}
