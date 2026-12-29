extends "res://workbench/instrument.gd"
## Move stars between groups or back to the spares tray. Every split preserves the total.

const GRID_WIDTH := 974.0
const GRID_HEIGHT := 293.0
const MAT_COLOURS := [SKY, VIOLET, MINT, GOLD]
const MAX_MATS := 12


func _initial() -> Dictionary:
	return {"mats": [2, 3, 2, 1], "spare": 4}


func _reset() -> Dictionary:
	return {"mats": [0, 0, 0, 0], "spare": 0}


func _mat(i: int) -> Rect2:
	var n: int = state.mats.size()
	var columns := n if n <= 3 else ceili(n * 0.5)
	var width := (GRID_WIDTH + 10) / columns
	var height := GRID_HEIGHT + 10 if n <= 3 else (GRID_HEIGHT + 10) * 0.5
	var row := floori(float(i) / columns)
	var shift := width * 0.5 if row and n % 2 else 0.0
	return Rect2(7 + shift + (i % columns) * width, 6 + row * height, width - 10, height - 10)


func _layout() -> void:
	first = "mat0"
	help = "Tap a mat to add a star. Drag stars between mats. − returns a star."
	for i in state.mats.size():
		var card := _mat(i)
		var count: int = state.mats[i]
		var label := "Mat %d has %d stars. Add one." % [i + 1, count]
		spot("mat%d" % i, Rect2(card.position + Vector2(4, 56), card.size - Vector2(8, 60)), label, true)
		spot(
			"back%d" % i,
			Rect2(card.end.x - 64, card.position.y + 5, 58, 50),
			"Mat %d. Return one spare." % [i + 1]
		)
	spot("spare", Rect2(17, 319, 525, 94), "%d spare. Add a spare star." % state.spare, true)
	spot("remove", Rect2(550, 329, 86, 76), "Remove a spare star")
	spot("add", Rect2(649, 329, 86, 76), "Add a spare star", true)
	spot("gather", Rect2(747, 329, 222, 76), "Gather all stars as spares")
	spot("fewer", Rect2(1007, 136, 85, 74), "Remove one mat")
	spot("more", Rect2(1291, 136, 85, 74), "Add one mat")
	spot("deal", Rect2(1007, 231, 369, 82), "Add a new star to every mat")
	spot("share", Rect2(1007, 327, 369, 81), "Share all stars evenly")


func _total() -> int:
	var total: int = state.spare
	for n in state.mats:
		total += n
	return total


func _press(id: String, _at: Vector2) -> String:
	var mats: Array = state.mats
	match id:
		"add", "spare":
			state.spare += 1
		"remove":
			if not state.spare:
				note = "To remove a star, drag it to the spares tray then tap −."
				return "click"
			state.spare -= 1
		"gather":
			state.spare = _total()
			mats.fill(0)
			return "trade"
		"fewer", "more":
			if id == "fewer" and mats.size() > 1:
				state.spare += mats.pop_back()
			elif id == "more" and mats.size() < MAX_MATS:
				mats.append(0)
			else:
				note = "Choose from 1 to %d mats." % MAX_MATS
				return "click"
		"deal":
			for i in mats.size():
				mats[i] += 1
			note = "%d new stars. One for each mat." % mats.size()
		"share":
			var total := _total()
			@warning_ignore("integer_division")
			mats.fill(total / mats.size())
			state.spare = total % mats.size()
			if not total:
				note = "Tap + beside the spare stars to make a set to share."
				return "click"
			note = "%d stars on %d mats. %d on each, %d spare." % [total, mats.size(), mats[0], state.spare]
			return "trade"
		_:
			if id.begins_with("back"):
				return _transfer(int(id.trim_prefix("back")), -1)
			var target := int(id.trim_prefix("mat"))
			if state.spare:
				return _transfer(-1, target)
			mats[target] += 1
	return "place"


func _transfer(src: int, dest: int) -> String:
	if src == dest:
		return ""
	if src < 0:
		if not state.spare:
			return ""
		state.spare -= 1
	else:
		if not state.mats[src]:
			note = "Tap this mat to give it a star."
			return "click"
		state.mats[src] -= 1
	if dest < 0:
		state.spare += 1
	else:
		state.mats[dest] += 1
	return "place"


