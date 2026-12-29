extends Control
## Captain Lucian's companions. Every postcard opens a safe return trip.
signal back
signal chosen(id: String)
signal explore(place: int)
signal direct(place: int)
signal mail

const UI := preload("res://ui/kit.gd")
const Friend := preload("res://world/companion.gd")
const Portraits := preload("res://crew/portraits.gd")
const Medal := preload("res://crew/medal.gd")
const BADGES := ["Star", "Ticket", "Radio", "Waves", "BookOpen", "Lamp"]
const LINES := [
	"I grow a new leaf every time I sneeze!",
	"My favourite snack is a volcano sandwich.",
	"I can catch snowflakes with both ears.",
	"I built a robot to scratch my back!",
	"I always save the last cookie for Pip.",
	"I know the sound of every train in space.",
	"I can copy a dragon’s snore. Tap me!",
	"My crystals glow when we solve a mystery.",
	"I’m practising my very first roar!",
	"I taught a little fish to blow bubbles.",
	"I turn rusty gears into music boxes.",
	"I sail a paper boat across the clouds.",
	"I tuck sleepy books into their nests.",
	"I once sneezed a whole page of dots!",
	"I know which stars like bedtime stories.",
	"I keep a little bit of sunrise in my pocket.",
	"I bounce rainbows around corners.",
	"I follow the moon all the way home.",
]
const HELLO := [
	"Achoo! I’m nearly a tree!",
	"One lava sandwich, extra crunchy!",
	"One tickly snowflake on each ear!",
	"Next I’ll build one to fold my socks.",
	"Here’s a little crumb for you too!",
	"Choo choo! Next stop, the sky show!",
	"Snoooore… puff! Did you feel the echo?",
	"Your first clue is in the stars!",
	"Rrrrr… squeak! Getting closer!",
	"Pop, pop, POP! There goes another one.",
	"Click, clack, tick, tock!",
	"All aboard the good ship Paperclip!",
	"Shhh! This one’s dreaming of dragons.",
	"I joined the dots and found a fox!",
	"Once upon a time, two stars fell asleep.",
	"My pocket is nice and warm!",
	"Look! A rainbow on your boots!",
	"Hello, Captain! I’ve saved you a light.",
]
const COUNT := 18
const COLUMNS := 6
const W := 147.
const H := 145.
const PINK := Color("ff80a6")
const WHITE := Color.WHITE
const LEFT := HORIZONTAL_ALIGNMENT_LEFT
const CENTRE := HORIZONTAL_ALIGNMENT_CENTER

var books: Array = []
var friends: Array = []
var badges: Array = []
var equipped := ""
var reduced := false
var sparks := 0
var index := -1
var picked := ""
var booth := Portraits.new()
var cards: Array[Button] = []
var portraits: Array[TextureRect] = []
var tags: Array[TextureRect] = []
var home: Button
var buddy: Button
var play: Button
var shows: Dictionary = {}
var make_play: Button
var action: Button
var caption: Label
var action_icon: TextureRect
var postcard: TextureRect
var where: Label
var name_line: Label
var quote: Label
var help: Label
var status: Label
var count_line: Label
var friend_title: Label


func configure(config: Dictionary) -> void:
	shows = config.get("plays", {})
	friends = config.get("friends", [])
	badges = config.get("badges", [])
	books = config.get("books", [])
	equipped = config.get("selected_friend", "")
	if not equipped in Friend.IDS or not equipped in friends:
		equipped = ""
	reduced = config.get("reduced", false)
	sparks = config.get("sparks", 0)


func _ready() -> void:
	if books.size() < 6:
		books = JSON.parse_string(FileAccess.get_file_as_string("res://data/atlas.json")).books
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UI.theme()
	UI.backdrop(self, "hangar", .82)
	add_child(booth)
	booth.setup(reduced)
	_heading()
	_profile()
	_collection()
	_medals()
	var first := Friend.IDS.find(equipped)
	if first < 0:
		for i in COUNT:
			if not Friend.IDS[i] in friends:
				first = i
				break
	_preview(maxi(0, first))
	UI.focus(cards[index])
	if not reduced:
		UI.arrive(self, 0., 8.)


