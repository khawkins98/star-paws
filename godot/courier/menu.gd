extends Control

## Briefing, lesson cards and job selection share the same screen layer.
const UI = preload("res://ui/kit.gd")
const Nori = preload("res://courier/nori.gd")
const Order = preload("res://courier/order.gd")
const Logbook = preload("res://courier/logbook.gd")
const SUBTITLE := "That’s Nori, the sky whale! She’s still asleep. Let’s get the cargo balanced before she wakes up."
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
		"Pip   “" + SUBTITLE + "”",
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
			"A sneeze scattered her supplies. Pilot the magnet lift and deliver her breakfast. Will she blow tonight’s stars into the sky?",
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
	logbook: Logbook, act: int, next: Callable, choose: Callable, back: Callable, example: Callable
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
		UI.button(
			self,
			Rect2(122 + i * 343, 183, 327, 76),
			Order.ACTS[i],
			choose.bind(i),
			"",
			"violet" if i == act else "blue",
			26
		)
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
	UI.label(
		self,
		Rect2(131, 749, 976, 66),
		"Choose a load to continue. You can play finished loads again.",
		26,
		UI.PALE,
		UI.BOLD
	)
	UI.button(self, Rect2(1140, 744, 330, 68), "See example", example, "Lightbulb", "blue", 28)
	UI.focus(ret)
