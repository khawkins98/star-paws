extends Node3D
## A short walk inside the finished model. Every star is optional and
## reachable in any order. The player can replay without rebuilding.
const Plot = preload("res://haven/settlement.gd")
const District = preload("res://haven/district.gd")
const Kit = preload("res://world/kit.gd")
const Build = preload("res://haven/craft.gd")
const UI = preload("res://ui/kit.gd")
const U := Plot.SIDE
const Y := Vector3.UP
const Z := Vector3.ZERO
const F := Vector3.BACK
const X := Vector3.RIGHT
const FLAT := Vector3(1., 0., 1.)
const FINISH := {
	"walk": "Three pairs of lights show Bit the way!",
	"twins": "Both towers are 3 blocks tall. The flags line up!",
	"gate": "Pip fits! There’s room for Bit too.",
	"mirror": "Each butterfly has a twin across the path!",
	"steps": "One block higher each time. What a view!",
	"picnic": "4 groups of 3 lights make 12. Time for a picnic!"
}
const COLOURS := [Kit.ICE, Build.ROSE, Kit.LEMON, Color("b195ff")]

var key := ""
var spots: Array[Vector3] = []
var stars: Array[Node3D] = []
var prizes: Array[Node3D] = []
var finale: Node3D
var count := 0
var quiet := false


func stage(plot: Plot, k: Kit, on_foot: bool, still: bool) -> void:
	UI.clear(self)
	stars.clear()
	spots.clear()
	prizes.clear()
	count = 0
	key = ""
	quiet = still
	if not on_foot or not plot.current in FINISH or not plot.plan().missing(plot.cells).is_empty():
		return
	key = plot.current
	match key:
		"walk":
			for x in range(-3, 3):
				spots.append(Vector3(x * U, District.elevation("path"), 0))
		"twins":
			for x: int in [-2, 2]:
				spots.append(Vector3(x, 3, 0) * U)
		"gate":
			for z in range(1, -2, -1):
				spots.append(F * z * U)
		"mirror":
			for z in range(2, -3, -2):
				spots.append(Vector3(0, District.elevation("path"), z * U))
		"steps":
			for i in 4:
				spots.append(Vector3(i - 2, i + 1, 0) * U)
		"picnic":
			for cell: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i(-1, -1), Vector2i.UP]:
				spots.append(Vector3(cell.x, 0, cell.y) * U)
	for i in spots.size():
		var marker := k.node(self, spots[i] + Y * 1.18)
		_star(k)
		k.flush(marker)
		stars.append(marker)
		var prize := k.node(self)
		_decoration(k, i)
		k.flush(prize)
		prizes.append(prize)
		prize.hide()
	finale = k.node(self)
	if key in ["twins", "gate"]:
		_bunting(k)
		k.flush(finale)
	finale.hide()


func _star(k: Kit) -> void:
	for i in 5:
		var ray := Y.rotated(F, i * TAU / 5.)
		k.rod(ray * .135, ray * .628, .245, Color("ef7f16"), .043, .71, 8)
		k.rod(ray * .165 + F * .067, ray * .573 + F * .067, .209, Kit.LEMON, .038, .74, 8)
	k.orb(F * .093, Vector3(.354, .354, .24), Kit.LEMON, Z, .83)
	for dir: float in [-1., 1.]:
		k.orb(X * dir * .124 + F * .334, Vector3(.044, .079, .032), Kit.DARK, Z, .85, 10)
		k.ball(X * dir * .211 + F * .279 - Y * .063, .041, Build.ROSE, .84, 9)
		k.rod(Vector3(0, -.112, .331), Vector3(.061 * dir, -.077, .331), .024, Kit.DARK)


