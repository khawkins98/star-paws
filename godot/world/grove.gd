extends RefCounted

## Each set of details is baked into the same local mesh as its parent.
## The whole tree can still sink out of a player's sightline as one piece.
const Kit := preload("res://world/kit.gd")
const Biome := preload("res://world/biome.gd")
const Y := Vector3.UP
const Z := Vector3.ZERO
var k: Kit
var b: Biome


func configure(kit: Kit, area: Biome) -> void:
	k = kit
	b = area


func branches(row: int, root: Vector3, radius: float, s: float, green: Color) -> void:
	var count := 5 if k.lite else 8
	for j in count:
		var az := j * TAU / count + row * .68
		var axis := Vector3(cos(az), 0, sin(az))
		var low := root + axis * radius * .7 + Y * s * (.105 * sin(az * 3.) - .023)
		var high := root + Y * s * (.95 + .13 * cos(az * 5.)) + axis * .1 * radius
		var shade := green.darkened(.06) if j % 2 else green.lightened(.086)
		k.rod(low, high, .45 * radius, shade, .038 * radius, 0., 5)
		if b.id != 0:
			k.rod(low.lerp(high, .20), high + Y * .05 * s, .405 * radius, Kit.SNOW, .021 * radius, 0., 5)
		elif row < 2 and j % 3 == 1:
			var fruit := low + axis * .11 * radius - Y * .068 * s
			k.orb(fruit, Vector3(.105, .151, .105) * s, Color("ff7137"), Z, .29, 7)
			k.ball(fruit + Vector3(-.03, .043, .09) * s, .032 * s, Kit.WHITE, .88, 6)


func decorate(anchor: Vector3, s: float, tree: bool) -> void:
	var turn := atan2(anchor.z, anchor.x)
	var front := -anchor.normalized()
	var side := Y.cross(front)
	# Understory shade extends inwards but stays away from the rescue trail.
	var base := front * .68 * s + Y * .019
	var shade := Color("172756") if b.night < .5 else Color("100a43")
	k.shadow(base + Vector3(.41, .002, -.23) * s, 2.1 * s, 1.52 * s, .34 if tree else .22, shade)
	k.shadow(front * .27 * s + Y * .044, 1.09 * s, .88 * s, .51, shade)
	if not tree:
		if b.id in [6, 12, 13]:
			_mushroom(front * .76 * s, s * .87, b.bloom)
			_mushroom((front * .83 + side * .36) * s, s * .52, b.accent)
		return
	if b.id in [0, 2, 6, 8, 12, 13, 17]:
		for i in 4:
			var angle := turn + i * TAU / 4.
			var offset := Vector3(cos(angle), 0, sin(angle))
			k.rod(
				Y * .74 * s,
				offset * .74 * s,
				.22 * s,
				Color("663c61") if b.id in [6, 12, 13] else b.rock.darkened(.19),
				.08 * s,
				0.,
				5
			)
	if b.id in [6, 12, 13]:
		_canopy(turn, s)
		_mushroom(front * .71 * s, s * .91, b.accent)
		_mushroom((front * .83 + side * .46) * s, s * .68, b.bloom)
	elif b.id == 1:
		for i in 7:
			var a := turn + i * 2.39
			var axis := Vector3(cos(a), 0, sin(a))
			k.rod(
				(Y * (.3 + .29 * i) + axis * .24) * s,
				(Y * (.38 + .29 * i) + axis * .34) * s,
				.042 * s,
				Kit.WHITE,
				.004 * s,
				0.,
				4
			)
		for j in 5:
			var petal := Vector3(.157 * cos(j * 1.257), 2.43, .157 * sin(j * 1.257))
			k.orb(petal * s, Vector3(.143, .15, .13) * s, b.bloom.lightened(.16), Z, .28, 6)
		k.ball(Y * 2.545 * s, .124 * s, Kit.HONEY, .38, 6)
	elif b.id in [4, 9, 10]:
		for j in 5:
			var leaf := side * cos(j * 2.4) + front * sin(j * 2.4)
			var tip := front * .56 + leaf * .56 + Y * (.55 + .24 * cos(j * 5.31))
			var bottom := front * .44
			k.rod(bottom * s, tip * s, .176 * s, b.bloom.lerp(b.accent, j * .21), .06 * s, 0., 6)
			k.ball(tip * s, .087 * s, Kit.WHITE, .61, 6)
		k.orb((Y * .032 + front * .76) * s, Vector3(.48, .16, .51) * s, b.bloom.darkened(.2), Z, 0., 6)
	elif b.id in [3, 5, 11, 14, 15]:
		for y: float in [.47, 1.41]:
			for x: float in [-.28, .28]:
				k.block(Vector3(x, y, .49) * s, Vector3(.062, .77, .039) * s, Kit.STEEL)
				k.block(Vector3(x, y + .271, .521) * s, Vector3(.072, .083, .045) * s, Kit.HONEY, Z, .39)
			k.block(Vector3(0, y + .151, .49) * s, Vector3(.299, .098, .039) * s, b.accent, Z, .74)
	else:
		var strip := b.leaf.lerp(b.accent, .32)
		for j in 5:
			var p := side * (.47 * cos(j * 1.33)) + front * (.36 + .3 * sin(j * 1.33))
			k.orb((p + Y * .13) * s, Vector3(.295, .3, .28) * s, strip.lightened(.042 * j), Z, 0., 6)


