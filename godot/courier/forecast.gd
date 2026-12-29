extends Control

## An optional prediction while the crane holds a weight. Every choice
## performs the same physical move. The learner can just tap the pan too.
signal test(side: int)
const UI := preload("res://ui/kit.gd")
const OPTIONS := ["Level", "Left pan", "Right pan"]
const RESULTS := ["Both pans are level.", "The left pan is lower.", "The right pan is lower."]
var prompt: Label
var buttons: Array[Button] = []


func build() -> void:
	prompt = UI.label(self, Rect2(0, 0, 391, 46), "", 28, Color.WHITE, UI.TITLE)
	UI.label(self, Rect2(0, 43, 391, 38), "Test your idea or tap the right pan.", 23, UI.MINT, UI.BOLD)
	for i in 3:
		var side: int = [1, 0, 2][i]
		var button := UI.button(
			self,
			Rect2(399 + 218 * i, 5, 199, 66),
			OPTIONS[side],
			test.emit.bind(side),
			"Equal" if side == 0 else "ArrowDown",
			["blue", "mint", "violet"][i],
			27
		)
		buttons.append(button)


func offer(mass: String, pan: Control, dock: Control) -> void:
	prompt.text = "Add %s. Which pan ends lower?" % mass
	pan.focus_neighbor_bottom = pan.get_path_to(buttons[1])
	for i in buttons.size():
		var button := buttons[i]
		button.accessibility_name = prompt.text + " " + OPTIONS[[1, 0, 2][i]]
		button.focus_neighbor_top = button.get_path_to(pan)
		button.focus_neighbor_bottom = button.get_path_to(dock)


static func report(guess: int, totals: Vector2i) -> String:
	var actual := 0 if totals.x == totals.y else 1 if totals.x > totals.y else 2
	if guess == actual:
		return "You called it! " + RESULTS[actual]
	return "You tried “%s”. %s" % [OPTIONS[guess], RESULTS[actual]]