func _heading() -> void:
	home = UI.button(self, Rect2(34, 30, 78, 73), "", back.emit, "House", "dark", 38, "Home")
	UI.label(self, Rect2(141, 16, 553, 94), "Captain Lucian’s crew", 54, WHITE, UI.TITLE, LEFT)
	var inbox := UI.button(self, Rect2(717, 31, 247, 70), "Sky mail", mail.emit, "NotebookPen", "mint", 33)
	buddy = UI.button(self, Rect2(986, 31, 353, 70), "", _show_buddy, "", "dark", 29, "Show my buddy")
	buddy.tooltip_text = ""
	buddy.focus_neighbor_left = buddy.get_path_to(inbox)
	inbox.focus_neighbor_right = inbox.get_path_to(buddy)
	inbox.focus_neighbor_left = inbox.get_path_to(home)
	UI.icon(buddy, Rect2(21, 14, 41, 41), "Crown", UI.GOLD)
	friend_title = UI.label(buddy, Rect2(73, 0, 259, 69), "", 29, WHITE, UI.BOLD, LEFT)
	var wallet := UI.panel(self, Rect2(1360, 31, 204, 70), UI.NAVY, UI.LINE, 34)
	UI.art(wallet, Rect2(11, 7, 56, 56), "spark")
	UI.label(wallet, Rect2(71, 0, 115, 68), str(sparks), 35, WHITE, UI.TITLE)


func _profile() -> void:
	var panel := UI.panel(self, Rect2(36, 136, 536, 725), Color("0a1a48f9"), Color("6d98ec"), 39)
	postcard = UI.card(panel, Rect2(0, 0, 536, 381), "zone0", Color("8dd9ff"), 37, .811)
	UI.panel(panel, Rect2(3, 3, 530, 375), Color("07123e54"), Color.TRANSPARENT, 34, 0)
	var signplate := UI.panel(panel, Rect2(23, 20, 295, 49), Color("071536e6"), Color("77b9ef"), 23, 2)
	UI.icon(signplate, Rect2(14, 9, 30, 30), "MapPin", UI.MINT)
	where = UI.label(signplate, Rect2(54, 0, 228, 48), "", 25, WHITE, UI.BOLD, LEFT)
	make_play = UI.button(panel, Rect2(322, 13, 203, 62), "Make a play", _direct, "BookOpen", "mint", 26)
	UI.texture(panel, Rect2(30, 57, 476, 310), booth.stage.get_texture(), false)
	# Tapping the floating model also works with touch emulation.
	play = UI.button(panel, Rect2(53, 76, 430, 284), "", _hello, "", "clear", 34, "Say hello")
	play.tooltip_text = ""
	play.focus_neighbor_top = play.get_path_to(make_play)
	make_play.focus_neighbor_top = make_play.get_path_to(home)
	make_play.focus_neighbor_bottom = make_play.get_path_to(play)
	UI.icon(panel, Rect2(457, 309, 39, 39), "Hand", UI.PALE)
	name_line = UI.label(panel, Rect2(20, 379, 496, 75), "", 60, WHITE, UI.TITLE)
	quote = UI.label(panel, Rect2(42, 451, 452, 78), "", 29, UI.PALE, UI.BODY, CENTRE, true)
	status = UI.label(panel, Rect2(23, 533, 490, 40), "", 26, UI.MINT, UI.BOLD)
	help = UI.label(panel, Rect2(22, 570, 492, 41), "", 25, WHITE, UI.BODY)
	action = UI.button(panel, Rect2(36, 622, 464, 76), "", _choose, "", "gold", 36)
	action_icon = UI.icon(action, Rect2(28, 17, 42, 42), "MapPin", UI.INK)
	caption = UI.label(action, Rect2(76, 0, 363, 76), "", 37, UI.INK, UI.TITLE)
	action.focus_neighbor_top = action.get_path_to(play)
	play.focus_neighbor_bottom = play.get_path_to(action)
	home.focus_neighbor_bottom = home.get_path_to(play)


