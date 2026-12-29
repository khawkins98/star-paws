extends Control

## Countable objects are drawn at run time, directly from the question data.
signal touched(index: int)
signal counted(value: int)
signal sound(key: String)
const UI := preload("res://ui/kit.gd")
const TEAL := Color("44ebde")
const ICE := Color("bbf9ff")
const BLUE := Color("3c77cb")
const SHADE := Color("06113a")
const SKY := Color("204183")
const LIGHT := Color("ffed87")
var kind := ""
var mode := ""
var each := 1
var count := 0
var lit := 0
var fault := -1
var time := 0
var capacity := 0
var controls: Array[Button] = []
var help := false
var finished := false
var demo := -1.0
var step := 0.83
var left_label := ""
var focus_index := -1


static func first_hint(q: Dictionary) -> String:
	if q.get("visual", {}).get("kind") != "clock":
		return q.hint
	var hour := int(q.visual.hour)
	if int(q.visual.minute) == 0:
		return (
			"The short blue hand points to %d. The long orange hand points to 12, so it’s exactly on the hour."
			% hour
		)
	return (
		"The short blue hand has passed %d but hasn’t reached %d. From 12, count in fives along the orange edge."
		% [hour, hour % 12 + 1]
	)


func show_model(spec: Dictionary) -> void:
	kind = spec.kind
	mode = spec.get("mode", "")
	each = spec.get("each", 1)
	count = spec.get("count", spec.get("total", 0))
	lit = spec.get("lit", 0)
	fault = spec.get("fault", -1)
	capacity = 5 if mode in ["build", "pack"] else count
	if mode in ["fix", "check"]:
		lit = count
	if kind == "clock":
		time = int(spec.hour) * 60 + int(spec.minute)
	if kind in ["groups", "pods"]:
		for i in capacity:
			var noun := "Group" if kind == "groups" else "Pod"
			var hit := UI.button(self, _rect(i), "", tap.bind(i), "", "clear", 27, noun + " " + str(i + 1))
			hit.tooltip_text = ""
			hit.focus_entered.connect(_focus.bind(i))
			hit.focus_exited.connect(_focus.bind(-1))
			controls.append(hit)
	queue_redraw()


func play(cue: int) -> void:
	if mode == "model" and not finished:
		lit = 0
		demo = float({4: 5.7, 8: 4.7, 10: 3.45}.get(cue, 0.44))
		step = 0.74 if cue else .62
		queue_redraw()


func _focus(i: int) -> void:
	focus_index = i
	queue_redraw()


func tap(i: int) -> void:
	if finished:
		return
	demo = -1
	if mode == "fix":
		touched.emit(i)
	elif mode in ["build", "pack"]:
		set_level(i if lit == i + 1 else i + 1)
	else:
		set_level(i + 1)


func set_level(n: int) -> void:
	if finished:
		return
	demo = -1
	var old := lit
	lit = clampi(n, 0, capacity)
	sound.emit("place" if lit > old else "undo")
	counted.emit(lit * each)
	queue_redraw()


func _process(delta: float) -> void:
	if demo < 0 or finished:
		return
	demo -= delta
	if demo <= 0:
		set_level(lit + 1)
		if lit < count:
			demo = step


func finish() -> void:
	finished = true
	lit = count if kind in ["groups", "pods"] else lit
	fault = -1
	for btn in controls:
		btn.focus_mode = FOCUS_NONE
		btn.disabled = true
	queue_redraw()


func _rect(i: int) -> Rect2:
	var span := minf(257.0, (size.x - 30.0) / capacity)
	return Rect2((size.x - span * capacity) / 2 + span * i + 9, 13, span - 18, 205)


func _draw() -> void:
	match kind:
		"clock":
			_clock()
		"fraction":
			_fraction()
		"pods", "groups":
			for i in capacity:
				var rect := _rect(i)
				if kind == "groups":
					_group(rect, i)
				else:
					_pod(rect, i)


func _pill(
	box: Rect2, ink: Color, radius: int = 18, edge: Color = Color.TRANSPARENT, border: int = 0
) -> void:
	draw_style_box(UI.shape(ink, edge, radius, border), box)


func _type(point: Vector2, value: String, px: int, ink: Color = Color.WHITE) -> void:
	var w := UI.TITLE.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(UI.TITLE, point + Vector2(-w / 2, px * .31), value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)