func _drop(id: String, at: Vector2) -> String:
	var src := int(id.trim_prefix("mat")) if id.begins_with("mat") else -1
	for i in state.mats.size():
		if _mat(i).grow(3).has_point(at):
			if id == "add":
				state.mats[i] += 1
				return "place"
			return _transfer(src, i)
	if area("spare").grow(6).has_point(at):
		if id == "add":
			return _press(id, at)
		return _transfer(src, -1)
	if id == "spare" and area("remove").has_point(at):
		return _press("remove", at)
	return ""


func _paint() -> void:
	var mats: Array = state.mats
	for i in mats.size():
		var tray := _mat(i)
		var hue: Color = MAT_COLOURS[i % MAT_COLOURS.size()]
		panel(tray, WELL, hue.darkened(0.35), 21, 3)
		var bar := Rect2(tray.position + Vector2(7, 6), Vector2(tray.size.x - 76, 46))
		words(str(mats[i]), bar, 38, hue)
		key("back%d" % i, "", OFF, 24, "Minus")
		var bucket := area("mat%d" % i)
		panel(bucket, DECK, Color.TRANSPARENT, 15)
		_stars(bucket, mats[i])
	panel(Rect2(7, 312, GRID_WIDTH, 110), DECK, TRIM, 24)
	var spare := area("spare")
	panel(spare, INK, TRIM, 16)
	words("%d spare" % state.spare, Rect2(22, 319, 149, 94), 32, GOLD)
	_stars(Rect2(181, 320, 355, 92), state.spare)
	key("remove", "", OFF, 28, "Minus")
	key("add", "", BLUE, 28, "Plus")
	key("gather", "Gather all", PURPLE, 30)
	panel(Rect2(990, 6, 403, 416), WELL, TRIM, 24)
	words("Total", Rect2(1002, 9, 185, 71), 36, ICE)
	words(str(_total()), Rect2(1183, 7, 190, 75), 61, GOLD)
	var label := "Try sharing evenly"
	if mats.count(mats[0]) == mats.size():
		label = "%d each  ·  %d spare" % [mats[0], state.spare]
	words(label, Rect2(1005, 79, 372, 46), 27, MINT, BOLD)
	key("fewer", "", OFF, 28, "Minus")
	key("more", "", BLUE, 28, "Plus")
	words("%d %s" % [mats.size(), "mat" if mats.size() == 1 else "mats"], Rect2(1096, 133, 190, 74), 39)
	key("deal", "Add 1 to each", BLUE, 33)
	key("share", "Share evenly", SEA, 33, "Repeat")


func _stars(rect: Rect2, count: int) -> void:
	if not count:
		icon("Plus", Rect2(rect.get_center() - Vector2.ONE * 17, Vector2.ONE * 34), ICE)
		return
	if count > 12:
		var middle := rect.get_center()
		var star_size := minf(75, rect.size.x * 0.38)
		draw_texture_rect(
			STAR, Rect2(middle - Vector2(rect.size.x * 0.45, star_size * 0.5), Vector2.ONE * star_size), false
		)
		words(
			"× %d" % count,
			Rect2(middle + Vector2(-rect.size.x * 0.085, -29), Vector2(rect.size.x * 0.52, 58)),
			38
		)
		return
	var per_line := mini(count, maxi(3, floori(rect.size.x / 62.0)))
	if count > per_line:
		per_line = ceili(count / 2.0)
	var rows := ceili(float(count) / per_line)
	var cell := minf(106, minf((rect.size.x - 8) / per_line, (rect.size.y - 5) / rows))
	for i in count:
		var row := floori(float(i) / per_line)
		var on_row := mini(per_line, count - per_line * row)
		var p := rect.get_center() + Vector2(i % per_line - (on_row - 1) * 0.5, row - (rows - 1) * 0.5) * cell
		draw_texture_rect(STAR, Rect2(p - Vector2.ONE * cell * 0.54, Vector2.ONE * cell * 1.08), false)


func _ghost(id: String) -> void:
	if id == "spare" and not state.spare:
		return
	if id.begins_with("mat") and not state.mats[int(id.trim_prefix("mat"))]:
		return
	for i in state.mats.size():
		var target := _mat(i)
		if target.has_point(live):
			panel(target, Color(SKY, 0.15), SKY, 21, 3)
	if area("spare").has_point(live):
		panel(area("spare"), Color(SKY, 0.15), SKY, 16, 3)
	draw_texture_rect(STAR, Rect2(live - Vector2.ONE * 39, Vector2.ONE * 78), false)
