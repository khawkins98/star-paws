extends "res://world/landmarks.gd"

## One selection per landmark, in station order. Each location has three
## consecutive visits. Keep the cliffhanger out of sight until its own leg.
const ROUTES := [
	# Star Rescue
	["charger", "fan", "rocket"],
	["dish", "tower", "scope"],
	["scope", "mirror", "rescue"],
	["valve", "fan", "fan"],
	["fan", "charger", "hoist"],
	["tower", "scope", "rescue"],
	["heater", "lamp", "ice"],
	["radio", "ice", "dish"],
	["lamp", "mirror", "rescue"],
	# Moon Market
	["stack", "hoist", "cart"],
	["cart", "hoist", "stack"],
	["stack", "ticket", "cart"],
	["tray", "stall", "hamper"],
	["stall", "hamper", "tray"],
	["tray", "hamper", "stall"],
	["clock", "signals", "train"],
	["banners", "train", "ticket"],
	["ticket", "clock", "show"],
	# Ghost Signal
	["tracks", "tracks", "doorbell"],
	["talking_door", "dish", "tower"],
	["signals", "radio", "dish"],
	["crystals", "sign", "passage"],
	["radio", "bookcase", "scope"],
	["dish", "radio", "cave"],
	["sign", "desk", "dish"],
	["tower", "dish", "flick"],
	["radio", "signals", "family"],
	# Clockwork Sea
	["floats", "cart", "signals"],
	["hoist", "wheel", "hoist"],
	["shell", "wheel", "shell"],
	["gears", "hoist", "wheel"],
	["valve", "gears", "valve"],
	["ticket", "gears", "fold"],
	["hoist", "wheel", "tower"],
	["clock", "signals", "beacon"],
	["net", "wheel", "boat"],
	# The Living Library
	["sign", "bookcase", "drawbridge"],
	["nest", "desk", "book"],
	["sign", "desk", "pages"],
	["shell", "pages", "river"],
	["desk", "bookcase", "diary"],
	["diary", "desk", "bookcase"],
	["scope", "dish", "keeper"],
	["desk", "orbit", "scope"],
	["orbit", "diary", "keeper"],
	# Last Lantern
	["sign", "gears", "base"],
	["gears", "valve", "frame"],
	["lamp", "mirror", "forge"],
	["sign", "wheel", "mirror"],
	["mirror", "radio", "mirror"],
	["scope", "clock", "beam"],
	["flick", "lamp", "path"],
	["scope", "tower", "flock"],
	["nest", "keeper", "gate"],
]

const STAR_TINT := [Color("ffbb3c"), Color("fc7952"), Color("58ffd2")]
const ALOHA := Color("5becba")
const FIN := Color("127ecd")
var scenes: Array = []


func setup(kit: Kit, biome: Biome, ground: Ground, host: Node3D, stage: int) -> void:
	k = kit
	b = biome
	geo = ground
	lit = stage
	root = host
	scenes = ROUTES[b.id * 3 + b.leg]
	for i in 3:
		if i < stage:
			elapsed[i] = 1.
		active = i
		var side := signf(geo.goals[i].x - geo.centres[i].x)
		var offset := Vector3(-side * 4.68, 0, -5.27) if i < 2 else Vector3(-side * 2., 0, -6.11)
		var prop := k.node(root, geo.centres[i] + offset)
		prop.rotation.y = side * .16
		prop_rows.append(prop)
		# Keep the outer edge between the pad and the flag.
		var size := .755 if i < 2 else 1.
		if i < 2 and scenes[i] in ["train", "nest", "pages", "net", "beacon", "tower"]:
			size = .604
		sizes.append(size)
		prop.scale *= size
		_build(prop, scenes[i])
		k.flush(prop)


