extends Node3D
## A deterministic miniature island. Decorative hills stay outside the play grid.
const Batch := preload("res://flight/batch.gd")
const Route := preload("res://rail/route.gd")
const Tickets := preload("res://rail/tickets.gd")
const Z := Vector3.ZERO
const Y := Vector3.UP
const SEASONS := [
	[0x76d898, 0x70ca84, 0x3fb890, 0xff5476, 0xff90bc, 0xffb5cc, 0xbce7ff, 0xd1efff, 0x307b6f],
	[0x8be4c6, 0x7bdcc8, 0x4ab4c6, 0xbb47b2, 0xf673e4, 0xffcbec, 0xffd5ec, 0xffe6f4, 0x346cb4],
	[0xffc566, 0xfebb57, 0xbe7860, 0xff744e, 0xffad33, 0xffec6a, 0xffcbaf, 0xffebc8, 0x305681],
	[0x72abea, 0x699ade, 0x4751b4, 0x3eb7fa, 0x8debe3, 0xbff5ff, 0x564f9d, 0xc3b3ff, 0x17427d],
	[0x6fd28a, 0x60ce83, 0x2d9b78, 0xff679d, 0xff97bf, 0xffcceb, 0xbce7ff, 0xe9fdff, 0x276061]
]
var rng := RandomNumberGenerator.new()
var palette: Array
var base_mat: ShaderMaterial
var candy_mat: ShaderMaterial
var far_mat: ShaderMaterial
var lanterns: Array[Node3D] = []
var pinwheels: Array[Node3D] = []
var clouds: Array[Node3D] = []
var mist: Array[Node3D] = []


static func center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x - 4.0, 0, cell.y - 2.5)


func make(plan: Route) -> void:
	rng.seed = 1529 + plan.level * 2033
	palette = SEASONS[plan.topic]
	var shadow := .58 if plan.topic == 3 else .05
	base_mat = Batch.material(palette[6], shadow, .0)
	candy_mat = Batch.material(palette[6], shadow * .31, .0, true)
	far_mat = Batch.material(palette[6], shadow, 2.25)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.hex((int(palette[6]) << 8) | 255)
	add_child(env)
	var b := Batch.new()
	var lower := Batch.new(1)
	for y in 6:
		for x in 9:
			var cell := Vector2i(x, y)
			var p := center(cell)
			var ink: int = palette[(x + y) % 2]
			b.box(palette[2], p - Y * .166, Vector3(.992, .29, .992), Z, .28, .044)
			b.box(ink, p - Y * .07, Vector3(.985, .14, .985), Z, .74, .032)
			if cell in plan.trees:
				_wood(b, p)
			elif cell == plan.exit and plan.level != Tickets.TOY:
				_flag(b, p)
			else:
				_grass(b, p)
			if x in [0, 8] or y in [0, 5]:
				var h := rng.randf_range(.8, 2.38)
				lower.box(
					0x926382 if (x + y) % 2 else 0x805776,
					p - Y * (h * .5 + .231),
					Vector3(.97, h, .97),
					Z,
					.05,
					.16
				)
				lower.tube(0x523e75, p - Y * (h + .62), .095, .612, .87, Z, .04, 5)
				if y == 5:
					for side in [-.23, .14]:
						lower.orb(
							palette[2],
							p + Vector3(side, -.394, .504),
							Vector3(.212, rng.randf_range(.14, .46), .08)
						)
			else:
				lower.box(0x805776, p - Y * .6, Vector3.ONE)
	Batch.put(self, lower.mesh(base_mat))
	Batch.put(self, b.mesh(base_mat))
	_ridges()
	_windmills()
	_sky()


func _wood(b: Batch, p: Vector3) -> void:
	b.orb(0x236878, p + Y * .006, Vector3(.409, .019, .387), Z, .2)
	for j in 3:
		var root := p + Vector3([-.135, .182, .193][j], 0, [-.105, .138, -.218][j])
		var h: float = [.94, .62, .48][j]
		var w := .32 * h
		b.tube(0x663149, root + Y * .14, .071, .058, .259)
		var shades := [0x156378, 0x06778c, 0x0fa997]
		if j == 2:
			shades = [0x174c64, 0x136985, 0x107fac]
		for k in 3:
			b.tube(
				shades[k],
				root + Y * (.17 + h * (.218 + k * .206)),
				w * (1. - k * .126),
				.004,
				h * .49,
				Z,
				.08,
				7,
				false,
				true,
				0x8affda
			)
		if j == 0:
			b.orb(0xfffd96, root + Y * (.17 + h * .88), Vector3.ONE * .044, Z, .87)


func _grass(b: Batch, p: Vector3) -> void:
	var pos := (
		p
		+ Vector3(
			rng.randf_range(-.34, .34), 0, rng.randf_range(.28, .374) * rng.randi_range(0, 1) * 2. - .32
		)
	)
	if rng.randf() > .38:
		b.orb(palette[2], pos, Vector3(.068, .034, .035), Vector3(0, 0, .4), .45, 5, 3)
		b.orb(
			palette[2], pos + Vector3(.061, .007, 0), Vector3(.044, .045, .02), Vector3(0, 0, -.55), .55, 5, 3
		)
	else:
		pos.x = -.338
		pos.x += p.x
		b.orb(0xfffdbe, pos + Y * .03, Vector3.ONE * .033, Z, .8, 5, 3)
		b.orb(0xffffff, pos + Vector3(.078, .021, .025), Vector3.ONE * .024, Z, .8, 5, 3)


