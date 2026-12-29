extends Node3D

## A little courier from the sea above the clouds. The body pitches with
## each stroke, the tail follows with a delay, the fins roll independently.
const Kit := preload("res://world/kit.gd")
const Assembly := preload("res://world/assembly.gd")
const OCEAN := Color("218df5")
const DIVE := Color("2955bc")
const FIN := Color("4372ec")
const MILK := Color("e6ffff")
const AQUA := Color("53f3ef")
const PATCH := Color("ff7782")
const LETTER := Color("fff7dd")
const MAIL := Color("ff493e")
const BELT := Color("8b305e")
const DARK := Color("101739")
const SUN := Color("ffbf30")
const Z := Vector3.ZERO
const Y := Vector3.UP
var dolphin: Node3D
var tail: Node3D
var fluke: Node3D
var eyes: Array[Node3D] = []
var fins: Array[Node3D] = []
var drop: Node3D
var bag: Node3D
var wave := 0.
var passengers: Node3D


func build() -> void:
	var k := Assembly.new()
	dolphin = k.node(self)
	k.orb(Vector3(-.32, 0, 0), Vector3(1.34, .995, .912), OCEAN, Z, .082, 21)
	k.orb(Vector3(-.418, -.315, 0), Vector3(1.235, .741, .854), MILK, Z, .122, 19)
	k.orb(Vector3(.419, .027, 0), Vector3(1.1, .787, .737), OCEAN, Z, .057, 16)
	k.orb(Vector3(.384, .79, 0), Vector3(.191, .401, .064), DIVE, Vector3(0, 0, -.7), .063, 10)
	for side: float in [-1., 1.]:
		k.orb(Vector3(-.36, -.095, .864 * side), Vector3(.171, .086, .049), PATCH, Z, .31, 12)
		for j in 3:
			var dot := Vector3(.039 + .239 * j, .469 - .052 * j, .737 - .072 * j)
			dot.z *= side
			k.ball(dot, .072 - .01 * j, AQUA, .75, 8)
		# A curved smile under each round eye. Draw along the belly seam.
		for i in 6:
			k.rod(_smile(i, side), _smile(i + 1, side), .023, DARK, -1., .41, 6)
		k.ball(_smile(6, side), .029, DARK, .5, 6)
	k.orb(Vector3(-.81, .779, .35), Vector3(.252, .052, .091), Color("8cf0fe"), Vector3(0, 0, .32), .58, 10)
	k.flush(dolphin)
	for side: float in [-1., 1.]:
		var eye := k.node(dolphin, Vector3(-.828, .032, .822 * side))
		eye.rotation.y = -.23 * side
		k.orb(Z, Vector3(.18, .22, .077), DARK, Z, .65, 16)
		k.orb(Vector3(0, -.026, .052 * side), Vector3(.134, .162, .043), Color("004887"), Z, .61, 12)
		k.orb(Vector3(0, .026, .072 * side), Vector3(.126, .133, .029), DARK, Z, .67, 12)
		k.ball(Vector3(-.054, .091, .101 * side), .059, Color.WHITE, 1., 9)
		k.ball(Vector3(.061, -.062, .103 * side), .025, Color.WHITE, 1., 7)
		k.flush(eye)
		eyes.append(eye)
		var fin := k.node(dolphin, Vector3(.035, -.333, .735 * side))
		k.orb(
			Vector3(.222, 0, .314 * side), Vector3(.298, .131, .611), FIN, Vector3(0, side * .579, 0), .09, 12
		)
		k.orb(
			Vector3(.214, -.068, .314 * side),
			Vector3(.277, .084, .584),
			AQUA,
			Vector3(0, side * .579, 0),
			.29,
			11
		)
		k.flush(fin)
		fins.append(fin)
	tail = k.node(dolphin, Vector3(1., .017, 0))
	k.orb(Vector3(.393, 0, 0), Vector3(.756, .448, .437), OCEAN, Vector3(0, 0, .044), .064, 13)
	k.orb(Vector3(.877, .111, 0), Vector3(.534, .255, .241), OCEAN, Vector3(0, 0, .354), .064, 13)
	k.flush(tail)
	fluke = k.node(tail, Vector3(1.227, .25, 0))
	for side: float in [-1., 1.]:
		var along := Vector3(.277, .028, side * .313)
		k.orb(along, Vector3(.281, .109, .657), FIN, Vector3(.16 * side, .836 * side, 0), .12)
		k.orb(along - Y * .043, Vector3(.26, .108, .62), AQUA, Vector3(.16 * side, .836 * side, 0), .32)
	k.flush(fluke)
	_bag(k)
	drop = k.node(dolphin, Vector3(-.43, .97, 0))
	for j in 5:
		var az := j * TAU / 5.
		var dir := Vector3(cos(az), 0, sin(az))
		var p := dir * .151 + Y * (.37 + .101 * sin(5. * az + .66 * j))
		var tip := dir * .447 + Y * .326
		k.rod(Z, p, .061, AQUA, .04, .48, 6)
		k.rod(p, tip, .042, Color("beffff"), .028, .62, 6)
		k.orb(tip - Y * .027, Vector3(.066, .115, .066), AQUA, Z, .51, 8)
	k.flush(drop)
	pose(0.)