func _decoration(k: Kit, i: int) -> void:
	var p := spots[i] + Y * .068
	var colour: Color = COLOURS[i % COLOURS.size()]
	if key == "walk":
		colour = Kit.ICE if i % 2 else Kit.LEMON
	k.ring(p, .73, .064, colour, Z, .965, 18)
	k.ring(p + Y * .026, .57, .034, Kit.WHITE, Z, .9, 18)
	if key == "mirror":
		# Each discovered insect has a twin the same distance from the
		# path as the pair of plants it visits.
		for side: int in [-1, 1]:
			var x := side * (1 if i == 1 else 2)
			var at := Vector3(x * U, [3.39, 2.13, 3.94][i], p.z)
			k.orb(at, Vector3(.086, .34, .116), Kit.DARK)
			for n: int in [-1, 1]:
				var s := float(n)
				var wing := at + X * .309 * s
				k.orb(wing + Y * .14, Vector3(.31, .383, .113), colour, F * -.7 * s, .57)
				k.orb(wing - Y * .24, Vector3(.225, .228, .089), Build.ROSE, F * .41 * s, .57)
				k.rod(at + Y * .26, at + X * .139 * s + Y * .506, .023, Kit.DARK)
				k.ball(wing + Y * .21 + F * .115, .085, Kit.WHITE, .95, 10)
	elif key == "picnic":
		# Four groups each own one corner and its two neighbours.
		var cell := Plot.column(p)
		var east := 1 if cell.x == 0 else -1
		var south := 1 if cell.z == 0 else -1
		for delta: Vector3i in [Vector3i(east, 0, 0), Vector3i(0, 0, south), Vector3i(east, 0, south)]:
			var lamp := Plot.point(cell + delta) + Y * U
			k.ring(lamp, .739, .059, colour, Z, .976, 18)
			for j in 6:
				k.ball(lamp + (X * .84).rotated(Y, j * TAU / 6.), .071, Kit.LEMON, .98, 8)
	elif key in ["steps", "twins"]:
		for side: int in [-1, 1]:
			var foot := p + X * side * .826 - F * .842
			k.rod(foot, foot + Y * .86, .042, Kit.WHITE)
			k.ball(foot + Y * .96, .171, colour, .87, 10)


func _bunting(k: Kit) -> void:
	var half := (2.31 if key == "twins" else 1.29) * U
	var y := 3. * U
	var count_flags := 9 if key == "twins" else 5
	var top := Y * (y + 1.68) - F * .79
	for side: int in [-1, 1]:
		var apex := top + X * half * side
		k.rod(apex - Y * 1.68, apex, .056, Build.WOOD)
		k.ball(apex, .165, Kit.HONEY, .79)
	k.rod(top - X * half, top + X * half, .04, Kit.WHITE)
	for j in count_flags:
		var at := top + X * half * (2. * (j + .5) / count_flags - 1.)
		k.rod(at, at - Y * .686, .456, COLOURS[j % 3], .02, .75, 4)


func animate(t: float, camera: Camera3D) -> void:
	for i in stars.size():
		var star := stars[i]
		var wave := 0. if quiet else sin(t * 3. + .73 * i)
		star.rotation = camera.rotation + F * (.157 * wave)
		star.position.y = spots[i].y + 1.18 + .115 * wave


func landmarks(start: Vector3) -> Array[Vector3]:
	var points: Array[Vector3] = []
	if spots.is_empty():
		return points
	points.append(start)
	for spot in spots:
		points.append(spot)
		points.append(spot + Y * 2.26)
	match key:
		"gate":
			for side: int in [-1, 1]:
				points.append(Vector3(side * 3.32, 9.18, -.79))
		"mirror", "picnic":
			var high := 4.57 if key == "mirror" else 3.42
			var edge := 2 if key == "mirror" else 1
			for x: int in [-2, edge]:
				for z: int in [-2, edge]:
					points.append(Vector3(x * U, high, z * U))
					points.append(Vector3(x * U, 0, z * U))
	return points


func pick(point: Vector2, camera: Camera3D) -> int:
	var radius := 63.
	var result := -1
	for i in stars.size():
		if not stars[i].visible or camera.is_position_behind(stars[i].position):
			continue
		var distance := camera.unproject_position(stars[i].position).distance_to(point)
		if distance < radius:
			radius = distance
			result = i
	return result


func collect(p: Vector3) -> bool:
	for i in stars.size():
		if not stars[i].visible or p.y < spots[i].y - .26:
			continue
		if ((p - spots[i]) * FLAT).length_squared() > .949:
			continue
		stars[i].hide()
		prizes[i].show()
		count += 1
		finale.visible = finished()
		return true
	return false


func finished() -> bool:
	return count > 0 and count == spots.size()


func next_index() -> int:
	for i in stars.size():
		if stars[i].visible:
			return i
	return -1


func message() -> String:
	if key.is_empty():
		return ""
	if finished():
		return FINISH[key]
	if key == "picnic" and count > 0:
		return (
			"%d stars give us %d rings." % [count, 3 * count] if count > 1 else "One star gives us 3 rings."
		)
	return "Tap a star. Guide me takes Pip to the next one."