func _pod(box: Rect2, index: int) -> void:
	var on := index < lit
	var edge := TEAL if on else BLUE
	var centre := box.get_center()
	var show_me := help and index == fault
	if show_me:
		edge = UI.GOLD
	_pill(box, Color("082458") if on else Color("102b6b"), 30, edge, 4)
	_pill(Rect2(centre.x - 29, 3, 58, 14), edge, 6)
	_pill(Rect2(centre.x - 29, 212, 58, 14), edge, 6)
	var columns := 2 if each == 2 else 5
	var rows := 2 if each == 10 else 1
	var width := 79 if each == 2 else 38
	var radius := 30 if each == 2 else 15
	for j in each:
		var col := j % columns
		var row := floori(float(j) / columns)
		var point := Vector2(
			centre.x + width * (col - (columns - 1) * .5), centre.y - 22 + (row - (rows - 1) * .5) * 43
		)
		var missing := index == fault and j == each - 1
		var rich := not missing and (on or mode not in ["build", "pack"])
		draw_circle(point, radius + 4, SHADE, true, -1, true)
		draw_circle(
			point, radius, (LIGHT if on else Color("8faad9")) if rich else Color("162958"), true, -1, true
		)
		if rich:
			draw_circle(point, radius * .79, Color("ffb733") if on else Color("5278bb"), true, -1, true)
			draw_circle(
				point - Vector2(.23, .27) * radius,
				radius * .38,
				Color("fff3af") if on else Color("9abdef"),
				true,
				-1,
				true
			)
		else:
			draw_arc(point, radius - .6, 0, TAU, 36, LIGHT if missing else BLUE, 2.4, true)
	var plate := Rect2(centre.x - 77, 160, 154, 44)
	_pill(plate, edge if on else Color("213e7f"), 17)
	var caption := str((index + 1) * each) if on else "·"
	if mode == "fix" and not finished:
		caption = "Pod %d" % (index + 1)
	if mode in ["build", "pack"] and not on:
		caption = "+" + str(each)
	_type(plate.get_center(), caption, 30, UI.INK if on else ICE)


func _group(box: Rect2, index: int) -> void:
	var centre := box.get_center() - Vector2(0, 22)
	var on := index < lit
	draw_circle(centre, 84, TEAL if on else UI.LINE, true, -1, true)
	draw_circle(centre, 79, SKY, true, -1, true)
	for j in each:
		var rows := 1 if each <= 3 else 2 if each <= 6 else 3
		var cols := ceili(float(each) / rows)
		var row := floori(float(j) / cols)
		var n := mini(each - row * cols, cols)
		var point := centre + Vector2((j % cols - (n - 1) * .5) * 43, (row - (rows - 1) * .5) * 42)
		draw_circle(point, 19, Color("d77532"), true, -1, true)
		draw_circle(point - Vector2(0, 3), 17, UI.GOLD, true, -1, true)
		draw_circle(point - Vector2(4, 8), 6, Color("fff7a4"), true, -1, true)
	if on:
		_type(centre + Vector2(0, 109), str((index + 1) * each), 32, TEAL)


func _fraction() -> void:
	var span := minf(150.0, 1110.0 / count)
	for i in count:
		var rect := Rect2((size.x - count * span) * .5 + span * i, 37, span, 154)
		var on := i < lit
		_pill(rect.grow(-2.5), UI.GOLD if on else SKY, 13, Color("fffbba") if on else UI.LINE, 3)
		var point := rect.get_center()
		if on:
			draw_line(point + Vector2(-24, 17), point + Vector2(12, -22), Color("fff0a3"), 9, true)
			draw_line(point + Vector2(0, 21), point + Vector2(18, 1), Color("fff0a3"), 9, true)


func _clock() -> void:
	var centre := size * .5
	draw_circle(centre, 115, UI.MINT, true, -1, true)
	draw_circle(centre, 109, Color("fffef5"), true, -1, true)
	var teaching := help or finished
	var hour := floori(time / 60.) % 12
	var minutes := time % 60
	var hour_colour := Color("1a377b")
	var minute_colour := Color("da4d25")
	if teaching:
		var start := hour * TAU / 12. - PI * .5
		draw_arc(centre, 59., start, start + TAU / 12., 24, Color("d4e5ff"), 44., true)
		draw_circle(centre + Vector2.UP.rotated(hour * TAU / 12.) * 78, 15., Color("b2d8ff"), true, -1, true)
		if minutes:
			draw_arc(centre, 101., -PI * .5, minutes * TAU / 60. - PI * .5, 80, Color("ffb880"), 6., true)
	for i in 60:
		var needle := Vector2.UP.rotated(TAU * i / 60.0)
		var big := i % 5 == 0
		var mark := minute_colour if teaching and i > 0 and i <= minutes else UI.INK
		draw_line(centre + needle * (93 if big else 98), centre + needle * 104, mark, 3 if big else 2, true)
		if big:
			_type(centre + needle * 78, str(12 if i == 0 else i / 5), 23, UI.INK)
	var short := Vector2.UP.rotated(TAU * time / 720.0)
	var long := Vector2.UP.rotated(TAU * time / 60.0)
	_hand(centre, short, 42, 12, hour_colour)
	_hand(centre, long, 59, 5, minute_colour)
	draw_circle(centre + long * 99., 5., minute_colour, true, -1, true)
	draw_circle(centre, 8, UI.INK, true, -1, true)


func _hand(p: Vector2, direction: Vector2, length: float, width: float, ink: Color) -> void:
	var end := p + direction * length
	draw_line(p, end, ink, width, true)
	draw_circle(end, width / 2, ink, true, -1, true)
