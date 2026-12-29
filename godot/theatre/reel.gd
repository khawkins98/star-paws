extends RefCounted

## One finished show per friend. Keep drafts in the theatre until the final
## choice, so walking away from an edit doesn't erase yesterday's show.
const Scripts := preload("res://theatre/scripts.gd")
const CAPACITY := 64
const LOW := Vector2(312, 225)
const HIGH := Vector2(1288, 565)
var index := 0
var picks: Array[int] = []
var dots := PackedVector2Array()


func _init(id: int, data: Dictionary = {}) -> void:
	index = clampi(id, 0, Scripts.PLAYS.size() - 1)
	var raw: Variant = data.get("picks")
	if not raw is Array or raw.size() != 3:
		return
	for val: Variant in raw:
		if not (val is int or val is float) or (val != 0 and val != 1):
			picks.clear()
			return
		picks.append(int(val))
	var line: Variant = data.get("trail")
	if not line is Array or line.size() > CAPACITY * 2 or line.size() % 2 != 0:
		return
	for i in range(0, line.size(), 2):
		var x: Variant = line[i]
		var y: Variant = line[i + 1]
		if not (x is int or x is float) or not (y is int or y is float):
			dots.clear()
			return
		dots.append(Vector2(x, y).clamp(LOW, HIGH))


func write() -> Dictionary:
	if picks.size() != 3:
		return {}
	var trail: Array[int] = []
	for p: Vector2 in dots:
		trail.append(roundi(p.x))
		trail.append(roundi(p.y))
	return {"picks": picks.duplicate(), "trail": trail}


static func valid(data: Dictionary) -> Dictionary:
	var shelf: Dictionary = {}
	for i in Scripts.PLAYS.size():
		if data.get(str(i)) is Dictionary:
			var entry := new(i, data[str(i)]).write() as Dictionary
			if not entry.is_empty():
				shelf[str(i)] = entry
	return shelf


func add_dot(where: Vector2) -> void:
	where = where.clamp(LOW, HIGH).round()
	if not dots.is_empty() and dots[dots.size() - 1].distance_squared_to(where) < 14 * 14:
		return
	if dots.size() == CAPACITY:
		# Simplify the straightest section. Keep the start and the last
		# stroke so children can keep drawing as long as they like.
		var drop := 1
		var deviation := INF
		for i in range(1, CAPACITY - 1):
			var a := dots[i - 1]
			var b := dots[i + 1]
			var dist := dots[i].distance_squared_to(Geometry2D.get_closest_point_to_segment(dots[i], a, b))
			if dist < deviation:
				drop = i
				deviation = dist
		dots.remove_at(drop)
	dots.append(where)


func position(t: float) -> Vector2:
	assert(not dots.is_empty())
	var time := clampf(t, 0., 1.) * (dots.size() - 1)
	var i := floori(time)
	return dots[i].lerp(dots[mini(i + 1, dots.size() - 1)], time - i)