func _smile(i: int, side: float) -> Vector3:
	var t := i / 6.
	var x := -1.61 + .56 * t
	var y := -.231 - sin(t * PI) * .091 + t * .035
	var z := sqrt(maxf(0., 1. - pow((x + .418) / 1.235, 2) - pow((y + .315) / .741, 2))) * .854
	return Vector3(x, y, side * (z + .021))


func _bag(k: Kit) -> void:
	bag = k.node(dolphin, Vector3(.794, .129, 0))
	bag.rotation.z = -.173
	k.ring(Vector3(-.105, 0, 0), .731, .064, BELT, Vector3(0, 0, PI * .5), 0., 30)
	for side: float in [-1., 1.]:
		var p := Vector3(.042, -.021, .739 * side)
		k.block(p + Vector3(.004, .246, 0), Vector3(.484, .347, .041), LETTER, Vector3(0, 0, .19), .16)
		k.block(
			p + Vector3(.034, .256, .024 * side), Vector3(.471, .281, .04), LETTER, Vector3(0, 0, -.217), .16
		)
		k.block(p, Vector3(.651, .47, .228), BELT)
		k.block(p + Vector3(0, .025, .023 * side), Vector3(.635, .442, .238), MAIL, Z, .24)
		k.block(p + Vector3(0, .112, .053 * side), Vector3(.681, .244, .222), Color("ff6438"), Z, .22)
		k.block(p + Vector3(0, .025, .182 * side), Vector3(.328, .217, .022), LETTER, Z, .7)
		for x: float in [-1., 1.]:
			k.rod(
				p + Vector3(.141 * x, .101, .207 * side),
				p + Vector3(0, -.009, .207 * side),
				.016,
				MAIL,
				-1.,
				.56,
				4
			)
	k.flush(bag)


func greet() -> void:
	wave = 2.4


func letter(number: int, reply: int) -> void:
	var tide := number == 9 and reply >= 0
	if tide and not passengers:
		passengers = preload("res://sky/stowaways.gd").new()
		dolphin.add_child(passengers)
		passengers.build()
	if passengers:
		passengers.display(reply if tide else -1)
	bag.visible = not tide
	scale = Vector3.ONE * (.84 if tide else 1.)
	position = Vector3(.14, -.38, 0.) if tide else Z
	wave = 0.
	pose(0.)


func pose(time: float, delta := 0.) -> void:
	wave = maxf(0., wave - delta)
	var cheer := sin(PI * wave / 2.4)
	var phase := time * 2.15
	dolphin.rotation.z = -.039 * sin(phase + .8) - .12 * cheer
	dolphin.position.y = .103 * sin(phase) + .21 * cheer
	tail.rotation.z = .135 + .337 * sin(phase - .73)
	fluke.rotation.z = .41 * sin(phase - 1.42)
	drop.visible = cheer > .01 and bag.visible
	if passengers and not bag.visible:
		passengers.pose(time)
	drop.scale = Vector3.ONE * maxf(.001, cheer)
	for i in 2:
		var blink := 1. - .91 * smoothstep(.991, 1., sin(time * 1.14))
		eyes[i].scale.y = blink
		var fin_wave := .41 + .304 * sin(phase - .84 * i) - .72 * cheer * sin(time * 7.7)
		fins[i].rotation.x = (-1. if i == 0 else 1.) * fin_wave
	bag.rotation.z = -.173 + .041 * sin(phase - 1.01)


func cruise(at: Vector3, time: float, delta: float, side: float, reduced: bool, finale: bool) -> void:
	var drift := 1.33 * sin(time * .45)
	var end := Vector3(
		(8.1 + drift) * side + at.x * .62, 4.53 + .47 * sin(time * 1.11), at.z - 17.35 + sin(time * .47)
	)
	if finale:
		end.y += 14.
	position = end if delta == 0. or reduced else position.lerp(end, 1. - exp(-delta * 3.1))
	# Mirror the whole pose at once on the return route, including the tap area.
	basis = Basis(Y, side * (.07 + .23 * cos(time * .45))).scaled_local(Vector3(1.05 * side, 1.05, 1.05))
	pose(time, delta)


func near_tap(cam: Camera3D, tap: Vector2) -> bool:
	if cam.is_position_behind(position):
		return false
	var head := cam.unproject_position(to_global(Vector3(-.84, 0, 0)))
	var end := cam.unproject_position(to_global(Vector3(2., .14, 0)))
	var edge := cam.unproject_position(to_global(Vector3(-.84, 1.14, 0)))
	var spot := Geometry2D.get_closest_point_to_segment(tap, head, end)
	return (
		spot.distance_to(tap)
		< maxf(head.distance_to(edge), cam.get_viewport().get_visible_rect().size.y * .048)
	)