func _flag(b: Batch, p: Vector3) -> void:
	var pole := p + Vector3(.301, .0, .129)
	b.orb(0x48427b, pole, Vector3(.14, .055, .14))
	b.bar(0x87283c, pole, pole + Y * .796, .03)
	b.orb(0xffc435, pole + Y * .80, Vector3.ONE * .067, Z, .51)
	b.box(0xe62842, pole + Vector3(-.25, .586, 0), Vector3(.49, .294, .078), Vector3(-.68, 0, 0), .32, .021)
	for i in 2:
		for j in 2:
			var d := Vector3(-.097 - (j * 2 + i) * .104, .064 - i * .117, .044)
			b.box(
				0xffffff,
				pole + Y * .586 + Basis(Vector3.RIGHT, -.68) * d,
				Vector3(.104, .116, .017),
				Vector3(-.68, 0, 0),
				.62
			)


func _blossom(b: Batch, p: Vector3, h: float) -> void:
	b.tube(0x5c3055, p + Y * .35 * h, .108 * h, .054 * h, .72 * h, Z, .08, 6)
	for i in 5:
		var v := Vector3(.343 * sin(i * 2.39), rng.randf_range(.46, .79), .35 * cos(i * 2.39)) * h
		b.bar(0x713356, p + Y * .26 * h, p + v, .065 * h)
		b.orb(palette[3 + i % 3], p + v, Vector3(.348, .302, .327) * h, Z, .11, 8, 4)
	b.orb(palette[4], p + Y * .93 * h, Vector3(.399, .305, .382) * h)
	b.orb(palette[5], p + Vector3(.071, 1.083, .076) * h, Vector3(.301, .17, .303) * h)


func _ridges() -> void:
	var b := Batch.new(1)
	for i in 35:
		var angle := i * TAU / 35
		var p := Vector3(
			cos(angle) * rng.randf_range(7.4, 11.8),
			rng.randf_range(-1.9, -.33),
			sin(angle) * rng.randf_range(6.6, 10.)
		)
		b.tube(0x664780, p - Y * 2.74, .34, 1.56, 5.23, Z, .06, 7)
		b.tube(palette[2], p - Y * .11, 1.62, 1.534, .356, Z, .26, 7)
		for j in 2:
			_blossom(b, p + Vector3(.14 + j * .76 - .38, 0, .276 * j), rng.randf_range(.62, 2.09))
		if i % 3 == 0:
			for j in 4:
				b.box(
					[0x92fbff, 0x64ddfd, 0x57c6ff, 0xafefff][j],
					p + Vector3((j - 1.5) * .167, -2.61, 1.33),
					Vector3(.172, 5.27, .343),
					Z,
					.66
				)
	for i in 26:
		var angle := i * TAU / 26
		var point := Vector3(sin(angle) * 16., -8., cos(angle) * 16.)
		var h := rng.randf_range(8., 13.)
		b.tube(0x7961a1, point + Y * h * .5, 3.546, .095, h, Z, .42, 7, false, true, 0xead8ff)
	Batch.put(self, b.mesh(far_mat))


func _windmills() -> void:
	var b := Batch.new()
	for i in 4:
		var q := Vector3(-5.79 if i % 2 else 5.79, -.56, -3.9 if i < 2 else 3.8)
		b.tube(0x895880, q - Y * 1.35, .67, 1., 2.46)
		b.tube(palette[2], q - Y * .129, 1.036, .953, .31)
		b.tube(0xffd899, q + Y * .57, .431, .287, 1.165)
		b.tube(0xfb3e58, q + Y * 1.389, .487, .039, .579)
		b.orb(0xffc955, q + Y * 1.723, Vector3.ONE * .085)
		var rotor := Batch.new()
		for j in 4:
			var rot := Vector3(0, 0, j * PI * .5)
			var mat := Basis.from_euler(rot)
			rotor.box(0xe8782a, mat * Vector3(0, .388, 0), Vector3(.063, .806, .071), rot)
			rotor.box(0xffffb9, mat * Vector3(.084, .558, 0), Vector3(.216, .506, .053), rot, .09, .024)
			rotor.box(0xff5d47, mat * Vector3(.084, .688, .013), Vector3(.217, .068, .052), rot)
		rotor.orb(0xffb32a, Vector3.ZERO, Vector3.ONE * .105)
		pinwheels.append(Batch.put(self, rotor.mesh(base_mat), q + Vector3(0, .96, .492)))
	Batch.put(self, b.mesh(base_mat))


func _sky() -> void:
	var model := Batch.new(1)
	for j in 14:
		model.orb(
			palette[7],
			Vector3(rng.randf_range(-1.5, 1.5), -.53, rng.randf_range(-.85, .85)),
			Vector3(rng.randf_range(.45, 1.07), rng.randf_range(.62, 1.63), 1.33),
			Z,
			.56
		)
	var puff := model.mesh(far_mat)
	for i in 55:
		var a := i * TAU / 55
		var v := Vector3(cos(a) * rng.randf_range(3., 11.), -4.1, sin(a) * rng.randf_range(3., 11.))
		mist.append(Batch.put(self, puff, v, rng.randf_range(.84, 1.86)))
	for i in 12:
		var angle := TAU * i / 12
		var pos := Vector3(sin(angle) * 19, rng.randf_range(.3, 4.), cos(angle) * 19)
		clouds.append(Batch.put(self, puff, pos, rng.randf_range(.68, 1.27)))


func animate(t: float) -> void:
	for i in pinwheels.size():
		pinwheels[i].rotation.z = t * .468 + i * 1.31
	for i in mist.size():
		mist[i].position.y = -4.1 + .416 * sin(t * .4 + i * 23.)
	for i in clouds.size():
		clouds[i].position.x = 19. * sin(TAU * i / 12) + 1.75 * sin(t * .2 + i * 1.2)
