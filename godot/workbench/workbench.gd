extends Control
## Free-play maths tools. No connection to mission answers or scoring.

signal sound(event: String)

const Instrument = preload("res://workbench/instrument.gd")
const TOOLS := {
	"blocks": preload("res://workbench/blocks.gd"),
	"coins": preload("res://workbench/coins.gd"),
	"clock": preload("res://workbench/clock.gd"),
	"fractions": preload("res://workbench/fractions.gd"),
	"groups": preload("res://workbench/groups.gd"),
	"line": preload("res://workbench/line.gd")
}

var current: Instrument


func configure(tool: String, reduced: bool) -> void:
	custom_minimum_size = Vector2(1400, 528)
	size = custom_minimum_size
	clip_contents = true
	if current:
		remove_child(current)
		current.queue_free()
	current = TOOLS.get(tool, TOOLS.blocks).new()
	current.size = size
	current.reduced = reduced
	current.sound.connect(sound.emit)
	add_child(current)


func focus_first() -> void:
	if current:
		current.focus_first()


## Keep free play's starter examples separate from the child's own working.
## Start with the quantities from the illustration or an empty work surface.
func for_question(tool: String, diagram: Dictionary) -> void:
	var model := current.fresh()
	var kind: String = diagram.get("kind", "")
	if tool == "clock" and kind == "clock":
		model.time = int(diagram.hour) * 60 + int(diagram.minute)
		model.mark = model.time
	elif tool == "fractions" and kind == "fraction":
		model.rows[0] = []
		for i in int(diagram.total):
			model.rows[0].append(i < int(diagram.lit))
	elif tool == "groups" and kind in ["groups", "pods"]:
		model.mats = []
		var building: bool = diagram.get("mode") in ["pack", "build"]
		for i in 1 if building else int(diagram.count):
			model.mats.append(int(diagram.each) - int(i == diagram.get("fault", -1)))
	elif tool == "line" and kind in ["groups", "pods"]:
		model.unit = int(diagram.each)
	current.restore({"state": model})
