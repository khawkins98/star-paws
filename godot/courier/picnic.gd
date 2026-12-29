extends Node3D
## A small kitchen in orbit. The current job and its receipt determine
## everything on the shelf, including replays from a previous chapter.
const Galley := preload("res://courier/galley.gd")
const Scenery := preload("res://courier/scenery.gd")
const Models := preload("res://courier/models.gd")

var delivered := 0
var rolls: Array[Node3D] = []
var shadows: Array[Node3D] = []
var wings: Array[Node3D] = []
var oven: Node3D
var platter: Node3D
var fire: Node3D
var iron: Node3D
var mixer: Node3D
var dough: Node3D
var jars: Node3D
var teapot: Node3D
var steam: Node3D
var napkins: Node3D
var drops: Array[Node3D] = []
var toppings: Dictionary[int,Array] = {}


# Make each mesh only when its chapter is reached. The launch animation
# only changes transforms and visibility, including the first time.
func prepare(job: int) -> void:
	if job >= 7 and job <= 12 and not oven:
		_kitchen()
	if job >= 12 and not platter:
		_breakfast()
	_unpack(maxi(0, job - 1))


func _kitchen() -> void:
	oven = Galley.oven(self)
	fire = Galley.fire(oven)
	iron = Galley.baking_tray(oven)
	dough = Galley.dough(oven)
	mixer = Galley.mixer(oven)


func _breakfast() -> void:
	platter = Galley.platter(self)
	jars = Galley.jars(platter)
	teapot = Galley.teapot(platter)
	steam = Galley.steam(teapot)
	napkins = Galley.napkins(platter)
	for s: int in [-1, 1]:
		shadows.append(Galley.crumb_shadow(platter))
		wings.append(Galley.wing(platter, s))
	var bun := Models.bun(platter)
	rolls.append(bun)
	rolls.append(Galley.B.put(platter, bun.mesh))
	# Both rolls move independently, sharing the same icing meshes.
	_pair(13, Galley.sugar(bun))
	_pair(15, Galley.icing(bun))
	_pair(16, Galley.moons(bun))
	_pair(17, Galley.cream(bun))
	_pair(18, Galley.sprinkles(bun))
	var drop := Galley.berry(self)
	drops.append(drop)
	for i in 6:
		drops.append(Galley.B.put(self, drop.mesh))


func _pair(job: int, part: MeshInstance3D) -> void:
	toppings[job] = [part, Galley.B.put(rolls[1], part.mesh)]


func _unpack(count: int) -> void:
	delivered = count
	visible = count >= 7
	if not visible:
		return
	if oven:
		oven.visible = count < 12
		fire.visible = count >= 8
		iron.visible = count >= 9
		mixer.visible = count == 10
		dough.visible = count == 11
	if platter:
		platter.visible = count >= 12
		for wing in wings:
			wing.visible = count >= 19
		for gift: int in toppings:
			for topping: Node3D in toppings[gift]:
				topping.visible = count >= gift
		jars.visible = count >= 20
		teapot.visible = count >= 22
		steam.visible = count == 22
		napkins.visible = count >= 23
		for berry in drops:
			berry.visible = count == 14


func pose(count: int, t: float, close: float, launch: float, feast: bool, mouth: Vector3) -> void:
	if count != delivered:
		_unpack(count)
	if not visible:
		return
	var jump := sin(PI * smoothstep(.62, 1., launch))
	var bob := sin(t * 1.72)
	var x := 1286. - (2. if count >= 19 else 19.) * close
	var y := 174. + 60. * close + (2. + 5. * close) * bob
	position = Scenery.point(Vector2(x, y), -3.54)
	rotation.y = .071 * sin(t * 1.13)
	rotation.z = .028 * bob
	scale = Vector3.ONE * (.67 + (.347 if count >= 19 else .435) * close + .033 * jump)
	if count < 12:
		var appear := smoothstep(.62, .95, launch) if launch >= .62 else 1.
		if count == 7:
			scale *= maxf(.001, appear)
		iron.position.z = (-.56 * (1. - appear)) if count == 9 else 0.
		fire.position.y = .032 * sin(7. * t)
		mixer.rotation.y = 5. * t
		if count == 10:
			mixer.scale = Vector3.ONE * maxf(.001, appear)
		dough.scale.y = maxf(.01, appear + .067 * sin(3. * t))
		return
	if count == 14:
		_berries(t)
	if count == 22:
		teapot.rotation.z = .078 * sin(7. * t)
		var puff := fposmod(t * .92 + .43, 1.)
		steam.position = Vector3(.419 - .361 * puff, .52 + .27 * puff, -.21)
		steam.scale = Vector3.ONE * maxf(.001, sin(PI * puff))
	else:
		teapot.rotation.z = 0.
	for i in 2:
		var side := 2 * i - 1
		wings[i].rotation.z = side * (.411 * sin(t * 4.85) - .89 * jump * float(count == 19))
		# Hover while the crew readies the lift. The two rolls settle on
		# their napkins once both kitchen parcels have arrived.
		var flight := count >= 19
		var waiting := count in [19, 20]
		var up := (.275 + .028 * sin(3. * t + side)) if waiting else 0.
		if count == 21:
			up += .275 * (1. - smoothstep(.62, .95, launch)) - .063 * jump if launch >= .62 else 0.
		var size := .736 if flight else 1.
		var bread := rolls[i]
		var start := Vector3((.863 if flight else .698) * side, -.355 + .34 * size + up, .129)
		var bite := 0.
		if feast:
			var begin := .405 + .125 * i
			bite = 1. if launch < 0. and count == 24 else smoothstep(begin, begin + .363, launch)
		shadows[i].visible = bite < .25
		shadows[i].position = Vector3(start.x, -.334, start.z)
		shadows[i].scale = Vector3.ONE * size * (.83 if waiting else 1.)
		bread.visible = bite < .998
		if not bread.visible:
			continue
		var arc := sin(PI * bite)
		bread.position = start.lerp(to_local(mouth), bite) + Vector3(0, -.432, 1.91) * arc
		bread.scale = Vector3.ONE * maxf(.005, size * (1. + .164 * jump) * (1. - pow(bite, 3)))
		bread.rotation.z = .574 * arc * side


func _berries(t: float) -> void:
	# Berries arc away from the rolls and pop beside Nori's tail.
	for i in drops.size():
		var u := fposmod(t * .58 + i / float(drops.size()), 1.)
		drops[i].position = Vector3(-.57 - 1.719 * u, .252 + .249 * sin(PI * u) - .877 * u * u, .692)
		drops[i].scale = Vector3.ONE * maxf(.005, 1.24 * sin(PI * u))
