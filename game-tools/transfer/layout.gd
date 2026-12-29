extends SceneTree
## Runs outside the export tree. Input from layout.mjs only touches the in-memory bank.

const Station := preload("res://puzzles/station.tscn")
const UI := preload("res://ui/kit.gd")

var checked := 0
var failures := 0
var where := ""
var min_size := {"passage": 100, "ask": 100, "tip": 100, "choice": 100, "why": 100}
var shots := ""


func _initialize() -> void:
	exercise.call_deferred()


func _check(condition: bool, message: String) -> void:
	checked += 1
	if not condition:
		failures += 1
		printerr("%s — %s" % [where, message])


func _labels(container: Node, field: String, threshold: int) -> void:
	for text: Label in container.find_children("*", "Label", true, false):
		if not text.is_visible_in_tree() or text.text.is_empty():
			continue
		var px := text.get_rendered_font_size()
		min_size[field] = mini(min_size[field], px)
		_check(px >= threshold, "%s at %s px. %s" % [field, px, text.text])
		_check(text.get_line_count() <= text.get_visible_line_count(), "clipped text " + text.text)


func _capture(name: String) -> void:
	if not shots or where != name:
		return
	await RenderingServer.frame_post_draw
	var filename := shots.path_join(name + ".png")
	_check(root.get_texture().get_image().save_png(filename) == OK, "Could not capture " + filename)


func exercise() -> void:
	UI.reduced = true
	var args := OS.get_cmdline_user_args()
	if args.size():
		shots = args[0]
	var bank: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json"))
	var count := int(OS.read_string_from_stdin())
	_check(count == 132, "Expected 132 cases")
	for _i in count:
		var record: Dictionary = JSON.parse_string(OS.read_string_from_stdin(8192))
		var id := int(record.id)
		var q: Dictionary = record.q
		bank.items[id].variants = [q]
		var station := Station.instantiate()
		root.add_child(station)
		station.setup(bank, id, 0, false, false, id % 3)
		where = "%s-%s" % [id, int(record.index)]
		station.reading_passage._toggle(0)
		await process_frame
		var passage: RichTextLabel = station.reading_passage
		var size := passage.get_rendered_font_size()
		min_size.passage = mini(min_size.passage, size)
		_check(size >= 24, "passage too small")
		_check(passage.get_content_height() <= passage.size.y + 1, "clipped passage " + q.text)
		_check(passage.get_content_width() <= passage.size.x + 1, "passage wider than panel")
		_check(station.reading_passage.inked == [0], "marker")
		var found := false
		for label: Label in station.main.get_children().filter(func(node: Node) -> bool: return node is Label):
			if label.text == q.ask:
				found = true
				var px := label.get_rendered_font_size()
				min_size.ask = mini(min_size.ask, px)
				_check(px >= 28, "ask at %s px" % px)
				_check(label.get_line_count() <= label.get_visible_line_count(), "clipped ask")
		_check(found, "missing question")
		for btn: Button in station.roster:
			_labels(btn, "choice", 24)
		await _capture("127-1")
		await _capture("135-0")
		if station.order:
			for i in q.choices.size():
				station._choose(q.choices.size() - i - 1)
			_check(station.repairing and not station.done, "reverse order should offer repair")
		else:
			station._choose(1)
			_check(station.helped and not station.done, "first alternative should offer support")
		await process_frame
		_labels(station.footer, "tip", 22)
		await _capture("119-0")
		await _capture("60-0")
		station._support(q.hint)
		await process_frame
		_labels(station.footer, "tip", 22)
		if station.order:
			for _attempt in q.choices.size():
				if station.done:
					break
				station._choose(station._gap())
		else:
			station._choose(2)
			_check(not station.done, "second alternative must not pass")
			station._choose(0)
		await process_frame
		_check(station.done, "did not solve")
		if station.order:
			var built := (" " if station.letter else " → ").join(q.choices)
			_check(built == record.key, "wrong order")
		else:
			_check(q.choices[0] == record.key, "wrong key")
		_labels(station.footer, "why", 23)
		await _capture("161-0")
		station.queue_free()
	await process_frame
	print("English transfer ", count, " station cards, ", checked, " checks, ", failures, " failures")
	print("Smallest rendered font in px ", min_size)
	if not failures:
		print("PASS")
	quit(1 if failures else 0)