func _build(prop: Node3D, scene: String) -> void:
	match scene:
		"charger":
			charger(prop)
		"fan":
			fan(prop)
		"rocket":
			rocket(prop)
		"dish":
			dish(prop)
		"tower", "radio":
			radio(prop)
		"doorbell", "talking_door":
			tower_door(prop, scene == "talking_door")
		"scope":
			telescope(prop)
		"mirror", "beam":
			mirror(prop)
		"rescue":
			rescue(prop, STAR_TINT[b.zone])
		"valve":
			valve(prop)
		"hoist":
			crane(prop)
		"heater":
			heater(prop)
		"lamp":
			streetlamp(prop)
		"ice":
			ice_gate(prop)
		"stack":
			crate_stack(prop)
		"cart":
			trolley(prop)
		"ticket":
			ticket(prop)
		"tray":
			treats(prop, false)
		"hamper":
			treats(prop, true)
		"stall":
			stall(prop)
		"banners":
			bunting(prop)
		"clock":
			clock_face(prop)
		"signals":
			signals(prop)
		"train", "show":
			engine(prop)
		"tracks":
			trail(prop)
		"crystals":
			crystal_lock(prop)
		"sign":
			signpost(prop)
		"passage", "cave":
			cave(prop)
		"bookcase":
			bookcase(prop)
		"desk", "diary":
			diary(prop)
		"flick":
			welcome(prop)
		"family":
			dragon_family(prop)
		"floats":
			pontoons(prop)
		"wheel":
			wheel(prop)
		"shell":
			sail(prop)
		"gears":
			gears(prop)
		"fold":
			scrap(prop)
		"beacon", "boat":
			beacon(prop)
		"net", "river", "pages":
			ink_river(prop)
		"drawbridge":
			drawbridge(prop)
		"nest", "book":
			nest(prop)
		"keeper":
			observatory(prop)
		"orbit":
			orbit(prop)
		"base", "frame", "forge":
			forge(prop)
		"path", "flock", "gate":
			gate(prop)
		_:
			push_error("No island stage for " + scene)


func fan(host: Node3D) -> void:
	base()
	k.pipe(Y * 1.27, 1.67, .497, BLUE, .288)
	k.ring(Y * 2.445, 1.55, .151, S, FACE)
	k.ring(Y * 2.445 + F * .142, 1.49, .051, b.accent, FACE, .43)
	var wheel_node := part(host, Y * 2.445, "turn", F, 4.41)
	for i in 5:
		var theta := TAU * i / 5.
		var axis := Vector3(-sin(theta), cos(theta), 0.)
		k.orb(axis * .84, Vector3(.302, .624, .129), W, F * (theta + .227))
	k.pipe(Z, .541, .422, BLUE, -1, FACE)
	k.orb(F * .287, Vector3(.32, .32, .151), H)
	k.flush(wheel_node)
	var gust := part(host, Y * 2.445 + F * .456, "signal", F * 1.222)
	k.ring(Z, 1.041, .025, C, FACE, .96, 24)
	k.flush(gust)


func rocket(host: Node3D) -> void:
	base(1.47)
	var ship := part(host, Y * 1.77, "lift", Y * 1.371)
	k.orb(Y * .382, Vector3(.762, 1.537, .762), W, Z, 0., 20)
	k.pipe(Y * 1.831, .846, .562, R, .063)
	k.ring(Y * 1.424, .583, .049, H)
	k.pipe(-Y * .821, .428, .513, S, .404)
	k.pipe(Y * .533 + F * .728, .139, .321, BLUE, -1, FACE)
	k.ring(Y * .533 + F * .798, .326, .065, H, FACE)
	k.ball(Vector3(-.111, .644, .807), .068, C, .94)
	for side: float in [-1., 1.]:
		k.orb(X * .717 * side - Y * .659, Vector3(.248, .767, .286), R, F * .417 * side)
	k.flush(ship)
	var jet := part(ship, -Y * 1.037, "reveal")
	k.pipe(-Y * .574, 1.22, .04, H, .427, Z, .69)
	k.pipe(-Y * .391, .865, .068, L, .432, Z, .94)
	k.halo(-Y * .524, .84, 1.541, H, .64)
	k.flush(jet)
	for i in 2:
		var puff := part(ship, -Y * 1.424, "signal", Vector3((i - .5) * 1.71, -.977, 0), 1., i * .5)
		k.orb(Z, Vector3(.498, .344, .46), W, Z, .43, 8)
		k.flush(puff)


