extends Control

## Menus are rebuilt from the bookmark. They never advance the story themselves.
signal chosen(action: String, arg: int)

const UI := preload("res://ui/kit.gd")
const Pilot := preload("res://game/pilot.gd")
var pilot: Pilot
var screen := ""
var in_game := false
var page := 0


func go(action: String, arg: int = 0) -> Callable:
	return chosen.emit.bind(action, arg)


func show_page(player: Pilot, which: String, index: int = 0) -> void:
	pilot = player
	page = index
	screen = which
	match screen:
		"home":
			_home()
		"map":
			_map()
		"episode":
			_episode()
		"story", "brief":
			_story()
		"reward":
			_reward()
		"quick":
			_quick()
		"build":
			_build()
		"club":
			_club()
		"cast":
			_cast()
		"adventure":
			_choose_place()
		"free_done":
			_free_win()
		"settings":
			_settings()
	if not pilot.saved:
		UI.panel(self, Rect2(510, 796, 580, 80), UI.NAVY, UI.GOLD)
		UI.label(self, Rect2(520, 800, 560, 72), "Keep playing here. Saving is unavailable.", 26, UI.GOLD)
	UI.arrive(self, 0, 9)


func back(action: String = "home", arg: int = 0) -> void:
	UI.button(
		self,
		Rect2(34, 32, 76, 72),
		"",
		go(action, arg),
		"House" if action == "home" else "ArrowLeft",
		"dark",
		38,
		"Home" if action == "home" else "Back"
	)


func purse() -> void:
	var panel := UI.panel(self, Rect2(1384, 32, 179, 73), UI.NAVY, UI.LINE, 34)
	UI.art(panel, Rect2(12, 9, 54, 54), "spark")
	UI.label(panel, Rect2(69, 0, 94, 70), str(pilot.sparks), 36, Color.WHITE, UI.TITLE)


func heading(title: String, over: String = "") -> void:
	if over:
		UI.label(self, Rect2(290, 27, 1020, 39), over.to_upper(), 24, UI.MINT, UI.BOLD)
	UI.label(self, Rect2(268, 58 if over else 30, 1064, 75), title, 62, Color.WHITE, UI.TITLE)


func _home() -> void:
	UI.backdrop(self, "cover", 0)
	var crew := UI.button(self, Rect2(40, 34, 273, 70), "Lucian’s crew", go("crew"), "PawPrint", "dark", 28)
	crew.name = "Captain"
	var locker := UI.button(self, Rect2(333, 34, 241, 70), "Pip’s locker", go("locker"), "Crown", "dark", 28)
	var mute := UI.button(
		self,
		Rect2(1380, 34, 74, 70),
		"",
		go("mute"),
		"VolumeX" if pilot.options.mute else "Volume2",
		"dark",
		38,
		"Turn sound on" if pilot.options.mute else "Mute"
	)
	var settings := UI.button(
		self, Rect2(1478, 34, 74, 70), "", go("settings"), "Settings", "dark", 38, "Settings"
	)
	var logo := UI.art(self, Rect2(75, 101, 587, 363), "logo")
	UI.float_icon(logo, 8)
	var tag := UI.label(
		self,
		Rect2(30, 449, 678, 54),
		"T H E    L O S T    C O N S T E L L A T I O N",
		22,
		Color("d4faff"),
		UI.BOLD
	)
	tag.add_theme_constant_override("outline_size", 6)
	tag.add_theme_color_override("font_outline_color", UI.INK)
	var started: bool = pilot.active >= 0 and pilot.run.phase != "complete"
	var primary := UI.button(
		self, Rect2(158, 526, 424, 106), "Continue" if started else "Play", go("play"), "Play", "gold", 60
	)
	UI.focus(primary)
	UI.arrive(primary, 0.12)
	UI.button(self, Rect2(88, 669, 269, 82), "Adventures", go("map"), "Map", "blue", 34)
	UI.button(self, Rect2(380, 669, 269, 82), "Build ship", go("hangar"), "Rocket", "blue", 37)
	UI.button(self, Rect2(88, 778, 269, 77), "More games", go("club"), "Gamepad2", "mint", 35)
	UI.button(self, Rect2(380, 778, 269, 77), "Quick play", go("quick"), "Zap", "dark", 34)
	var grownups := UI.button(
		self, Rect2(1329, 793, 224, 64), "Grown-ups", go("adult"), "GraduationCap", "dark", 28
	)
	# Bridge the artwork so arrows can reach the small controls in the upper right.
	locker.focus_neighbor_right = locker.get_path_to(mute)
	mute.focus_neighbor_left = mute.get_path_to(locker)
	grownups.focus_neighbor_top = grownups.get_path_to(settings)
	settings.focus_neighbor_bottom = settings.get_path_to(grownups)