func _collection() -> void:
	UI.label(self, Rect2(613, 116, 275, 58), "Island friends", 39, WHITE, UI.TITLE, LEFT)
	count_line = UI.label(
		self, Rect2(886, 123, 136, 46), "%d / %d" % [friends.size(), COUNT], 32, UI.MINT, UI.TITLE, LEFT
	)
	UI.icon(self, Rect2(1176, 130, 31, 31), "Heart", PINK)
	UI.label(self, Rect2(1214, 119, 150, 51), "In crew", 26, WHITE, UI.BOLD, LEFT)
	UI.icon(self, Rect2(1384, 130, 31, 31), "Crown", UI.GOLD)
	UI.label(self, Rect2(1428, 119, 135, 51), "With Pip", 26, WHITE, UI.BOLD, LEFT)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.position = Vector2(611, 186)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 16)
	add_child(grid)
	for i in COUNT:
		var card := UI.button(
			grid, Rect2(0, 0, W, H), "", _select.bind(i), "", "clear", 29, Friend.IDS[i].capitalize()
		)
		card.name = Friend.IDS[i]
		card.custom_minimum_size = Vector2(W, H)
		card.tooltip_text = ""
		card.focus_entered.connect(_preview.bind(i))
		var character := UI.texture(card, Rect2(4, -11, W - 8, W - 8), booth.portrait(i), false)
		UI.label(card, Rect2(6, 98, W - 12, 44), Friend.IDS[i].capitalize(), 26, WHITE, UI.TITLE)
		var pin := UI.icon(card, Rect2(W - 36, 10, 26, 26), "Heart", PINK)
		if shows.has(str(i)):
			UI.icon(card, Rect2(10, 10, 28, 28), "BookOpen", UI.MINT)
			card.accessibility_name += ". Saved play"
		portraits.append(character)
		tags.append(pin)
		cards.append(card)
	for i in COUNT:
		var button := cards[i]
		var col := i % COLUMNS
		button.focus_neighbor_left = button.get_path_to(action if col == 0 else cards[i - 1])
		button.focus_neighbor_right = button.get_path_to(action if col == 5 else cards[i + 1])
		button.focus_neighbor_top = button.get_path_to(buddy if i < COLUMNS else cards[i - COLUMNS])
		button.focus_neighbor_bottom = button.get_path_to(action if i >= 12 else cards[i + COLUMNS])
		_paint(i)


func _medals() -> void:
	UI.label(self, Rect2(613, 662, 270, 53), "Story badges", 38, WHITE, UI.TITLE, LEFT)
	UI.label(self, Rect2(888, 668, 112, 43), "%d / 6" % badges.count(true), 32, UI.GOLD, UI.TITLE, LEFT)
	if badges.count(true) == 6:
		UI.label(
			self,
			Rect2(1011, 665, 537, 49),
			"All six stories complete!",
			27,
			UI.GOLD,
			UI.BOLD,
			HORIZONTAL_ALIGNMENT_RIGHT
		)
	else:
		UI.label(
			self,
			Rect2(1011, 665, 537, 49),
			"Finish a story to earn its badge.",
			26,
			UI.PALE,
			UI.BODY,
			HORIZONTAL_ALIGNMENT_RIGHT
		)
	for i in 6:
		var book: Dictionary = books[i]
		var earned: bool = i < badges.size() and badges[i]
		var medallion := Medal.new()
		medallion.tint = Color(book.tint)
		medallion.earned = earned
		UI.mount(self, medallion, Rect2(611 + 161 * i, 721, W, 144))
		var icon := UI.icon(
			medallion, Rect2(52, 23, 43, 43), BADGES[i], UI.INK if earned else Color("8ba7da")
		)
		icon.accessibility_description = "Awarded for " + book.title if earned else "Finish " + book.title
		UI.label(
			medallion,
			Rect2(1, 99, W - 2, 62),
			book.badge.replace(" ", "\n"),
			23,
			UI.GOLD if earned else UI.PALE,
			UI.BOLD
		)


func _paint(i: int) -> void:
	var card := cards[i]
	var id: String = Friend.IDS[i]
	var found := id in friends
	var here := id == equipped
	var highlighted := i == index
	var bg := Color("1b386c") if found else Color("102350")
	var rim := Color("559add") if found else Color("324e8d")
	if here:
		bg = Color("2d377e")
		rim = UI.GOLD
	if highlighted:
		bg = Color("2258a9")
		rim = UI.MINT
	card.add_theme_stylebox_override("normal", UI.shape(bg, rim, 28, 5 if highlighted else 3, 5))
	card.add_theme_stylebox_override("hover", UI.shape(bg.lightened(.11), rim.lightened(.18), 28, 4, 5))
	card.add_theme_stylebox_override("pressed", UI.shape(bg.darkened(.13), UI.GOLD, 28, 4, 2))
	card.accessibility_description = (
		"Travelling with Pip" if here else "In your crew" if found else "Find on " + _zone(i).name
	)
	tags[i].visible = found
	tags[i].modulate = UI.GOLD if here else PINK
	tags[i].texture = (
		preload("res://assets/icons/Crown.svg") if here else preload("res://assets/icons/Heart.svg")
	)
	portraits[i].modulate = WHITE if found or highlighted else Color(.77, .85, 1., .86)