func mushrooms(p: Vector3) -> void:
	_mushroom(p, 1.83, Color("f45372"))
	_mushroom(p + Vector3(.69, 0, .28), 1.1, Color("ff9965"))
	_mushroom(p + Vector3(-.57, 0, .54), .76, b.bloom)


func clearing(p: Vector3, index: int) -> void:
	if index == 0:
		_pond(p)
		return
	for i in 9:
		var angle := TAU * i / 9.
		var at := p + Vector3(cos(angle), 0, sin(angle)) * 1.48
		var size := .96 + .32 * cos(angle * 3.)
		if index == 1:
			_mushroom(at, size, b.bloom if i % 2 else Color("fc536d"))
		else:
			var hue := Color("71efff") if i % 2 else Color("b18aff")
			var tip := at + Y * size
			k.rod(at, tip, .21, hue, .13, .32, 5)
			k.rod(tip, tip + Y * .24, .13, hue.lightened(.42), .001, .53, 5)
			k.shadow(at + Y * .03, .37, .33, .38)


func _pond(p: Vector3) -> void:
	# A shallow pool with a broken stone rim and water lilies.
	k.pipe(p, .048, 1.9, Color("6ae9dc"), -1, Z, .14, 36)
	k.pipe(p, .062, 1.67, Color("29b4d7"), -1, Z, .2, 36)
	for i in 13:
		var a := i * TAU / 13.
		var dir := Vector3(cos(a), 0, sin(a))
		if i % 4:
			k.orb(p + dir * 1.93, Vector3(.32, .16, .28), b.rock.lightened(.34), Z, 0., 8)
		if i % 3 == 0:
			var pad := p + dir * (1.19 if i % 2 else .82) + Y * .06
			k.pipe(pad, .035, .31, Color("55d974"), -1, Z, .18, 12)
			if i % 2:
				for j in 5:
					var petal := Vector3(.116 * cos(j * 1.257), .066, .116 * sin(j * 1.257))
					k.ball(pad + petal, .103, Color("ffadd7"), .32, 7)
				k.ball(pad + Y * .147, .089, Kit.LEMON, .5, 7)


func _mushroom(p: Vector3, s: float, c: Color) -> void:
	var cap := p + Y * .403 * s
	k.rod(p, cap, .076 * s, Color("95defd"), .051 * s, .45, 6)
	k.orb(cap, Vector3(.29, .09, .29) * s, Color("d4fffc"), Z, .68, 8)
	k.orb(cap + Y * .067 * s, Vector3(.293, .178, .295) * s, c, Z, .54, 8)
	for i in 3:
		var a := i * 2.095
		k.ball(cap + Vector3(.18 * cos(a), .199, .186 * sin(a)) * s, .048 * s, Kit.SNOW, .85, 6)
	k.shadow(p + Y * .054, .67 * s, .56 * s, .37, c)


func _canopy(turn: float, s: float) -> void:
	for j in 6 if k.lite else 9:
		var angle := turn + j * 2.39
		var radial := Vector3(cos(angle), 0, sin(angle))
		var height := 2.77 + sin(angle * 2.09) * .56
		var crown := Y * height * s + radial * s * 1.32
		var leaves := b.leaf.lerp(b.accent, .05 + .136 * (j % 3))
		k.orb(crown, Vector3(.668, .49, .59) * s, leaves, Vector3(.07, angle * .26, .08), .018, 7)
		var vine := crown - Y * .31 * s
		var end := vine - Y * (.39 + .28 * cos(angle * 3.1)) * s
		k.rod(vine, end, .029 * s, b.leaf, .017 * s, 0., 4)
		k.orb(end, Vector3(.081, .164, .081) * s, b.accent.lerp(b.bloom, .26 * (j % 4)), Z, .65, 6)
		if j % 2 == 0:
			k.halo(end, .34 * s, .41 * s, b.accent, .33)
		if not k.lite:
			for i in 3:
				var p := crown + Vector3(.426 * cos(i * 2.1), .266, .436 * sin(i * 2.1)) * s
				k.orb(p, Vector3(.33, .352, .328) * s, leaves.lightened(.07 * i), Z, 0., 7)