func telescope(host: Node3D) -> void:
	base(1.242)
	var neck := Y * 2.53
	for i in 3:
		var foot := geo.turn(i * TAU / 3. + .48)
		k.rod(foot * 1.31 + Y * .464, neck, .133, BRASS)
		k.ball(foot * 1.31 + Y * .476, .191, S)
	var lens := part(host, neck, "spin", Z, .705)
	var axis := Vector3(.81, .344, .49).normalized()
	k.rod(axis * -1.61, axis * 1.965, .381, BLUE, .721)
	k.rod(axis * 1.843, axis * 2.218, .796, H)
	k.rod(axis * 2.214, axis * 2.261, .659, C)
	k.rod(axis * -2.004, axis * -1.5, .249, S)
	k.rod(axis * -.594, axis * -.311, .508, H)
	k.rod(axis * .348, axis * .51, .607, H)
	k.flush(lens)
	light(lens, axis * 2.21, .39, C)


func valve(host: Node3D) -> void:
	base(1.26)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * 1.173, 1., -.1), .967, .403, BRASS)
		k.ball(Vector3(x * 1.173, 1.46, -.1), .404, BRASS)
	k.rod(Vector3(-1.165, 1.46, -.1), Vector3(1.165, 1.46, -.1), .401, BRASS)
	k.pipe(Y * 1.87, .81, .659, BLUE)
	var pivot := part(host, Y * 2.5 + F * .482, "turn", F, 2.2)
	k.ring(Z, 1.11, .132, R, FACE)
	for j in 6:
		var a := j * TAU / 6.
		var spoke := Vector3(cos(a), sin(a), 0)
		k.rod(spoke * .147, spoke * 1.12, .071, R)
		k.ball(spoke * 1.12, .166, R)
	k.pipe(Z, .336, .261, S, -1, FACE)
	k.ball(F * .184, .17, H)
	k.flush(pivot)
	for i in 3:
		var bubble := part(
			host, Vector3(-1.1 + i, 1.6, -.451), "signal", Vector3(sin(i) * .56, 2.523, .18), 1., i / 3.
		)
		k.ball(Z, .24, b.accent, .49)
		k.ball(Vector3(-.056, .08, .191), .065, W, .88)
		k.flush(bubble)


func streetlamp(host: Node3D) -> void:
	base()
	k.pipe(Y * 1.64, 2.31, .184, D, .151)
	k.ring(Y * .711, .203, .062, H)
	k.rod(Y * 2.192, Vector3(1., 3.111, 0), .084, BRASS)
	k.rod(Vector3(-.348, 3.126, 0), Vector3(1.633, 3.126, 0), .137, H)
	k.ball(Y * 3.411, .223, H)
	var glow := part(host, Vector3(1.24, 1.86, 0), "lift", Y * .13)
	lamp(glow)


func heater(host: Node3D) -> void:
	base(1.427)
	k.block(Y * 1.81, Vector3(3.229, 2.894, 1.424), R)
	k.block(Y * 1.789 + F * .654, Vector3(2.952, 2.496, .367), D)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * 1.019, 3.647, 0), .82, .278, S)
		k.ring(Vector3(x * 1.019, 4., 0), .268, .079, H)
	for i in 4:
		k.block(Vector3(0, .965 + .546 * i, .821), Vector3(2.561, .279, .119), S)
	var heat := part(host, Vector3(0, 1.785, .92), "reveal")
	for i in 4:
		k.block(Y * (i - 1.5) * .546, Vector3(2.47, .226, .139), L if i % 2 else H, Z, .94)
	k.halo(F * .21, 2.064, 2.161, H, .438)
	k.flush(heat)


