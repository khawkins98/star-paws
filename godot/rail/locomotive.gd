extends Node3D
## A clockwork engine. Right is the forward axle direction for the local train model.
const Batch := preload("res://flight/batch.gd")
const GOLD := 0xffb52c
const TEAL := 0x008998
const JADE := 0x12d6cc
const IRON := 0x232655
const RED := 0xdd2943
const BRONZE := 0x9e4512
const LEMON := 0xffffac
const V := Vector3.ZERO
const Y := Vector3.UP
const AXLE := Vector3(PI * 0.5, 0, 0)
const BOILER := Vector3(0, 0, PI * 0.5)
const FRONT := Vector3(0, PI * 0.5, 0)

var cab: MeshInstance3D
var wheels: Array[Node3D] = []
var steam: Array[MeshInstance3D] = []
var chimney: Node3D
var freight := false
var phase := 0.
var paused := true
var quiet := false
var colour := TEAL
var lamp: Node3D


func build(car: bool, dark: bool, enamel := TEAL) -> void:
	freight = car
	colour = enamel
	var m := Batch.material(0xfaf2ea, .15 if dark else .0, 0, true)
	var b := Batch.new()
	var shadow := Batch.new()
	shadow.orb(0x283255, Vector3(0, -.038, 0), Vector3(.445, .025, .269))
	Batch.put(self, shadow.mesh(m))
	b.box(IRON, Vector3(0, .134, 0), Vector3(.86, .111, .464), V, 0, .03)
	b.box(RED, Vector3(0, .209, 0), Vector3(.89, .072, .525), V, 0, .021)
	b.box(GOLD, Vector3(0, .232, 0), Vector3(.90, .024, .529), V, .13)
	for side in [-1, 1]:
		b.bar(IRON, Vector3(.32 * side, .143, 0), Vector3(.485 * side, .143, 0), .036)
		b.tube(GOLD, Vector3(.47 * side, .139, 0), .052, .052, .037, BOILER)
	if car:
		_wagon(b)
	else:
		_engine(b)
	cab = Batch.put(self, b.mesh(m))
	var wheel := Batch.new()
	wheel.tube(IRON, V, .122, .122, .052, AXLE, 0, 20, true)
	for s in [-1, 1]:
		wheel.tube(RED, Vector3(0, 0, .028 * s), .096, .096, .014, AXLE, 0, 16)
		for j in 3:
			wheel.box(GOLD, Vector3(0, 0, .037 * s), Vector3(.156, .019, .012), Vector3(0, 0, j * PI / 3))
		wheel.tube(LEMON, Vector3(0, 0, .039 * s), .034, .034, .024, AXLE)
	var mesh := wheel.mesh(m)
	for x in [-.27, 0., .27]:
		if is_zero_approx(x) and car:
			continue
		for side in [-1, 1]:
			wheels.append(Batch.put(self, mesh, Vector3(x, .122, .222 * side)))
	if not car:
		var puff := Batch.new(1)
		puff.orb(0xfffafa, V, Vector3.ONE, V, .61)
		var vapor := puff.mesh(m)
		for i in 6:
			steam.append(Batch.put(self, vapor))
	reset_physics_interpolation()


func _engine(b: Batch) -> void:
	# Round-sided boiler and brass bands.
	b.tube(colour, Vector3(.121, .419, 0), .205, .205, .548, BOILER, .06, 20, true)
	for x in [-.064, .212, .375]:
		b.tube(GOLD, Vector3(x, .419, 0), .215, .215, .039, BOILER, .08, 18, true)
	b.tube(IRON, Vector3(.414, .419, 0), .173, .173, .055, BOILER, 0, 20, true)
	b.ring(GOLD, Vector3(.445, .419, 0), .135, .018, FRONT)
	b.orb(LEMON, Vector3(.45, .419, 0), Vector3(.052, .098, .098), V, .95)
	for z in [-.15, .15]:
		b.tube(IRON, Vector3(.46, .20, z), .045, .045, .089, BOILER)
	b.tube(IRON, Vector3(.28, .679, 0), .065, .104, .235, V, 0, 16, true)
	b.tube(GOLD, Vector3(.28, .794, 0), .126, .126, .055, V, .13, 16, true)
	b.tube(IRON, Vector3(.28, .825, 0), .085, .085, .014, V, 0, 16)
	b.tube(GOLD, Vector3(.052, .611, 0), .068, .068, .084)
	b.orb(GOLD, Vector3(.052, .66, 0), Vector3(.073, .071, .073))
	b.box(colour, Vector3(-.25, .354, 0), Vector3(.346, .28, .466), V, .03, .044)
	for s in [-1, 1]:
		b.box(GOLD, Vector3(-.25, .327, .235 * s), Vector3(.27, .076, .018), V, .05)
		for x in [-.404, -.09]:
			b.bar(GOLD, Vector3(x, .443, .20 * s), Vector3(x, .724, .20 * s), .025)
	b.box(RED, Vector3(-.275, .751, 0), Vector3(.416, .065, .531), V, .05, .024)
	b.box(GOLD, Vector3(-.275, .718, 0), Vector3(.439, .021, .546), V, .04)
	# Two horns and lavender wings on Flick's little head, in the cab.
	for side in [-1, 1]:
		var dragon := Vector3(-.228, .579, .229 * side)
		b.orb(0xad59fa, dragon, Vector3(.111, .11, .094))
		b.orb(0xffb9ed, dragon + Vector3(.067, -.037, .04 * side), Vector3(.084, .051, .056))
		b.orb(IRON, dragon + Vector3(.043, .027, .077 * side), Vector3(.028, .039, .023))
		b.orb(0xffffff, dragon + Vector3(.05, .037, .094 * side), Vector3.ONE * .01, V, .75)
		b.tube(GOLD, dragon + Vector3(-.069, .074, .044 * side), .034, .002, .138, Vector3(0, 0, .67))


func _wagon(b: Batch) -> void:
	b.box(colour, Vector3(0, .322, 0), Vector3(.806, .199, .465), V, .05, .054)
	b.box(GOLD, Vector3(0, .421, 0), Vector3(.856, .045, .507), V, .09, .014)
	for i in 2:
		var x := -.188 if i == 0 else .188
		var center := Vector3(x, .524, 0)
		b.box(0xff548d if i == 0 else 0x5c71ff, center, Vector3.ONE * .295, V, 0, .032)
		b.box(LEMON, center, Vector3(.045, .296, .298), V, .18)
		b.box(GOLD, center, Vector3(.297, .298, .05))
		for s in [-1, 1]:
			b.ring(GOLD, center + Vector3(.048 * s, .203, 0), .049, .011, V, .04, 10, 4)


func animate(t: float, distance: float, speed: float, lean: float, still: bool) -> void:
	var turn := -distance / .122
	for wheel in wheels:
		wheel.rotation.z = turn
	cab.position.y = .008 * sin(distance * 9.0) if not still else .0
	cab.rotation.x = lean if not still else .0
	for i in steam.size():
		var particle := steam[i]
		var f := fposmod(t * 1.03 - float(i) / steam.size(), 1.)
		particle.visible = not still
		if still:
			continue
		particle.position = Vector3(.28 - f * (.12 + speed * .23), .84 + f * .79, sin(i + t * 2.) * f * .102)
		particle.scale = Vector3.ONE * (.001 + (.05 + .087 * f) * (1. - smoothstep(.72, 1., f)))
