extends Control
## A small die-cast medal with fabric ribbons. Empty outlines make progress
## visible without hiding the six things the player can earn.
var earned := false
var tint := Color.WHITE


func _draw() -> void:
	var c := Vector2(size.x * .5, 46)
	var rim := Color("ffcd45") if earned else Color("4766aa")
	var high := Color("fff7b2") if earned else Color("7190cd")
	var edge := Color("9b552c") if earned else Color("263f82")
	for x: float in [-1., 1.]:
		var points := PackedVector2Array()
		for q in [Vector2(1, 23), Vector2(24, 22), Vector2(39, 51), Vector2(23, 47), Vector2(16, 60)]:
			points.append(c + Vector2(x * q.x, q.y))
		draw_colored_polygon(points, tint if earned else Color("344b87"))
		draw_line(c + Vector2(18 * x, 27), c + Vector2(28 * x, 49), edge, 2., true)
	draw_circle(c + Vector2.DOWN * 3., 43., Color("051130"), true, -1., true)
	draw_circle(c, 43., edge, true, -1., true)
	draw_circle(c - Vector2.DOWN * 2., 41., rim, true, -1., true)
	draw_arc(c - Vector2.DOWN * 2., 39., -3., -.36, 40, high, 3., true)
	draw_circle(c - Vector2.DOWN * 2., 34., edge, true, -1., true)
	var middle := tint if earned else Color("1d3265")
	draw_circle(c - Vector2.DOWN * 2., 31., middle, true, -1., true)
	if earned:
		for i in 12:
			var spot := c - Vector2.DOWN * 2. + Vector2.from_angle(i * TAU / 12.) * 37.
			draw_circle(spot, 1.52, high, true, -1., true)
