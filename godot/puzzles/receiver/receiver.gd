extends Control

## A pocket instrument. Never starts an attempt, gives feedback about
## correctness, spends a hint, or takes focus away from the actual puzzle.
signal sound(kind: String)

const Paint := preload("res://puzzles/receiver/paint.gd")
const Chart := preload("res://puzzles/receiver/chart.gd")
const Printer := preload("res://puzzles/receiver/printer.gd")
const LETTERS := [56, 59, 62, 65, 71, 74, 80, 110, 113, 119, 122, 125, 128, 134, 137, 142, 155, 161]
const WINDOWS := [
	[Printer, LETTERS, "Message printer", "place"],
	[Chart, [61], "Map", "trade"],
	[preload("res://puzzles/receiver/torch.gd"), [54, 55, 63, 64], "Search torch", "ready"],
	[preload("res://puzzles/receiver/bell.gd"), [57], "Talking doorbell", "spring"],
	[preload("res://puzzles/receiver/radio.gd"), [58, 60, 69, 70, 75, 77, 78], "Radio", "trade"],
	[preload("res://puzzles/receiver/recording.gd"), [66, 68, 127, 150], "Recording", "rail"],
	[preload("res://puzzles/receiver/camera.gd"), [72], "Family camera", "rail"],
	[preload("res://puzzles/receiver/phone.gd"), [76, 79], "Flick’s phone", "whistle"],
	[preload("res://puzzles/receiver/bridge.gd"), [108, 109, 114], "Canopy drawbridge", "bridge"],
	[preload("res://puzzles/receiver/folio.gd"), [111, 112], "Winged book", "glide"],
	[preload("res://puzzles/receiver/diary.gd"), [67, 73, 115, 118, 123, 129, 131, 132], "Logbook", "rail"],
	[preload("res://puzzles/receiver/ink.gd"), [116, 117, 120, 121, 124], "Quill and ink", "place"],
	[preload("res://puzzles/receiver/orbit.gd"), [126, 130, 133], "Model planet", "magnet"],
	[preload("res://puzzles/receiver/lantern.gd"), [135, 138], "Lantern plan", "rail"],
	[preload("res://puzzles/receiver/lantern.gd"), [153], "Aurora lantern", "trade"],
	[preload("res://puzzles/receiver/post.gd"), [157, 160], "Mail tray", "glide"],
	[preload("res://puzzles/receiver/mirror.gd"), [144, 148], "Ice mirror", "ready"]
]

var art: Paint


static func supports(id: int) -> bool:
	for entry: Array in WINDOWS:
		if id in entry[1]:
			return true
	return false


func tune(id: int, q: Dictionary, reduced: bool) -> void:
	if art:
		Paint.UI.clear(self)
		art = null
	clip_contents = true
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	mouse_filter = MOUSE_FILTER_STOP
	for entry: Array in WINDOWS:
		if id in entry[1]:
			art = entry[0].new()
			art.id = id
			art.reduced = reduced
			art.accessibility_name = entry[2]
			art.sfx = entry[3]
			if art is Chart:
				art.read_map(q.text)
			add_child(art)
			art.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			if not art is Chart:
				Paint.UI.icon(self, Rect2(267, 7, 26, 26), "Hand", Paint.SKY)
			return
	mouse_filter = MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape = CURSOR_ARROW


func set_reduced(value: bool) -> void:
	if art:
		art.reduced = value
		if value and art.is_processing():
			art.settle()


func feed(pieces: int) -> void:
	if art is Printer:
		art.feed(pieces)


func _gui_input(event: InputEvent) -> void:
	if art and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		art.tap()
		sound.emit(art.sfx)
		accept_event()
