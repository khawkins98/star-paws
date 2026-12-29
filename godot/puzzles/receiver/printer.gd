extends "res://puzzles/receiver/paint.gd"

## Paper advances for any piece and rewinds for any undo. The machine is
## blind to order and to the player's actual words.
var count := 0
var position_on_roll := 0.0
var _from := 0.0


func feed(pieces: int) -> void:
	if pieces == count:
		return
	count = pieces
	_from = position_on_roll
	play(.26)


func _process(delta: float) -> void:
	super(delta)
	position_on_roll = lerpf(_from, count, smoothstep(0.0, .76, beat))


func tap() -> void:
	_from = position_on_roll
	super()


func _draw() -> void:
	var enamel := Color("09a6b0") if id < 108 else Color("8f58d0") if id < 135 else Color("d16830")
	var light := enamel.lightened(.42)
	oval(Vector2(152, 121), 130, 12, Color(INK, .7))
	# Roller and carriage.
	box(Rect2(36, 38, 232, 34), 13, INK)
	box(Rect2(39, 42, 226, 16), 7, NIGHT)
	for x in [36, 268]:
		box(Rect2(x - 9, 39, 18, 29), 6, INK)
		box(Rect2(x - 6, 42, 12, 22), 4, SKY)
		line(Vector2(x, 46), Vector2(x, 53), MILK, 4)
	var paper := 29 - position_on_roll * 3.4
	box(Rect2(78, paper, 148, 65), 5, INK)
	box(Rect2(81, paper + 3, 142, 58), 4, MILK)
	box(Rect2(81, paper + 6, 10, 57), 3, SHELL)
	glint(Vector2(103, paper + 16), 10, BRASS)
	line(Vector2(120, paper + 13), Vector2(203, paper + 13), NIGHT, 5)
	line(Vector2(120, paper + 21), Vector2(188, paper + 21), Color("8798ce"), 4)
	for i in count:
		var step := 112.0 / count
		var x := 100 + i * step
		line(Vector2(x, paper + 29), Vector2(x + minf(18, step - 7), paper + 29), BLUE, 5)
	box(Rect2(50, 53, 204, 62), 16, INK)
	box(Rect2(54, 56, 196, 54), 12, light)
	box(Rect2(54, 61, 196, 49), 12, enamel)
	# Lever, sliding ribbon and shuttle.
	line(Vector2(58, 74), Vector2(246, 74), NIGHT, 10)
	line(Vector2(58, 72), Vector2(246, 72), MILK, 4)
	var pen := Vector2(90.0 + fposmod(18 * position_on_roll + lift * 80, 125), 66 - pulse * 7)
	box(Rect2(pen.x - 12, pen.y - 10, 24, 26), 7, INK)
	box(Rect2(pen.x - 9, pen.y - 8, 18, 16), 5, CHERRY)
	line(pen + Vector2(-5, -4), pen + Vector2(2, -4), MILK, 3)
	var handle := Vector2(22, 21 + lift * 12)
	line(Vector2(64, 68), handle, INK, 10)
	line(Vector2(64, 68), handle, SKY, 5)
	dot(handle, 12, INK)
	dot(handle, 9, BRASS)
	dot(handle - Vector2(1, 2), 8, YELLOW)
	dot(handle - Vector2(3, 4), 2, MILK)
	# Keys are unlabelled. The child's actual text lives in the answer row.
	box(Rect2(36, 82, 232, 41), 14, INK)
	box(Rect2(40, 84, 224, 33), 11, enamel)
	box(Rect2(50, 87, 204, 23), 9, INK)
	for j in 9:
		var y := 93.0 + (pulse * 4 if j == (count + int(alternate)) % 9 else .0)
		var x := 64 + j * 22
		box(Rect2(x - 8, 94, 16, 14), 4, SKY)
		box(Rect2(x - 8, y - 4, 16, 14), 5, YELLOW if j == 4 else MILK)
	box(Rect2(113, 111, 78, 10), 4, INK)
	box(Rect2(116, 109, 72, 8), 4, YELLOW)
