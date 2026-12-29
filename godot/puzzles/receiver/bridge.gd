extends "res://puzzles/receiver/paint.gd"


## The leaves stay raised until the bridge command at 110.
## The later sign at 114 sits beside the restored crossing.
func _tower(side: int) -> void:
	var hinge := Vector2(152 + side * 71, 143)
	draw_set_transform(hinge, 0, Vector2(-side, 1))
	poly([-67, 0, 0, 0, -13, 36, -50, 64, -68, 37], NIGHT)
	poly([-62, 0, -14, 0, -28, 36, -56, 46], Color("523872"))
	box(Rect2(-69, -8, 73, 18), 7, INK)
	box(Rect2(-67, -10, 69, 13), 5, Color("3bc793"))
	# Stone post with a brass pulley.
	var post := Vector2(-32, -73)
	box(Rect2(-52, -79, 40, 67), 6, INK)
	box(Rect2(-46, -77, 28, 67), 6, SKY)
	box(Rect2(-35, -77, 17, 67), 6, BLUE)
	for y in [-54, -36, -18]:
		line(Vector2(-46, y), Vector2(-18, y), NIGHT, 3)
	var angle := 0.0 if id == 114 else .74 + .19 * lift
	var rope := Vector2.RIGHT.rotated(-angle) * 66
	line(rope, post, INK, 7)
	# Copper cables are distinct from the frog's cord in the passage.
	line(rope, post, Color("f79157"), 3)
	dot(post, 23, INK)
	dot(post, 19, BRASS)
	dot(post, 15, YELLOW)
	dot(post, 10, NIGHT)
	var arm := Vector2.UP.rotated(lift * PI * .72) * 12
	line(post - arm, post + arm, MILK, 4)
	dot(post, 4, INK)
	# Wooden leaf and hinge.
	draw_set_transform(hinge, side * angle, Vector2(-side, 1))
	box(Rect2(-6, -14, 77, 22), 4, INK)
	box(Rect2(0, -10, 68, 14), 3, Color("a94922"))
	for i in 4:
		box(Rect2(i * 17, -10, 15, 8), 2, Color("fa9d4b"))
	dot(ZERO, 14, INK)
	dot(ZERO, 11, BRASS)
	bolt(ZERO, 8)
	draw_set_transform(ZERO)


func _draw() -> void:
	halo(CORE, 112, CYAN, .14)
	# Water flowing into the mist.
	draw_set_transform(CORE)
	poly(
		[-52, -85, -34, -48, -19, -44, -24, 67, -15, 93, 26, 93, 18, 53, 24, -48, 42, -53, 51, -85],
		Color("346bc3")
	)
	poly([-26, -50, 19, -50, 15, 54, 23, 88, -22, 88], Color("139fc0"))
	# The arch of leaves and water span the gap behind the bridge.
	for i in 9:
		var x := i * 25 - 100
		var point := Vector2(x, -76 - 9 * cos(i))
		var leaf := Color("158961") if i % 2 else Color("145675")
		dot(point, 23, leaf)
		dot(point + Vector2(-6, -6), 13, leaf.lightened(.23))
	for i in 4:
		var x := -18 + i * 9
		var y := 100 * fposmod(i * .32 + lift * .77, 1.) - 44.
		line(Vector2(x, y), Vector2(x, y + 21), CYAN, 4)
	for i in 7:
		dot(Vector2(-53 + i * 17, 78 + sin(i) * 6), 16, Color("88e3ff"))
		dot(Vector2(-53 + i * 17, 75 + sin(i) * 6), 9, MILK)
	_tower(-1)
	_tower(1)
