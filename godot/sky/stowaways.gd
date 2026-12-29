extends Node3D
## The two surprises at Tidepool Wharf. Both follow Mallow's pose in the
## letter portrait. The hook and its stowaway can swing independently.
const Kit := preload("res://world/assembly.gd")
const WHITE := Color("fbffff")
const BEAK := Color("ffac1c")
const ORANGE := Color("ec541c")
const CORAL := Color("ff5750")
const ICE := Color("7aaff7")
const CHEEK := Color("ff8692")
const INK := Color("101854")
const Z := Vector3.ZERO
var bird: Node3D
var hook: Node3D
var claws: Array[Node3D] = []
var choice := -1


func build() -> void:
	var k := Kit.new()
	bird = k.node(self, Vector3(-.44, 1.128, .33))
	hook = k.node(self, Vector3(1.37, 1.39, .38))
	_satchel(k, bird)
	_satchel(k, hook)
	_gull(k)
	_crab(k)
	display(-1)


func _satchel(k: Kit, host: Node3D) -> void:
	k.block(Z, Vector3(.906, .574, .659), Color("8a251f"))
	k.block(Vector3(0, .044, .026), Vector3(.89, .525, .693), Color("fd393a"), Z, .19)
	k.block(Vector3(0, .161, .044), Vector3(.94, .238, .705), Color("ff6931"), Z, .32)
	k.block(Vector3(0, .022, .417), Vector3(.48, .327, .047), WHITE, Z, .72)
	for side: int in [-1, 1]:
		k.rod(Vector3(side * .22, .16, .46), Vector3(0, -.016, .46), .018, ORANGE, -1, .46, 6)
		k.ball(Vector3(.362 * side, .17, .399), .032, BEAK, .56)
	k.ball(Vector3(0, -.016, .46), .044, BEAK, .44)
	k.flush(host)


func _gull(k: Kit) -> void:
	var body := k.node(bird, Vector3(.06, .537, 0))
	for side: int in [-1, 1]:
		k.orb(Vector3(.06 * side, -.225, .117 * side), Vector3(.123, .057, .085), BEAK, Z, .36)
	k.orb(Z, Vector3(.406, .254, .293), WHITE, Z, .25, 16)
	k.orb(Vector3(.382, .073, 0), Vector3(.212, .063, .133), ICE, Vector3(0, 0, .39), .28)
	k.orb(Vector3(-.206, .217, .037), Vector3(.266, .287, .253), WHITE, Z, .18, 16)
	k.orb(Vector3(-.448, .185, .126), Vector3(.189, .083, .109), ORANGE, Z, .4)
	k.orb(Vector3(-.464, .22, .124), Vector3(.197, .065, .128), BEAK, Z, .6)
	k.orb(Vector3(.083, .012, .247), Vector3(.246, .149, .079), ICE, Vector3(0, 0, .23), .27)
	k.orb(Vector3(.137, .103, .286), Vector3(.204, .056, .051), Color("bde2fe"), Vector3(0, 0, .28), .53)
	k.ball(Vector3(-.28, .271, .274), .054, INK, .72)
	k.ball(Vector3(-.288, .291, .317), .015, WHITE, .98)
	k.orb(Vector3(-.176, .176, .292), Vector3(.058, .034, .022), CHEEK, Z, .5)
	k.flush(body)


func _crab(k: Kit) -> void:
	var body := k.node(hook, Vector3(0, .419, 0))
	var last := Vector3(.44, .8, -.25)
	k.rod(Vector3(.44, .8, -.25), Vector3(.44, 2.1, -.25), .046, BEAK, -1, .33)
	for i in range(1, 11):
		var p := Vector3(.04, .8, -.25) + Vector3(.4, 0, 0).rotated(Vector3.BACK, -PI * i / 10.)
		k.rod(last, p, .045, BEAK, -1., .29)
		last = p
	k.ball(last, .07, BEAK, .47)
	for s: float in [-1., 1.]:
		k.rod(Vector3(.04, .44, -.23), Vector3(s * .43, -.246, -.15), .041, Color("ae2532"), -1., .32)
	k.orb(Z, Vector3(.413, .237, .251), CORAL, Z, .27, 14)
	for side: int in [-1, 1]:
		k.ball(Vector3(.167 * side, .193, .085), .129, WHITE, .39)
		k.ball(Vector3(.167 * side, .189, .184), .073, INK, .67)
		k.ball(Vector3(.167 * side - .017, .221, .245), .023, WHITE, .87)
		k.ball(Vector3(.243 * side, .044, .197), .052, CHEEK, .56)
		for j in 3:
			var start := Vector3(.393 * side, -.096 - .093 * j, 0)
			var tip := start + Vector3(.18 * side, -.023 - .041 * j, 0)
			k.rod(start, tip, .037, CORAL, -1, .28)
			k.ball(tip, .041, CORAL, .34)
		k.rod(Vector3(.058 * side, .089, .242), Vector3(0, .037, .26), .018, INK, -1, .46)
	k.flush(body)
	for side: int in [-1, 1]:
		var arm := k.node(body, Vector3(side * .316, 0, 0))
		k.rod(Z, Vector3(side * .244, .17, 0), .044, CORAL, -1, .31)
		k.ball(Vector3(side * .234, .159, 0), .124, CORAL, .36)
		for s: int in [-1, 1]:
			k.orb(
				Vector3(side * .234 + s * .092, .255, 0),
				Vector3(.062, .139, .08),
				CORAL,
				Vector3(0, 0, -s * .44),
				.34
			)
		k.flush(arm)
		claws.append(arm)


func display(which: int) -> void:
	choice = which
	bird.visible = which == 1
	hook.visible = which == 0
	if which >= 0:
		pose(0.)


func pose(time: float) -> void:
	if choice == 1:
		bird.rotation.z = .11 + .089 * sin(3.9 * time)
		bird.rotation.y = -.25 + .107 * sin(1.83 * time)
	elif choice == 0:
		hook.rotation.z = .051 * sin(2.4 * time)
		for i in 2:
			claws[i].rotation.z = .48 * sin(time * 6. + 1.86 * i)