func ice_gate(host: Node3D) -> void:
	base(1.682)
	k.ring(Y * 2.41, 1.933, .151, S, FACE)
	for x: float in [-1., 1.]:
		var door := part(host, Vector3(x * .894, 2.31, 0), "move", X * x * 1.422)
		for j in 3:
			var p := Vector3((j - 1) * .52, -1.74, 0.)
			var high := 3.37 - (j if x > 0. else 2 - j) * .462
			k.pipe(p + Y * high * .5, high, .413, Color("65bbff"), .339, Z, .21, 6)
			k.pipe(p + Y * high, 1.113, .333, W, .006, Z, .391, 6)
			k.rod(p + Vector3(-.067, .616, .37), p + Vector3(.117, high * .778, .366), .048, C, .025, .78)
		k.flush(door)
	light(host, Y * 2.319 - F * .327, .364, H)


func trolley(host: Node3D) -> void:
	k.shadow(Y * .05, 3.719, 1.66)
	for x: float in [-1., 1.]:
		k.block(F * .578 * x + Y * .133, Vector3(6.323, .175, .119), S)
	var cart := part(host, -X * .994, "move", X * 2.351)
	k.block(Y * .851, Vector3(2.957, .477, 1.621), BLUE)
	k.block(Y * 1.126, Vector3(3.256, .112, 1.737), H)
	k.rod(Vector3(-1.228, 1.04, -.329), Vector3(-1.518, 2.411, -.329), .092, D)
	k.rod(Vector3(-1.873, 2.41, -.329), Vector3(-1.391, 2.41, -.329), .114, R)
	crate(Vector3(-.541, 1.698, 0), T)
	crate(Vector3(.543, 1.698, 0), R)
	crate(Y * 2.793, H)
	k.flush(cart)
	for x: float in [-1., 1.]:
		var bearing := part(cart, Vector3(x * .994, .551, .701), "roll", -F, 5.48)
		k.pipe(Z, .317, .425, D, -1, FACE)
		k.pipe(F * .174, .032, .271, H, -1, FACE)
		k.block(F * .207, Vector3(.326, .081, .043), D)
		k.flush(bearing)


func ticket(host: Node3D) -> void:
	base()
	k.block(Y * 1.681, Vector3(2.531, 2.48, 1.57), BLUE)
	k.block(Y * 2.964, Vector3(2.637, .318, 1.676), T)
	k.block(Y * 1.92 + F * .756, Vector3(2.122, 1.646, .211), D)
	k.paw(Y * 2.06 + F * .891, 3.514, H)
	k.block(Y * 1. + F * .75, Vector3(1.544, .249, .29), H)
	k.block(Y * 3.125, Vector3(1.623, .027, .293), D)
	var slip := part(host, Y * 3.082, "reveal")
	k.block(Y * .776, Vector3(1.374, 1.57, .097), IVORY)
	for j in 3:
		k.block(Y * (.416 + j * .373) + F * .054, Vector3(1. - j * .152, .109, .043), BRASS)
	k.flush(slip)


