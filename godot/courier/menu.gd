extends Control

## Briefing, lesson cards and job selection share the same screen layer.
const UI = preload("res://ui/kit.gd")
const Nori = preload("res://courier/nori.gd")
const Order = preload("res://courier/order.gd")
const Logbook = preload("res://courier/logbook.gd")
const Mystery = preload("res://courier/mystery.gd")
const Showcase = preload("res://courier/showcase.gd")
const SUBTITLE := "That’s Nori, the sky whale! She’s still asleep. Let’s get the cargo balanced before she wakes up."
const QUIET_INTRO := "That’s Nori, the sky whale! She sneezed in her sleep and scattered the cargo. Let’s balance it!"
const LESSONS := [
	[
		"The lower pan is heavier. Both pans must carry the same mass for the lift to fly.",
		"1 kg",
		"2 kg",
		"3 kg",
		"The wide end of > or < faces the heavier pan. The = sign shows a match. Both pans must carry the same number of kilograms (kg)."
	],
	[
		"Nori needs breakfast! To warm the oven, load both pans exactly as the order says.",
		"8 kg",
		"2 kg",
		"10 kg",
		"If both sides have 8 kg, the beam is level. For 10 kg on each side, I still need to add 2 kg to each."
	],
	[
		"These tiny toppings are weighed in grams (g). A gram is a small unit of mass.",
		"50 g",
		"50 g",
		"100 g",
		"Two 50 g parcels balance one 100 g parcel. Check the totals in grams."
	],
	[
		"Breakfast is ready! Some parcels show kilograms. The lift shows grams.",
		"500 g",
		"500 g",
		"1 kg",
		"1 kilogram (kg) = 1,000 grams (g). I can swap a 1 kg parcel for two 500 g parcels."
	]
]


func close() -> void:
	UI.clear(self)
	hide()


func _start() -> void:
	close()
	show()
	mouse_filter = Control.MOUSE_FILTER_STOP


func _whale(rect: Rect2) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(rect.size)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_2X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var camera := Camera3D.new()
	camera.set_orthogonal(2.5, .1, 80)
	camera.position = Vector3(.32, 1.52, 10)
	camera.rotation.x = -.15
	camera.current = true
	view.add_child(camera)
	var friend := Nori.new()
	view.add_child(friend)
	friend.pose(0, 0, 0, true)
	UI.texture(self, rect, view.get_texture(), false)


