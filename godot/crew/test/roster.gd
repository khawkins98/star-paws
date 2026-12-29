extends SceneTree
## Use the optional command-line argument after -- as a screenshot folder.
const Crew := preload("res://crew/crew.gd")
const Friend := preload("res://world/companion.gd")
const Pilot := preload("res://game/pilot.gd")
const UI := preload("res://ui/kit.gd")

var crew: Crew
var selected: String
var travelling := -1
var closed := false
var failures := 0
var checks := 0
var folder := ""


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		folder = args[0]
	run.call_deferred()


func expect(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("Crew test failed at %s. %s" % [crew.picked, what])


func capture(id: int) -> void:
	if folder.is_empty():
		return
	for tick in 9:
		await process_frame
	root.get_texture().get_image().save_png(folder.path_join("crew%d.png" % id))


func run() -> void:
	var player := Pilot.new()
	for scenario in 3:
		var friends: Array = [[], ["sprig", "crumb", "echo", "cog", "pipette", "splash", "glint"], Friend.IDS][scenario]
		var equipped: String = ["", "crumb", "luna"][scenario]
		var opts := {
			"friends": friends,
			"selected_friend": equipped,
			"reduced": scenario == 1,
			"books": player.atlas.books,
			"badges": [scenario > 0, scenario > 1, scenario > 0, scenario > 1, scenario > 0, scenario > 1],
			"sparks": [0, 23591, 9876543][scenario]
		}
		UI.reduced = opts.reduced
		closed = false
		crew = preload("res://crew/crew.tscn").instantiate()
		crew.configure(opts)
		crew.back.connect(func(): closed = true)
		crew.chosen.connect(func(id: String): selected = id)
		crew.explore.connect(func(place: int): travelling = place)
		root.add_child(crew)
		await process_frame
		expect(crew.cards.size() == 18, "Incorrect roster size")
		expect(crew.equipped == equipped, "Wrong equipped friend")
		expect(crew.cards[crew.index].has_focus(), "Missing initial focus")
		await capture(scenario)
		crew.buddy.pressed.emit()
		expect(crew.action.has_focus(), "Buddy shortcut must leave focus on the big action")
		if not equipped.is_empty():
			expect(crew.picked == equipped, "Buddy shortcut did not show the current friend")
		for i in 18:
			selected = "?"
			travelling = -1
			crew.cards[i].grab_focus()
			expect(crew.index == i, "Focus did not select a card")
			var right := crew.action if i % 6 == 5 else crew.cards[i + 1]
			var up := crew.buddy if i < 6 else crew.cards[i - 6]
			expect(crew.cards[i].find_valid_focus_neighbor(SIDE_RIGHT) == right, "Wrong right neighbour")
			expect(crew.cards[i].find_valid_focus_neighbor(SIDE_TOP) == up, "Wrong upper neighbour")
			expect(
				crew.action.find_valid_focus_neighbor(SIDE_RIGHT) == crew.cards[i],
				"Cannot return from action"
			)
			expect(crew.name_line.text == Friend.IDS[i].capitalize(), "Name did not match profile")
			if i == 6:
				var before := crew.quote.text
				crew.play.pressed.emit()
				expect(crew.quote.text != before, "Tapping the friend did not show a new message")
			expect(crew.booth.creature.species == Friend.IDS[i], "3D model did not match")
			expect(
				crew.where.text == player.atlas.books[floori(i / 3.)].zones[i % 3].name, "Incorrect location"
			)
			if scenario == 1 and i == 7:
				await capture(3)
			crew.action.pressed.emit()
			if Friend.IDS[i] in friends:
				expect(travelling == -1, "Owned friend launched exploration")
				expect(selected == Friend.IDS[i], "Choosing a friend did not equip it")
				crew.action.pressed.emit()
				expect(selected.is_empty(), "Friend could not rest")
			else:
				expect(travelling == i, "Wrong exploration island")
				expect(selected == "?", "Equipped a friend before finding them")
		crew.home.pressed.emit()
		expect(closed, "Home did not emit back")
		crew.queue_free()
		await process_frame
	print("Crew collection, %d checks, %d failures." % [checks, failures])
	quit(1 if failures else 0)
