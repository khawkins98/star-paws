extends Node3D
## A star marks each stop the builder has reached. The conductor collects
## them in route order, on the same curve as the engine and carriage.
const Batch := preload("res://flight/batch.gd")
const Valley := preload("res://rail/valley.gd")
const Route := preload("res://rail/route.gd")
const IVORY := 0xfffcf5
const INK := 0x251438
const PALETTE := [0xffc324, 0xff678a, 0x2bf7dc]
const Y := Vector3.UP
const Z := Vector3.ZERO
const DWELL := 1.48
var stars: Array[Node3D] = []
var homes: Array[Vector3] = []
var marks: Array[float] = []
var seated := 0
var hop := 0.
var gentle := false
var camera: Camera3D
var wagon: Node3D


func setup(plan: Route, eye: Camera3D, car: Node3D, quiet: bool) -> void:
	gentle = quiet
	camera = eye
	wagon = car
	var paint := Batch.material(0xfffcf7, .0, .0, true)
	for i in plan.stops.size():
		homes.append(Valley.center(plan.stops[i]))
		stars.append(Batch.put(self, _friend(i).mesh(paint)))


func _friend(i: int) -> Batch:
	var b := Batch.new()
	var ink: int = PALETTE[i % PALETTE.size()]
	for j in 5:
		var rot := Vector3(0, 0, j * TAU / 5.)
		var arm := PackedVector2Array(
			[Vector2(-.158, .085), Vector2(.158, .085), Vector2(.043, .329), Vector2(-.043, .329)]
		)
		b.plate(ink, arm, Z, .161, rot, .025, .32)
		b.orb(ink, Vector3(0, .307, 0).rotated(Vector3.BACK, rot.z), Vector3(.059, .061, .084), rot, .32)
	b.orb(ink, Z, Vector3(.222, .222, .145), Z, .28, 18, 10)
	for side in [-1, 1]:
		var pos := Vector3(.076 * side, .026, .13)
		b.orb(INK, pos, Vector3(.033, .050, .020))
		b.orb(IVORY, pos + Vector3(-.007, .022, .018), Vector3.ONE * .012, Z, .8)
		b.orb(
			0xf96553 if i == 0 else IVORY,
			Vector3(.129 * side, -.042, .114),
			Vector3(.038, .019, .012),
			Z,
			.38
		)
		b.bar(INK, Vector3(0, -.076, .138), Vector3(.032 * side, -.052, .139), .01, .05)
	return b


func reset(curve: Curve3D, n: int, lift: float) -> void:
	marks.clear()
	seated = 0
	hop = 0.
	for i in stars.size():
		stars[i].visible = i < n
		if i < n:
			var stop := curve.get_closest_offset(homes[i] + Y * lift)
			marks.append(minf(curve.get_baked_length(), stop + .63))
	pose(0., 0., false)


func pending() -> bool:
	return seated < marks.size()


func advance(dt: float) -> void:
	hop += dt
	if hop >= DWELL:
		seated += 1
		hop = 0.


func pose(clock: float, distance: float, running: bool) -> void:
	for i in marks.size():
		var star := stars[i]
		var phase := clock * 3.1 + i * 1.9
		var sway := .0 if gentle else sin(phase)
		var wait := .46 + .04 * sway
		var s := .86
		var angle := sway * .13
		var lift := .0
		if running:
			# Float above the roof just before the engine reaches the stop.
			lift = .84 * smoothstep(2.4, .78, marks[i] - distance)
		var p := homes[i] + Y * (wait + lift)
		if i < seated or (i == seated and hop > 0.):
			var progress := 1. if i < seated else smoothstep(.07, 1.15, hop)
			if gentle:
				progress = floorf(progress + .5)
			var spacing := float(i) - float(marks.size() - 1) * .5
			# Stagger heights so all three are visible from the back too.
			var seat := Vector3(.302 * spacing, .95 + .018 * sway + .175 * (i % 2), .15 * spacing)
			var arc := 0. if gentle else sin(PI * progress)
			var endpoint := wagon.to_global(seat)
			p = p.lerp(endpoint, progress) + Y * .543 * arc
			s = lerpf(s, .533 if marks.size() > 1 else .672, progress) + arc * .192
			angle += arc * .65
		star.transform = Transform3D(camera.basis.rotated(camera.basis.z, angle).scaled(Vector3.ONE * s), p)