func treats(host: Node3D, packed: bool) -> void:
	base(1.59)
	k.pipe(Y * 1.032, 1.169, .341, H, .169)
	k.pipe(Y * 1.619, .243, 2.02, W, 2.211)
	k.ring(Y * 1.77, 2.123, .067, IVORY)
	if packed:
		k.block(Y * 2.352, Vector3(2.657, 1.201, 1.749), R)
		var lid := part(host, Y * 4.12, "move", -Y * .983)
		k.block(Z, Vector3(2.849, .41, 1.864), T)
		k.flush(lid)
		var ribbon := part(host, Y * 3.137, "reveal")
		k.block(-Y * .573, Vector3(.377, 1.608, 1.902), IVORY)
		for x: float in [-1., 1.]:
			k.orb(Vector3(x * .31, .472, 0), Vector3(.466, .204, .149), H, F * (.48 * x))
		k.flush(ribbon)
	else:
		var cake := part(host, Y * 1.745, "reveal")
		for i in 3:
			k.pipe(Y * (i * .326 + .164), .326, 1.28, H)
			k.pipe(Y * (i * .326 + .315), .098, 1.287, IVORY)
		k.orb(Y * 1.066, Vector3(.769, .344, .768), W)
		k.ball(Y * 1.563, .27, R)
		k.rod(Y * 1.713, Y * 2.13 + X * .165, .048, T)
		k.flush(cake)


func bunting(host: Node3D) -> void:
	base(1.597)
	for x: float in [-1., 1.]:
		k.pipe(Vector3(x * 1.837, 2., 0), 3.29, .109, H)
		k.ball(Vector3(x * 1.837, 3.648, 0), .211, R)
	var flags := part(host, Y * 1.742, "lift", Y * 1.691)
	for i in 5:
		var q := X * (i - 2) * .735
		k.block(q - Y * .29, Vector3(.592, .63, .048), [R, H, T, BLUE, M][i])
		k.paw(q - Y * .34 + F * .04, 1.119, W)
	k.rod(-X * 1.843, X * 1.843, .045, IVORY)
	k.flush(flags)


func trail(host: Node3D) -> void:
	for j in 4:
		var p := Vector3(-.219 if j % 2 else .219, 0, j * .66)
		tracks(geo.goals[active] + p + F * 1.35)
	base()
	k.rod(Vector3(-1.081, .478, 0), Vector3(-.51, 1.325, 0), .195, D)
	var glass := part(host, Y * 2.369, "spin", Z, .413)
	k.ring(Z, 1.198, .161, H, FACE)
	k.pipe(Z, .077, 1.091, BLUE, -1, FACE)
	k.paw(-Y * .19 + F * .061, 4.264, C)
	k.flush(glass)
	light(host, Vector3(.934, 3.125, .196), .193, L)


func signpost(host: Node3D) -> void:
	base()
	k.pipe(Y * 2.013, 3.491, .167, BROWN)
	k.ball(Y * 3.884, .194, H)
	for j in 2:
		var d := 1. if j == 0 else -1.
		var sign_node := part(host, Y * (1.657 + j * 1.286), "spin", Z, .429)
		k.block(Z, Vector3(2.873, .918, .196), BRASS)
		k.block(X * 1.43 * d, Vector3(.65, .65, .182), BRASS, F * .785)
		k.paw(F * .131, 1.984, IVORY)
		k.flush(sign_node)
	light(host, Y * 3.881, .242, L)


func diary(host: Node3D) -> void:
	base(1.305)
	k.pipe(Y * 1.14, 1.402, .411, BROWN, .214)
	k.block(Y * 1.902, Vector3(2.995, .213, 1.892), BRASS, Vector3(.448, 0, 0))
	for x: float in [-1., 1.]:
		var page := Vector3(.645 * x, 2.091, 0)
		k.block(page, Vector3(1.261, .186, 1.724), PLUM, Vector3(.448, 0, -.076 * x))
		k.block(page + Y * .117, Vector3(1.111, .182, 1.625), W, Vector3(.448, 0, -.076 * x))
		for j in 4:
			k.block(
				page + Vector3(0, .542 - .132 * j, -.471 + .277 * j),
				Vector3(.817, .056, .049),
				BLUE,
				Vector3(.448, 0, -.076 * x)
			)
	var pen := part(host, Vector3(1.169, 2.523, -.034), "lift", Vector3(-1.162, .094, .544))
	k.rod(Z, Vector3(.736, 1.934, 0), .04, H, .088)
	k.orb(Vector3(.539, 1.429, 0), Vector3(.229, .779, .081), T, F * -.39)
	k.flush(pen)