func opening(hear: bool, back: Callable, replay: Callable, start: Callable) -> void:
	_start()
	UI.art(self, UI.SCREEN, "freight", true)
	_whale(Rect2(1197, 43, 380, 171))
	UI.button(self, Rect2(27, 24, 160, 71), "Back", back, "ArrowLeft", "dark", 30)
	UI.panel(self, Rect2(26, 577, 1548, 298), Color("091844fa"), UI.LINE, 37, 4)
	UI.icon(self, Rect2(64, 599, 56, 56), "Magnet", UI.MINT)
	UI.label(self, Rect2(136, 591, 653, 69), "Star Freight", 50, UI.GOLD, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
	UI.label(
		self,
		Rect2(64, 663, 1062, 99),
		"Pip   “" + (SUBTITLE if hear else QUIET_INTRO) + "”",
		32,
		Color.WHITE,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	(
		UI
		. label(
			self,
			Rect2(64, 761, 1062, 91),
			"Take your time. Only breakfast can wake her! Can your magnet lift deliver it so Nori can blow stars into the sky?",
			26,
			UI.MINT,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
	)
	var next := UI.button(
		self, Rect2(1164, 628 if hear else 676, 366, 93), "Take the controls", start, "Rocket", "gold", 32
	)
	if hear:
		UI.button(self, Rect2(1164, 747, 366, 78), "Listen again", replay, "Volume2", "blue", 30)
	UI.focus(next)


func chapter(index: int, next: Callable, back: Callable, review := false) -> void:
	_start()
	UI.panel(self, UI.SCREEN, Color("0610369e"), Color.TRANSPARENT, 0, 0)
	UI.panel(self, Rect2(197, 75, 1206, 752), UI.NAVY, UI.LINE, 40, 4)
	var copy: Array = LESSONS[index]
	UI.label(self, Rect2(267, 105, 1066, 79), Order.ACTS[index], 54, UI.GOLD, UI.TITLE)
	UI.label(
		self, Rect2(275, 203, 1050, 102), copy[0], 35, Color.WHITE, UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	for j in 3:
		var x := 300 + j * 379
		UI.panel(
			self,
			Rect2(x, 347, 242, 137),
			Color("144b82") if j < 2 else Color("4a3390"),
			UI.MINT if j < 2 else UI.GOLD,
			24
		)
		UI.label(self, Rect2(x + 9, 347, 224, 137), copy[1 + j], 50, Color.WHITE, UI.TITLE)
		if j < 2:
			UI.label(self, Rect2(x + 249, 347, 118, 137), "+" if j == 0 else "=", 68, UI.GOLD, UI.TITLE)
	UI.label(
		self, Rect2(275, 510, 1050, 134), copy[4], 33, UI.MINT, UI.BOLD, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	if review:
		UI.focus(UI.button(self, Rect2(550, 684, 500, 83), "Back to jobs", next, "ClipboardList", "gold", 33))
		return
	UI.button(self, Rect2(414, 684, 244, 83), "Back", back, "ArrowLeft", "dark", 32)
	var go := UI.button(self, Rect2(702, 684, 485, 83), "Start loading", next, "Magnet", "gold", 34)
	UI.focus(go)


func jobs(
	logbook: Logbook,
	act: int,
	next: Callable,
	choose: Callable,
	back: Callable,
	example: Callable,
	toys: Callable,
	sandbox: Callable
) -> void:
	_start()
	UI.panel(self, UI.SCREEN, Color("061036ce"), Color.TRANSPARENT, 0, 0)
	UI.panel(self, Rect2(86, 51, 1428, 798), UI.NAVY, UI.LINE, 40, 4)
	var ret := UI.button(self, Rect2(120, 84, 180, 69), "Return", back, "ArrowLeft", "dark", 27)
	UI.label(self, Rect2(366, 73, 868, 88), "Star Freight jobs", 54, UI.GOLD, UI.TITLE)
	UI.label(
		self,
		Rect2(1241, 82, 206, 70),
		"%d / %d" % [logbook.completed.size(), Order.JOURNEY],
		36,
		UI.MINT,
		UI.TITLE
	)
	for i in 4:
		var tab := UI.button(
			self,
			Rect2(122 + i * 343, 164, 327, 99),
			"",
			choose.bind(i),
			"",
			"violet" if i == act else "blue",
			26,
			Order.ACTS[i] + " • " + Order.SKILLS[i]
		)
		tab.tooltip_text = ""
		UI.label(tab, Rect2(9, 8, 309, 42), Order.ACTS[i], 29, Color.WHITE, UI.TITLE)
		UI.label(tab, Rect2(9, 48, 309, 40), Order.SKILLS[i], 24, UI.GOLD if i == act else UI.MINT, UI.BOLD)
	for i in 6:
		var id := act * 6 + i
		var order := Order.new(id)
		var done := id in logbook.completed
		var title := "%d   •   %s" % [id + 1, order.name]
		var rect := Rect2(125 + (i % 2) * 687, 292 + floori(i / 2.0) * 150, 660, 132)
		var card := UI.button(
			self, rect, "", next.bind(id), "", "blue" if id == logbook.active else "dark", 27, title
		)
		card.tooltip_text = ""
		UI.icon(card, Rect2(29, 35, 62, 62), "CircleCheck" if done else "Box", UI.MINT if done else UI.GOLD)
		UI.label(card, Rect2(115, 9, 519, 64), title, 32, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT)
		UI.label(card, Rect2(115, 65, 521, 55), order.goal(), 25, UI.PALE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		if id == logbook.active or (i == 0 and floori(logbook.active / 6.0) != act):
			ret = card
	UI.button(self, Rect2(125, 744, 282, 68), "Free play", sandbox, "Blocks", "blue", 28)
	UI.button(self, Rect2(428, 744, 394, 68), "Mystery cargo", toys, "KeyRound", "violet", 29)
	UI.button(self, Rect2(1140, 744, 330, 68), "See example", example, "Lightbulb", "blue", 28)
	UI.focus(ret)


func lesson(start: Callable, back: Callable) -> void:
	_start()
	UI.panel(self, UI.SCREEN, Color("061036d0"), Color.TRANSPARENT, 0, 0)
	UI.panel(self, Rect2(154, 71, 1292, 758), UI.NAVY, UI.LINE, 42, 4)
	UI.label(self, Rect2(200, 111, 1200, 76), "The missing labels", 56, UI.GOLD, UI.TITLE)
	(
		UI
		. label(
			self,
			Rect2(238, 197, 1124, 102),
			"Nori’s sneeze blew the labels off her wind-up toys! Each lock clicks open when its parcel is balanced.",
			33,
			Color.WHITE,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_CENTER,
			true
		)
	)
	for j in 3:
		var example: Array = [
			["?  >  2 kg", "The left pan sinks. My parcel is heavier. I’ll try more."],
			["?  <  4 kg", "The right pan sinks. I’ll take off 1 kg."],
			["?  =  3 kg", "Level! My parcel has a mass of 3 kg."]
		][j]
		var x := 210 + j * 400
		UI.panel(self, Rect2(x, 327, 374, 207), Color("183776"), UI.MINT if j == 2 else UI.LINE, 23)
		UI.label(self, Rect2(x + 20, 339, 334, 70), example[0], 42, UI.MINT if j == 2 else UI.GOLD, UI.TITLE)
		UI.label(
			self,
			Rect2(x + 18, 406, 338, 115),
			example[1],
			27,
			Color.WHITE,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_CENTER,
			true
		)
	UI.label(
		self,
		Rect2(217, 564, 1166, 78),
		"Your turn. Put weights on the right. What’s inside?",
		35,
		UI.MINT,
		UI.TITLE
	)
	UI.button(self, Rect2(288, 682, 371, 81), "Back", back, "ArrowLeft", "dark", 32)
	UI.focus(UI.button(self, Rect2(710, 682, 597, 81), "Weigh my parcel", start, "Magnet", "gold", 34))


func collection(
	book: Logbook, choose: Callable, back: Callable, replay: Callable, parade: Callable, reduced: bool
) -> void:
	_start()
	UI.panel(self, UI.SCREEN, Color("040a28d7"), Color.TRANSPARENT, 0, 0)
	var frame := UI.panel(self, Rect2(45, 34, 1510, 831), UI.NAVY, UI.LINE, 41, 4)
	UI.button(frame, Rect2(37, 34, 186, 72), "Return", back, "ArrowLeft", "dark", 28)
	UI.label(frame, Rect2(266, 28, 978, 83), "Mystery cargo", 55, UI.GOLD, UI.TITLE)
	UI.label(
		frame,
		Rect2(1242, 37, 219, 66),
		"%d / %d toys" % [book.discoveries.size(), Mystery.SIZE],
		32,
		UI.MINT,
		UI.TITLE
	)
	var complete := book.discoveries.size() == Mystery.SIZE
	var intro := "Weigh each parcel to find Nori’s wind-up toys."
	if complete:
		intro = "The whole troupe is here! Take a bow, Captain Lucian."
	UI.label(frame, Rect2(89, 112, 1332, 57), intro, 32, Color.WHITE, UI.BOLD)
	var ready: Button
	var show := Showcase.new()
	for row in 3:
		var y := 189 + row * 173
		UI.label(frame, Rect2(26, y + 22, 167, 47), ["Start", "Smaller", "Mixed"][row], 27, UI.PALE, UI.BOLD)
		UI.label(frame, Rect2(26, y + 67, 167, 49), ["kg", "g", "kg + g"][row], 35, UI.MINT, UI.TITLE)
		for column in 4:
			var i := 4 * row + column
			var x := 202 + column * 317
			var known := i in book.discoveries
			var title: String = Mystery.TOYS[i][0] if known else "Box %d" % (i + 1)
			var subtitle := "Visit" if i in book.unwrapped else "Weigh"
			var selected := book.box == i
			var card := UI.button(
				frame,
				Rect2(x, y, 295, 151),
				"",
				choose.bind(i),
				"",
				"violet" if selected else "blue" if known else "dark",
				27,
				title + " • " + subtitle
			)
			card.tooltip_text = ""
			if not known:
				UI.icon(card, Rect2(38, 28, 74, 74), "Box", UI.LINE)
				UI.icon(card, Rect2(75, 73, 43, 43), "CircleHelp", UI.GOLD)
			UI.label(card, Rect2(144, 26, 135, 53), title, 31, Color.WHITE, UI.TITLE)
			UI.label(card, Rect2(144, 77, 135, 44), subtitle, 25, UI.GOLD if selected else UI.MINT, UI.BOLD)
			if selected:
				ready = card
	if not book.discoveries.is_empty():
		show.setup(frame, Rect2(202, 189, 1250, 498), reduced)
		for i in book.discoveries:
			show.exhibit(i, Vector2(76 + 317 * (i % 4), 79 + 173 * floori(i / 4.)), 118.)
	else:
		show.free()
	UI.button(frame, Rect2(54, 732, 377, 68), "See example", replay, "Lightbulb", "blue", 30)
	if complete:
		UI.button(frame, Rect2(972, 732, 475, 68), "Start the parade", parade, "Stars", "gold", 32)
	else:
		UI.label(
			frame, Rect2(507, 733, 943, 67), "Find all twelve for the clockwork parade.", 28, UI.PALE, UI.BOLD
		)
	UI.focus(ready)


func reveal(
	order: Order,
	arrangement: String,
	fresh: bool,
	complete: bool,
	reduced: bool,
	next: Callable,
	again: Callable,
	shelf: Callable,
	play: Callable,
	leave: Callable
) -> void:
	_start()
	UI.panel(self, UI.SCREEN, Color("030930be"), Color.TRANSPARENT, 0, 0)
	UI.button(self, Rect2(94, 16, 207, 69), "Story", leave, "BookOpen", "dark", 31)
	var frame := UI.panel(self, Rect2(94, 103, 1412, 694), UI.NAVY, UI.MINT, 42, 4)
	UI.panel(frame, Rect2(44, 40, 529, 529), Color("183675"), UI.LINE, 42)
	var hero := Showcase.new()
	hero.setup(frame, Rect2(53, 49, 511, 511), reduced)
	hero.unbox(order.toy, fresh)
	UI.label(frame, Rect2(594, 63, 761, 69), "Meet %s!" % Mystery.TOYS[order.toy][0], 56, UI.GOLD, UI.TITLE)
	UI.label(
		frame,
		Rect2(627, 144, 699, 155),
		order.event,
		33,
		Color.WHITE,
		UI.BOLD,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	UI.panel(frame, Rect2(626, 350, 689, 181), Color("173778"), UI.LINE, 29)
	UI.label(
		frame,
		Rect2(650, 364, 642, 52),
		"Your parcel weighs " + order.units(order.target) + ".",
		31,
		UI.MINT,
		UI.BOLD
	)
	UI.label(frame, Rect2(649, 421, 642, 75), order.equation(arrangement), 40, Color.WHITE, UI.TITLE)
	var spin := func() -> void:
		hero.wind()
		play.call()
	UI.button(
		frame, Rect2(46, 45, 523, 519), "", spin, "", "clear", 25, "Play with " + Mystery.TOYS[order.toy][0]
	)
	UI.button(frame, Rect2(69, 585, 480, 74), "Wind up", spin, "KeyRound", "violet", 32)
	UI.button(frame, Rect2(603, 585, 212, 74), "Toy box", shelf, "ToyBrick", "blue", 28)
	UI.button(frame, Rect2(834, 585, 259, 74), "New weight", again, "RefreshCw", "blue", 28)
	UI.focus(
		UI.button(
			frame,
			Rect2(1114, 585, 238, 74),
			"Parade" if complete else "Next box",
			next,
			"Stars" if complete else "ArrowRight",
			"gold",
			29
		)
	)
	if fresh and not reduced:
		UI.sparkle(self, true)


func parade(shelf: Callable, back: Callable, play: Callable, reduced: bool) -> void:
	_start()
	UI.panel(self, UI.SCREEN, Color("040828d6"), Color.TRANSPARENT, 0, 0)
	UI.panel(self, Rect2(44, 40, 1512, 820), UI.NAVY, UI.LINE, 41, 4)
	UI.label(self, Rect2(116, 70, 1368, 84), "The clockwork parade", 57, UI.GOLD, UI.TITLE)
	UI.label(
		self,
		Rect2(125, 149, 1350, 66),
		"Twelve keys click. A dozen toys dance. Even Nori taps her tail!",
		31,
		Color.WHITE,
		UI.BOLD
	)
	for row in 2:
		UI.panel(self, Rect2(110, 281 + row * 216, 1380, 133), Color("223777"), UI.LINE, 49)
		UI.panel(
			self,
			Rect2(123, 394 + row * 216, 1354, 18),
			UI.MINT if row == 1 else UI.GOLD,
			Color.TRANSPARENT,
			9,
			0
		)
	var players := Showcase.new()
	players.setup(self, Rect2(95, 203, 1410, 461), reduced)
	for i in Mystery.SIZE:
		players.exhibit(i, Vector2(134 + 228 * (i % 6), 117 + 217 * floori(i / 6.)), 186.)
	var wind := func() -> void:
		players.wind()
		play.call()
	UI.label(
		self,
		Rect2(125, 657, 1350, 55),
		"Which parcel could you balance in two different ways?",
		30,
		UI.MINT,
		UI.BOLD
	)
	UI.button(self, Rect2(167, 739, 321, 78), "Toy box", shelf, "ToyBrick", "blue", 30)
	var title := "New pose" if reduced else "Wind up all"
	UI.focus(UI.button(self, Rect2(540, 739, 510, 78), title, wind, "KeyRound", "gold", 34))
	UI.button(self, Rect2(1105, 739, 321, 78), "Story", back, "BookOpen", "blue", 30)
	players.wind()
	if not reduced:
		UI.sparkle(self, true)
