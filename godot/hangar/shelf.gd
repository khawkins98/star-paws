extends Control

## Four static models at a time keep the rendering work the same as the
## collection grows. The live inspection camera stays on the flying ship.
signal select(index: int)
signal create(copy: bool)
signal puzzle

const UI = preload("res://ui/kit.gd")
const Preview = preload("res://hangar/preview.gd")
const Fleet = preload("res://hangar/fleet.gd")
const PAGE := 4

var cards: Array[Button] = []
var page := 0
var _fleet: Fleet
var _classic: bool
var _can_save: bool


func open(fleet: Fleet, classic: bool, can_save: bool) -> void:
	_fleet = fleet
	_classic = classic
	_can_save = can_save
	_show_page(floori(fleet.active / float(PAGE)))


func close() -> void:
	cards.clear()
	UI.clear(self)
	hide()


func _show_page(number: int) -> void:
	close()
	show()
	page = number
	var first := page * PAGE
	var count := _fleet.ships.size()
	var pages := ceili(count / float(PAGE))
	var chosen := 0
	var flying := "Classic" if _classic else _fleet.title(_fleet.active)
	UI.panel(self, Rect2(162, 119, 491, 62), UI.NAVY, UI.LINE, 27)
	UI.label(self, Rect2(175, 119, 466, 62), "Flying   •   " + flying, 29, UI.GOLD, UI.TITLE)
	for i in range(first, mini(first + PAGE, count)):
		var local := i - first
		var active := i == _fleet.active and not _classic
		if i == _fleet.active:
			chosen = local
		var title := _fleet.title(i)
		var rect := Rect2(841 + 356 * (local % 2), 201 + 216 * floori(local / 2.0), 336, 198)
		if i == count - 1 and local % 2 == 0:
			rect.position.x = 1019
		var card := UI.button(self, rect, "", select.emit.bind(i), "", "violet" if active else "dark", 22, title)
		card.tooltip_text = ""
		card.accessibility_description = "Current ship" if active else "Choose this ship"
		var model := Preview.new()
		model.name = "Model"
		model.thumbnail = true
		model.size = Vector2(286, 151)
		UI.mount(card, model, Rect2(Vector2(25, 2), model.size))
		model.present(_fleet.ships[i].layout, _fleet.ships[i].paint, false)
		UI.label(card, Rect2(13, 144, 310, 47), title, 28, Color.WHITE, UI.TITLE)
		if active:
			UI.icon(card, Rect2(279, 13, 40, 40), "CircleCheck", UI.MINT)
		cards.append(card)
	if cards.size() <= 2:
		UI.panel(self, Rect2(841, 423, 692, 188), Color("182f6c"), Color("3659a6"), 25)
		UI.art(self, Rect2(852, 432, 170, 170), "bit")
		UI.label(self, Rect2(1011, 434, 496, 68), "Repair a ship to keep it here!", 28, UI.MINT, UI.BOLD)
		UI.button(self, Rect2(1072, 510, 366, 71), "Wing puzzle", puzzle.emit, "Puzzle", "blue", 30)
	if pages > 1:
		var prev := UI.button(
			self, Rect2(847, 643, 78, 70), "", _show_page.bind(page - 1), "ChevronLeft", "dark", 39, "Previous page"
		)
		var next := UI.button(
			self, Rect2(1450, 643, 78, 70), "", _show_page.bind(page + 1), "ChevronRight", "dark", 39, "Next page"
		)
		prev.disabled = page == 0
		next.disabled = page == pages - 1
	var tally := "Page %d of %d" % [page + 1, pages] if pages > 1 else "%d ships" % count if count > 1 else "1 ship"
	UI.label(self, Rect2(930, 636, 512, 46), tally, 28, Color.WHITE, UI.TITLE)
	var note := "Ships save automatically." if _can_save else "Ships stay for this visit only."
	UI.label(self, Rect2(930, 680, 512, 44), note, 24, UI.MINT if _can_save else UI.GOLD, UI.BOLD)
	UI.button(self, Rect2(841, 746, 336, 80), "New ship", create.emit.bind(false), "Plus", "mint", 31)
	UI.button(
		self,
		Rect2(1197, 746, 336, 80),
		"Copy " + _fleet.title(_fleet.active),
		create.emit.bind(true),
		"Blocks",
		"blue",
		29
	)
	UI.focus(cards[chosen])


func update_paint() -> void:
	var i := _fleet.active - page * PAGE
	if not _classic and i >= 0 and i < cards.size():
		var model := cards[i].get_node("Model") as Preview
		model.present(_fleet.ships[_fleet.active].layout, _fleet.ships[_fleet.active].paint, false)
