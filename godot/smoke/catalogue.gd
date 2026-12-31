extends SceneTree

const Pilot := preload("res://game/pilot.gd")
const Station := preload("res://puzzles/station.tscn")
const Journal := preload("res://ui/journal.tscn")
const UI := preload("res://ui/kit.gd")

var checked := 0
var wins := 0


func _initialize() -> void:
	exercise.call_deferred()


func exercise() -> void:
	var pilot := Pilot.new()
	UI.reduced = true
	var journal := Journal.instantiate()
	root.add_child(journal)
	journal.open(pilot, "adult", 0)
	await process_frame
	for i in pilot.atlas.topics.size():
		var topic: Dictionary = pilot.atlas.topics[i]
		journal._shelves(int(topic.reading))
		journal._list(i, 0)
		for index: int in topic.ids:
			journal.section = "list"
			journal._card(index, 0)
			var clues: bool = pilot.atlas.items[index].variants[0].has("evidence")
			assert(journal.content.get_child_count() == (9 if clues else 8))
			assert(gui_focus() != null)
			await process_frame
	journal.queue_free()
	for id in pilot.atlas.items.size():
		var item: Dictionary = pilot.atlas.items[id]
		var count: int = item.variants.size() if "--all" in OS.get_cmdline_user_args() else 1
		for i in count:
			var station := Station.instantiate()
			root.add_child(station)
			station.won.connect(_count)
			station.setup(pilot.atlas, id, i, false, false, id % 3)
			assert(gui_focus() != null)
			assert(station.tips == null and station.feedback == null, "Help starts closed")
			var q: Dictionary = station.q
			var mode: String = q.get("visual", {}).get("mode", "")
			var demo: bool = i == 0
			if mode not in ["build", "pack", "fix"]:
				await process_frame
				var px := 0
				for button: Button in station.roster:
					var caption: Label = button.get_node("Caption")
					var actual := caption.get_rendered_font_size()
					if actual < 24 or caption.get_line_count() > caption.get_visible_line_count():
						push_error("Unreadable choice on %d.%d (%d px)" % [id, i, actual])
					assert(not px or px == actual, "Typography mismatch on %d.%d" % [id, i])
					px = actual
			if mode in ["build", "pack"]:
				var goal := int(q.visual.count) * int(q.visual.each)
				assert(station.level.text == "0 pods · 0 of %d cells" % goal)
				if demo:
					station._charge()
					assert(station.helped)
					station._charge()
				for n in int(q.visual.count):
					station._change(1)
					if n == 0:
						assert(station.level.text == "1 pod · %d of %d cells" % [q.visual.each, goal])
				assert(station.model.lit == q.visual.count)
				if q.visual.count < station.model.capacity:
					station._change(1)
					assert("too many" in station.tips.text and not station.done)
					assert(station.level.text.ends_with("· %d cells" % (goal + q.visual.each)))
					station._change(-1)
				assert(station.tips == null and not station.done)
				assert(station.charge.theme_type_variation == &"MintDeck")
				assert(station.level.text == "%d pods · %d of %d cells" % [q.visual.count, goal, goal])
				station._charge()
			elif mode == "fix":
				if demo:
					station.model.tap((int(q.visual.fault) + 1) % int(q.visual.count))
				station.model.tap(int(q.visual.fault))
			elif q.get("order"):
				if demo:
					station._choose(0)
					station._back()
					for j in q.choices.size():
						station._choose(q.choices.size() - 1 - j)
					assert(station.helped and not station.done)
					assert(station.guessed.size() == q.choices.size())
					station._choose(q.choices.size() - 1)
					assert(station.repairing and not station.done and station.hints == 2)
					while not station.done:
						var n: int = station._gap()
						station._choose(n)
						assert(station._gap() > n)
				for k in q.choices.size():
					station._choose(k)
			else:
				if demo:
					station._choose(1)
					if q.get("visual", {}).get("kind") == "clock":
						assert(station.model.help)
					station._choose(2)
					assert(station.helped and not station.done)
				station._choose(0)
			assert(station.done)
			if id == 95:
				assert(station.model.lit * 2 == station.model.count)
			station._win()
			checked += 1
			assert(wins == checked)
			assert(gui_focus() != null)
			station.queue_free()
			await process_frame
		if id % 27 == 26:
			print("Chapter ", floori(id / 27.) + 1, " complete. ", checked, " boards.")
	print("PASS: ", checked, " puzzle boards, ", wins, " wins, 162 answer guides.")
	quit(0)


func gui_focus() -> Control:
	return root.gui_get_focus_owner()


func _count(_helped: bool) -> void:
	wins += 1