func _zone(i: int) -> Dictionary:
	return books[floori(i / 3.)].zones[i % 3]


func _preview(i: int) -> void:
	if i == index:
		return
	var old := index
	index = i
	picked = Friend.IDS[index]
	var location := _zone(i)
	where.text = location.name
	postcard.texture = load("res://assets/art/%s.webp" % location.art[0])
	name_line.text = picked.capitalize()
	var saved := shows.has(str(i))
	make_play.get_node("Caption").text = "My play" if saved else "Make a play"
	make_play.accessibility_name = "My play" if saved else "Make a play"
	make_play.theme_type_variation = &"GoldDeck" if saved else &"MintDeck"
	quote.text = LINES[i]
	play.accessibility_name = "Say hello to " + name_line.text
	booth.show_friend(i)
	if old >= 0:
		_paint(old)
	_paint(index)
	_update_action()


func _select(i: int) -> void:
	_preview(i)
	if UI.pad:
		UI.focus(action)


func _show_buddy() -> void:
	var i := Friend.IDS.find(equipped)
	if i < 0:
		for slot in COUNT:
			if Friend.IDS[slot] in friends:
				i = slot
				break
	if i < 0:
		i = index
	_preview(i)
	UI.focus(action)


func _direct() -> void:
	direct.emit(index)


func select_friend(place: int) -> void:
	_preview(place)
	UI.focus(cards[place])


func _update_action() -> void:
	friend_title.text = "Pip + " + equipped.capitalize() if equipped else "Choose a buddy"
	buddy.accessibility_name = friend_title.text
	var visiting := picked == equipped
	var met := picked in friends
	action.focus_neighbor_right = action.get_path_to(cards[index])
	action.focus_neighbor_left = action.get_path_to(cards[index])
	buddy.focus_neighbor_left = buddy.get_path_to(home)
	buddy.focus_neighbor_bottom = buddy.get_path_to(cards[index])
	home.focus_neighbor_right = home.get_path_to(buddy)
	action.theme_type_variation = &"BlueDeck" if visiting else &"MintDeck" if met else &"GoldDeck"
	caption.add_theme_color_override("font_color", WHITE if visiting else UI.INK)
	action_icon.modulate = WHITE if visiting else UI.INK
	if visiting:
		status.text = "Flying with Pip"
		status.add_theme_color_override("font_color", UI.GOLD)
		help.text = "I’ll come along on your island walks."
		action_icon.texture = preload("res://assets/icons/House.svg")
		caption.text = "Rest at home"
	elif met:
		status.text = "In your crew"
		status.add_theme_color_override("font_color", UI.MINT)
		help.text = "Take me along on your island walks."
		action_icon.texture = preload("res://assets/icons/Crown.svg")
		caption.text = "Take " + picked.capitalize()
	else:
		status.text = "Meet me in " + where.text + "!"
		status.add_theme_color_override("font_color", PINK)
		help.text = "Tap my pink heart on the island."
		action_icon.texture = preload("res://assets/icons/MapPin.svg")
		caption.text = "Find " + picked.capitalize()
	action.accessibility_name = caption.text
	action.accessibility_description = help.text


func _choose() -> void:
	if not picked in friends:
		explore.emit(index)
		return
	var before := Friend.IDS.find(equipped)
	equipped = "" if equipped == picked else picked
	if before >= 0:
		_paint(before)
	_paint(index)
	_update_action()
	if not equipped.is_empty():
		_cheer()
	chosen.emit(equipped)


func _cheer() -> void:
	if reduced:
		return
	booth.cheer()
	UI.sparkle(self, true)


func _hello() -> void:
	quote.text = HELLO[index] if quote.text == LINES[index] else LINES[index]
	_cheer()