func _map() -> void:
	UI.backdrop(self, "zone2", 0.76)
	back()
	purse()
	heading("Choose an adventure", "Star map")
	var grid := GridContainer.new()
	grid.columns = 3
	grid.position = Vector2(70, 165)
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 24)
	add_child(grid)
	for i in 6:
		var book: Dictionary = pilot.atlas.books[i]
		var point := pilot.progress[i]
		var btn := UI.button(grid, Rect2(0, 0, 470, 316), "", go("episode", i), "", "clear", 32, book.title)
		btn.custom_minimum_size = Vector2(470, 316)
		btn.tooltip_text = ""
		UI.card(btn, Rect2(0, 0, 470, 316), book.cover, Color(book.tint))
		UI.panel(btn, Rect2(18, 16, 56, 52), UI.NAVY, Color(book.tint), 25, 2)
		UI.label(btn, Rect2(18, 16, 56, 52), str(i + 1), 32, Color(book.tint), UI.TITLE)
		UI.label(
			btn, Rect2(22, 169, 420, 65), book.title, 46, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
		)
		UI.label(
			btn, Rect2(23, 229, 420, 45), book.topic, 26, Color(book.tint), UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT
		)
		for j in 9:
			var fill := Color("778ac566")
			if point.at >= 3 * (j + 1):
				fill = Color(book.tint)
			UI.panel(btn, Rect2(25 + j * 46, 285, 38, 8), fill, Color.TRANSPARENT, 4, 0)
		if pilot.completed(i):
			UI.icon(btn, Rect2(391, 22, 55, 55), "BadgeCheck", UI.GOLD)
		elif pilot.active == i:
			UI.panel(btn, Rect2(290, 16, 160, 50), UI.NAVY, UI.GOLD, 25, 2)
			UI.label(btn, Rect2(295, 16, 150, 50), "Playing", 27, UI.GOLD, UI.TITLE)
		if i == maxi(0, pilot.active):
			UI.focus(btn)
		UI.arrive(btn, i * 0.04)
	UI.label(
		self,
		Rect2(330, 835, 940, 48),
		"Play in any order. Your place in each adventure is saved.",
		24,
		UI.PALE,
		UI.BODY
	)


func _episode() -> void:
	var book: Dictionary = pilot.atlas.books[page]
	var point := pilot.progress[page]
	var top := Color(book.tint)
	UI.backdrop(self, book.cover, 0.66)
	back("map")
	purse()
	heading(book.title, "Adventure %d" % (page + 1))
	UI.label(self, Rect2(124, 130, 1352, 77), book.hook, 35)
	for z in 3:
		var info: Dictionary = book.zones[z]
		var count := clampi(int(point.at) - z * 9, 0, 9)
		var here := floori(int(point.at) / 9.0) if point.phase != "complete" else 0
		if point.phase in ["close", "reward"]:
			here = floori(maxi(0, int(point.at) - 1) / 9.0)
		var primary := z == here
		var action := go("start", page) if primary else go("free", page * 3 + z + 18)
		var holder := UI.button(
			self,
			Rect2(84 + z * 486, 235, 458, 394),
			"",
			action,
			"",
			"clear",
			32,
			("Play " if primary else "Explore ") + info.name
		)
		var card := UI.panel(holder, Rect2(0, 0, 458, 394), UI.NAVY, top if count > 0 else UI.LINE, 34)
		UI.card(card, Rect2(9, 8, 440, 217), info.art[0], top, 28, 0.18)
		var tag := UI.panel(card, Rect2(268, 154, 166, 55), UI.NAVY, top, 24, 2)
		UI.icon(tag, Rect2(15, 13, 28, 28), "Play" if primary else "Footprints", top)
		UI.label(tag, Rect2(48, 0, 110, 55), "Play" if primary else "Explore", 26, Color.WHITE, UI.TITLE)
		UI.label(card, Rect2(10, 232, 438, 53), info.name, 40, Color.WHITE, UI.TITLE)
		UI.label(card, Rect2(20, 290, 418, 47), info.topic, 25, top, UI.BOLD)
		for j in 9:
			UI.icon(card, Rect2(38 + j * 43, 344, 33, 33), "Star", UI.GOLD if count > j else Color("4a6093"))
		UI.arrive(holder, .1 * z)
	var label := "Continue" if point.started else "Start"
	if point.phase == "complete":
		label = "Play again"
	elif point.started:
		var here: int = mini(26, point.at)
		UI.label(
			self,
			Rect2(55, 657, 1490, 60),
			"Next up   •   " + book.zones[floori(here / 9.0)].legs[floori(here / 3.0) % 3],
			29,
			UI.PALE,
			UI.BOLD
		)
	UI.focus(UI.button(self, Rect2(566, 728, 468, 94), label, go("start", page), "Play", "gold", 48))
	if page == 2:
		UI.button(self, Rect2(98, 739, 396, 76), "Fix Bit’s radio", go("project", 1), "Radio", "mint", 34)
	if point.started:
		UI.button(
			self, Rect2(1100, 741, 320, 74), "Story so far", go("memories", page), "BookOpen", "dark", 32
		)