func welcome(host: Node3D) -> void:
	base(1.24)
	var flyer := part(host, Y * 1.773, "float", Y * 1.054)
	dragon(flyer, ALOHA, FIN)
	light(host, Y * .478 + F * .739, .201, L)


func pontoons(host: Node3D) -> void:
	k.shadow(Y * .037, 2.646, 1.689)
	for x: float in [-1., 1.]:
		k.pipe(X * x * 1.61 + Y * 1.363, 2.814, .183, BROWN)
		k.ring(X * x * 1.61 + Y * 2.599, .188, .067, IVORY)
	var raft := part(host, Y * .609, "lift", Y * 1.039)
	for i in 4:
		k.pipe(X * (i - 1.5) * .711, 2.564, .323, [R, W, R, W][i], -1, FACE)
	k.block(Y * .421, Vector3(2.924, .248, 2.458), BRASS)
	k.flush(raft)


func sail(host: Node3D) -> void:
	k.shadow(Y * .041, 2.946, 1.898)
	k.orb(Y * .183, Vector3(2.616, .274, 1.475), Color("4fcfe7"))
	var skiff := part(host, Vector3(-.419, .763, 0), "lift", Vector3(.598, .606, 0))
	k.pipe(Z, .637, 1.041, R, 1.658, Z, 0., 8)
	k.ring(Y * .276, 1.587, .067, H)
	k.pipe(Y * 1.584, 2.711, .072, BROWN)
	k.block(Y * 2.736 + X * .47, Vector3(.929, .52, .06), H)
	for j in 9:
		var span := 1.332 - j * .126
		k.block(Y * (.614 + j * .207) - X * .553 * span, Vector3(span, .217, .092), W)
	for i in 7:
		var angle := (i - 3) * .361
		var axis := Vector3(sin(angle), cos(angle), 0)
		k.orb(
			axis * .541 + F * 1.389, Vector3(.127, .63, .153), IVORY if i % 2 else Color("FFA699"), -F * angle
		)
	k.flush(skiff)


func scrap(host: Node3D) -> void:
	base(1.716)
	for i in 3:
		geo.gem(Vector3((i - 1) * 1.234, .4, -.418), 1.229 + sin(i * 1.943), b.bloom)
	var page := part(host, Y * 1.052, "lift", Vector3(.064, 1.822, .735))
	for x: float in [-1., 1.]:
		k.block(X * x * .677, Vector3(1.41, 1.748, .093), W, Vector3(.053, x * .316, 0.))
	for i in 3:
		k.block(Vector3(-.634, .577 - i * .266, .072), Vector3(.796, .111, .024), S, Vector3(.053, -.316, 0))
	k.flush(page)


func drawbridge(host: Node3D) -> void:
	k.shadow(Y * .043, 3.918, 1.637)
	for x: float in [-1., 1.]:
		var pier := X * x * 2.271
		k.block(pier + Y * .518, Vector3(1.375, 1.049, 2.114), S)
		k.block(pier + Y * 1.08, Vector3(1.398, .169, 2.219), IVORY)
		k.ring(pier + Y * 1.077 + F * 1.031, .277, .106, H, FACE)
		var leaf := part(host, pier + Y * 1.213, "fold", -F * x, 1.272)
		for i in 5:
			k.block(X * (-i * .459 - .216) * x, Vector3(.422, .197, 1.904), BRASS)
		k.block(X * -1.148 * x, Vector3(2.233, .173, .176), H)
		k.flush(leaf)


func orbit(host: Node3D) -> void:
	base(1.423)
	k.pipe(Y * 1.359, 1.717, .154, BRASS)
	var lantern := part(host, Y * 2.624, "float", Y * .234)
	lamp(lantern)
	for i in 3:
		var flyer := part(host, Y * 2.492, "circle", Z, 1.316, i * TAU / 3.)
		moth(flyer)