func _story() -> void:
	var episode := pilot.active
	var book: Dictionary = pilot.atlas.books[episode]
	var close: bool = pilot.run.phase == "close"
	var at := maxi(0, int(pilot.run.at) - (1 if close else 0))
	var zone: Dictionary = book.zones[floori(at / 9.0)]
	var leg := floori(at / 3.0) % 3
	var picture: String = zone.art[int(close)]
	var cue: int = zone.voices[int(close)]
	var line: String = zone.close if close else zone.open
	var title: String = zone.name
	var button := "Next"
	if screen == "brief":
		cue = 2 if at == 0 and episode == 0 else 0
		title = zone.legs[leg]
		line = pilot.atlas.dialogue[cue] if cue else zone.goals[leg]
		button = "Fly!"
	elif close:
		button = "Hooray!"
	UI.backdrop(self, picture, .65 if screen == "brief" else .0)
	if screen == "brief":
		var launch := preload("res://flight/launch.gd").new()
		UI.mount(self, launch, UI.SCREEN)
		launch.display(pilot.config(episode, at))
		launch.changed.connect(func(gadget: int) -> void: chosen.emit("gadget", gadget))
	back()
	var tw := minf(600, UI.TITLE.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x + 63)
	var tag := UI.panel(self, Rect2(138, 32, tw, 74), Color("081745e6"), UI.LINE, 30, 2)
	UI.label(tag, Rect2(20, 0, tw - 40, 74), title, 36, Color.WHITE, UI.TITLE)
	var box := UI.panel(self, Rect2(72, 621, 1456, 225), Color("0c1e54fa"), Color("8acaff"), 40, 4)
	UI.art(box, Rect2(-37, -28, 238, 238), "cheer" if close else "pip")
	UI.panel(box, Rect2(38, 165, 101, 48), UI.GOLD, Color.TRANSPARENT, 22, 0)
	UI.label(box, Rect2(38, 165, 101, 48), "Pip", 32, UI.INK, UI.TITLE)
	UI.label(box, Rect2(217, 15, 912, 193), line, 38, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI.focus(
		UI.button(
			box,
			Rect2(1150, 80, 265, 90),
			button,
			go("advance"),
			"Rocket" if screen == "brief" else "ChevronRight",
			"gold",
			39
		)
	)
	if cue and pilot.options.voice and not pilot.options.mute:
		UI.button(
			self,
			Rect2(847 if screen == "brief" else 1480, 32, 78, 74),
			"",
			go("replay", cue),
			"Volume2",
			"dark",
			38,
			"Hear Pip again"
		)
	chosen.emit("replay", cue)
	if close:
		UI.sparkle(self, true)
	UI.arrive(box, 0, 45)


func _reward() -> void:
	var episode := pilot.active
	var book: Dictionary = pilot.atlas.books[episode]
	var at := int(pilot.run.at)
	var location: Dictionary = book.zones[floori((at - 1) / 9.0)]
	var final := at >= 27
	var prize: String = book.badge if final else location.legs[floori((at - 1) / 3.0) % 3]
	UI.backdrop(self, location.art[1 if at % 9 == 0 else 0], 0.63)
	var box := UI.panel(self, Rect2(241, 134, 1118, 700), UI.NAVY, Color(book.tint), 44, 4)
	var hero := "medal%d" % episode if final else "cheer"
	UI.float_icon(UI.art(box, Rect2(427, -105, 264, 264), hero))
	UI.label(
		box, Rect2(42, 146, 1034, 60), "BADGE EARNED" if final else "MISSION COMPLETE", 28, UI.MINT, UI.BOLD
	)
	UI.label(box, Rect2(40, 196, 1038, 81), prize, 65, UI.GOLD, UI.TITLE)
	var result: String = location.outcomes[floori((at - 1) / 3.0) % 3]
	UI.label(
		box, Rect2(50, 278, 1018, 83), result, 31, Color.WHITE, UI.BODY, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	UI.art(box, Rect2(385, 376, 54, 54), "spark")
	var actor := episode * 3 + floori((at - 1) / 9.)
	UI.button(
		box,
		Rect2(48, 369, 304, 67),
		"My play" if pilot.plays.has(str(actor)) else "Make a play",
		go("theatre", actor),
		"BookOpen",
		"blue",
		30
	)
	UI.label(
		box,
		Rect2(452, 372, 300, 64),
		"+%d sparks" % pilot.run.earned,
		38,
		Color.WHITE,
		UI.TITLE,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	var up := "All three places are shining!"
	var style := preload("res://locker/wardrobe.gd").unlocked(pilot.sparks - pilot.run.earned, pilot.sparks)
	if style:
		UI.button(box, Rect2(708, 369, 367, 67), "New hat • " + style, go("locker"), "Crown", "mint", 29)
	if not final:
		up = "Next up   •   " + str(book.zones[floori(at / 9.0)].legs[floori(at / 3.0) % 3])
	UI.label(box, Rect2(35, 446, 1048, 55), up, 31, Color.WHITE, UI.BODY)
	UI.button(box, Rect2(127, 529, 307, 81), "Home", go("home"), "House", "blue", 39)
	UI.focus(
		UI.button(
			box,
			Rect2(459, 529, 520, 81),
			"Star map" if final else "Next mission",
			go("next"),
			"Map" if final else "ArrowRight",
			"gold",
			44
		)
	)
	var status := "Saved on this device. Your crew will be here next time."
	if pilot.companion:
		status = "Saved on this device. %s will be here next time." % pilot.companion.capitalize()
	if pilot.saved:
		UI.label(box, Rect2(20, 630, 1078, 53), status, 25, UI.MINT, UI.BOLD)
	UI.sparkle(self, true)
	purse()


func _club() -> void:
	UI.backdrop(self, "hangar", .82)
	back()
	purse()
	heading("Clubhouse", "Captain Lucian’s")
	var options := [
		["Star Haven", "Build an island home for your crew.", "garden", "House", "89ffbd"],
		["Word Works", "Build words to fix Bit’s radio.", "wireless", "Radio", "f9b9ff"],
		["Star Freight", "Balance parcels for sleepy Nori.", "freight", "Magnet", "ffcb69"],
		["Cloudline Express", "Lay the tracks. Give Flick a ride!", "rail", "Route", "78e9ff"],
		["Make a play", "Choose words and direct the show.", "biscuit", "BookOpen", "ffdfa4"],
		["Sky mail", "Help Mallow deliver a parcel.", "mallow", "NotebookPen", "6cf5ed"]
	]
	for i in options.size():
		var row: Array = options[i]
		var tint := Color(row[4])
		var pick := go("project", i)
		var bookmark := ""
		if i == 4:
			pick = go("cast", 4)
			var n := pilot.plays.size()
			if n:
				bookmark = "%d friend%s" % [n, "" if n == 1 else "s"]
		elif i == 5:
			pick = go("mail")
			if pilot.replies:
				bookmark = "%d / 18 stamps" % pilot.replies.size()
		else:
			bookmark = pilot.project_label(i)
		var card := UI.button(
			self,
			Rect2(62 + i % 3 * 500, 151 + floori(i / 3.0) * 365, 475, 337),
			"",
			pick,
			"",
			"clear",
			32,
			row[0] + ". " + row[1]
		)
		card.tooltip_text = ""
		UI.card(card, Rect2(0, 0, 475, 337), row[2], tint, 32, 1.09)
		if bookmark:
			var saved := UI.panel(card, Rect2(260, 15, 196, 44), UI.NAVY, tint, 20, 2)
			UI.icon(saved, Rect2(12, 9, 25, 25), "Bookmark", tint)
			UI.label(saved, Rect2(41, 0, 144, 44), bookmark, 24, Color.WHITE, UI.BOLD)
			card.accessibility_name += " " + bookmark
		UI.icon(card, Rect2(22, 227, 41, 41), row[3], tint)
		UI.label(card, Rect2(74, 213, 378, 68), row[0], 46, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		UI.label(card, Rect2(23, 276, 432, 43), row[1], 26, tint, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT)
		UI.arrive(card, .043 * i)
		if i == page:
			UI.focus(card)


func _cast() -> void:
	UI.backdrop(self, "playhouse", .56)
	back("club", 4)
	heading("Choose your star", "Make a play")
	var cast := preload("res://crew/portraits.gd").new()
	add_child(cast)
	cast.setup(true, true)
	var grid := GridContainer.new()
	grid.position = Vector2(57, 156)
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 15)
	grid.add_theme_constant_override("v_separation", 18)
	add_child(grid)
	for id in 18:
		var character: String = preload("res://world/companion.gd").IDS[id].capitalize()
		var title: String = preload("res://theatre/scripts.gd").PLAYS[id][0]
		var existing := pilot.plays.has(str(id))
		var card := UI.button(
			grid,
			Rect2(0, 0, 235, 219),
			"",
			go("theatre", id),
			"",
			"blue" if existing else "dark",
			32,
			character + ". " + title
		)
		card.tooltip_text = ""
		card.custom_minimum_size = card.size
		UI.texture(card, Rect2(53, 0, 129, 129), cast.portrait(id), false)
		if existing:
			UI.icon(card, Rect2(178, 17, 36, 36), "BookMarked", UI.GOLD)
		UI.label(card, Rect2(8, 116, 219, 43), character, 35, UI.GOLD if existing else Color.WHITE, UI.TITLE)
		UI.label(
			card, Rect2(12, 157, 211, 54), title, 25, UI.MINT, UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
		)
		if id == page:
			UI.focus(card)
	UI.arrive(grid)


func _quick() -> void:
	UI.backdrop(self, "hangar", .77)
	heading("Quick play", "Pick a job for the crew")
	back()
	purse()
	var paths := [
		["Flight school", "Chase sparks, then try a new route.", "cover", "adventure", 0],
		["Go exploring", "Walk an island and find a friend.", "zone0", "adventure", 1],
		["Maths workshop", "Build, count and make change.", "market", "tools", 0],
		["Maths missions", "Three surprise maths puzzles.", "docks", "practice", 0],
		["English missions", "Try three story puzzles.", "caves", "practice", 1],
		["Choose a skill", "Clocks, spelling and more.", "wharf", "topics", 0]
	]
	for i in paths.size():
		var pick: Array = paths[i]
		var btn := UI.button(
			self,
			Rect2(74 + 490 * (i % 3), 135 + 321 * floori(i / 3.0), 466, 301),
			"",
			go(pick[3], pick[4]),
			"",
			"clear",
			32,
			pick[0]
		)
		btn.tooltip_text = ""
		UI.card(btn, Rect2(0, 0, 466, 301), pick[2])
		UI.label(btn, Rect2(15, 182, 436, 60), pick[0], 43, Color.WHITE, UI.TITLE)
		UI.label(btn, Rect2(15, 246, 436, 45), pick[1], 25, UI.MINT)
		UI.arrive(btn, i * .04)
		if i == 0:
			UI.focus(btn)
	UI.button(
		self,
		Rect2(74, 788, 466, 75),
		"Word Works",
		go("project", 1),
		"Radio",
		"blue",
		34
	)
	UI.button(
		self, Rect2(564, 788, 466, 75), "Build with Pip", go("build"), "Hand", "mint", 34
	)
	UI.button(
		self, Rect2(1054, 788, 466, 75), "More games", go("club"), "Gamepad2", "blue", 33
	)


func _build() -> void:
	UI.backdrop(self, "hangar", .78)
	back("quick")
	purse()
	heading("Build with Pip", "Try it with your hands first")
	var examples := [
		[95, "Simplify fractions", "Light half the valve. Join the pieces."],
		[43, "Share a tray", "Find one quarter of the treats."],
		[53, "Cross the hour", "Ride the train, then walk."],
		[70, "Missing letters", "Patch a word, one gap at a time."],
		[75, "One or many?", "Turn one puppy into puppies."],
		[111, "Sound-alikes", "Same sound. Which spelling?"]
	]
	for i in examples.size():
		var pick: Array = examples[i]
		var card := UI.button(
			self, Rect2(74 + 490 * (i % 3), 155 + 332 * (i / 3), 466, 305),
			"", go("build_first", pick[0]), "", "dark", 33, pick[1]
		)
		card.tooltip_text = ""
		card.accessibility_description = pick[2]
		var tint := UI.MINT if i < 3 else Color("dfbaff")
		UI.panel(card, Rect2(15, 15, 436, 163), Color("06153b"), Color("244782"), 22, 2)
		_sample(card, pick[0])
		UI.label(card, Rect2(17, 179, 432, 64), pick[1], 42, Color.WHITE, UI.TITLE)
		UI.label(card, Rect2(21, 242, 424, 45), pick[2], 25, tint, UI.BOLD)
		UI.arrive(card, i * .04)
		if i == 0:
			UI.focus(card)
	UI.label(self, Rect2(160, 813, 1280, 60), "Build a picture together. Then try the puzzle.", 31, UI.PALE)


func _sample(card: Button, id: int) -> void:
	match id:
		95, 43:
			for i in 4:
				var lit := i == 0 or i == 1 and id == 95
				var tile := UI.panel(
					card, Rect2(52 + 92 * i, 47, 86, 99), UI.GOLD if lit else Color("204183"),
					Color("fff7a4") if lit else UI.LINE, 16, 3
				)
				if id == 95:
					UI.icon(tile, Rect2(17, 23, 52, 52), "Sun" if lit else "Moon", UI.INK if lit else UI.PALE)
				else:
					for j in 3:
						UI.icon(tile, Rect2([10, 44, 27][j], 19 if j < 2 else 54, 31, 31), "Star", UI.INK if lit else UI.PALE)
		53:
			var clock := preload("res://puzzles/model.gd").new()
			UI.mount(card, clock, Rect2(118, -19, 230, 230))
			clock.scale = Vector2(.63, .63)
			clock.show_model({"kind": "clock", "hour": 7, "minute": 50})
			UI.icon(card, Rect2(60, 67, 60, 60), "Ticket", UI.GOLD)
			UI.icon(card, Rect2(346, 67, 60, 60), "Footprints", UI.MINT)
		70:
			for i in 3:
				var tile := UI.panel(
					card, Rect2(87 + 101 * i, 48, 89, 96), Color("44317c") if i == 1 else Color("2150a0"),
					UI.GOLD if i == 1 else UI.LINE, 18, 3
				)
				UI.label(tile, Rect2(2, 0, 85, 90), ["P", "?", "p"][i], 66, UI.GOLD if i == 1 else Color.WHITE, UI.BOLD)
		75, 111:
			for i in 2:
				var picture := preload("res://puzzles/pip/spell/pictures.gd").new()
				picture.subject = ["puppy", "puppies"][i] if id == 75 else ["see", "sea"][i]
				UI.mount(card, picture, Rect2(-20 + i * 206, 16, 300, 160))
				picture.scale = Vector2(.78, .78)
				if id == 75:
					picture.position.x -= 36 if i == 0 else 0
					picture.scale = Vector2(.70, .70)
				else:
					picture.pivot_offset_ratio = Vector2.ZERO
					picture.position = Vector2(32 + 206 * i, 27)
					picture.scale = Vector2(.55, .55)
					UI.label(card, Rect2(21 + 206 * i, 108, 187, 49), ["S E E", "S E A"][i], 35, UI.GOLD, UI.BOLD)
			if id == 75:
				UI.icon(card, Rect2(169, 78, 40, 40), "ArrowRight", UI.GOLD)


func _choose_place() -> void:
	UI.backdrop(self, "hangar", 0.79)
	heading("Where shall we fly?" if page == 0 else "Where shall we land?", "Just for fun")
	back("quick")
	for i in 18:
		var location: Dictionary = pilot.atlas.books[floori(i / 3.0)].zones[i % 3]
		var btn := UI.button(
			self,
			Rect2(61 + 500 * (i % 3), 161 + 115 * floori(i / 3.0), 475, 98),
			location.name,
			go("free", page * 18 + i),
			"Rocket" if page == 0 else "PawPrint",
			"blue" if i % 6 < 3 else "dark",
			36
		)
		if i == 0:
			UI.focus(btn)


func _free_win() -> void:
	UI.backdrop(self, "cover", .72)
	heading("Great flying!" if page == 0 else "Island lit up!", "Mission complete")
	UI.art(self, Rect2(559, 173, 482, 452), "wink")
	UI.button(self, Rect2(313, 698, 437, 102), "Quick play", go("quick"), "Zap", "blue", 45)
	UI.focus(
		UI.button(self, Rect2(799, 698, 492, 102), "New route", go("adventure", page), "Compass", "gold", 45)
	)
	purse()
	UI.sparkle(self, true)


func _settings() -> void:
	UI.backdrop(self, "hangar", .78)
	heading("Settings", "Flight deck")
	back("return")
	UI.button(self, Rect2(131, 32, 220, 72), "Credits", go("credits"), "Info", "dark", 32)
	if not in_game and not OS.has_feature("web"):
		UI.button(self, Rect2(1309, 32, 249, 72), "Quit game", go("quit"), "X", "dark", 31)
	var shortcut := "You can also press Alt + Enter."
	if OS.has_feature("macos"):
		shortcut = "Control + Command + F"
	if OS.has_feature("web"):
		shortcut = "Use the full browser window."
	var rows := [
		["mute", "All sound", "Volume2", "Use one switch for everything."],
		["voice", "Crew voices", "AudioLines", "Play recorded story lines and tips."],
		["music", "Music", "Music2", "Hear the soundtrack while you play."],
		["effects", "Sound effects", "Sparkles", "Hear movement and button sounds."],
		["assist", "Route help", "Navigation", "Steer gently towards sparks and paths."],
		["reduced", "Less motion", "Wind", "Reduce swoops, spins and moving menus."],
		["window", "Full screen", "Maximize", shortcut],
	]
	var reader = preload("res://game/reader.gd")
	if reader.available():
		rows.append(
			[
				"read_aloud",
				"Read to me",
				"BookOpenText",
				(
					"Use the device voice for puzzle text."
					if reader.english_voice()
					else "Needs an English device voice."
				)
			]
		)
	var interval := 85 if rows.size() == 8 else 97
	for i in rows.size():
		var row: Array = rows[i]
		var key: String = row[0]
		var enabled: bool = pilot.options.get(key, false)
		if key == "mute":
			enabled = not enabled
		if key == "window":
			enabled = get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
		var btn := UI.button(
			self,
			Rect2(248, 141 + i * interval, 1104, 82),
			"",
			go("toggle", i),
			"",
			"dark",
			32,
			row[1] + (" on" if enabled else " off")
		)
		btn.tooltip_text = ""
		UI.icon(btn, Rect2(26, 21, 40, 40), row[2], UI.PALE)
		UI.label(btn, Rect2(92, 0, 306, 82), row[1], 34, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		UI.label(btn, Rect2(401, 0, 535, 82), row[3], 24, UI.PALE, UI.BODY, HORIZONTAL_ALIGNMENT_LEFT)
		UI.panel(
			btn, Rect2(956, 13, 127, 56), UI.MINT if enabled else Color("273d7b"), Color.TRANSPARENT, 26, 0
		)
		UI.label(
			btn,
			Rect2(956, 13, 127, 56),
			"On" if enabled else "Off",
			29,
			UI.INK if enabled else UI.PALE,
			UI.TITLE
		)
		if i == page:
			UI.focus(btn)
	UI.label(
		self, Rect2(293, 828, 1014, 54), "Movement changes apply on your next flight or landing.", 24, UI.PALE
	)
