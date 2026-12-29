extends RefCounted

## Coordinates are in metres. The forward axis points along –Z, so all props,
## pickups and cameras can follow the same sweeping course without crossings.
const LENGTH := 756.0
const SPEED := 18.0
const LIMITS := Vector2(5.9, 3.0)
const STAR := 0
const BOOST := 1
const BUDDY := 2


class Target:
	var kind: int
	var distance: float
	var lane: Vector2
	var destination: Vector2
	var fork: int
	var collected := false
	var node: MeshInstance3D

	func _init(type: int, d: float, point: Vector2, junction := -1) -> void:
		kind = type
		distance = d
		lane = point
		destination = point
		fork = junction


var episode: int
var zone: int
var leg: int
var seed_value: int
var reduced: bool
var assist: bool
var free_flight: bool
var targets: Array[Target] = []
var junctions := PackedFloat32Array()
var _phase: float
var _sign: float
var _wave: float
var _lift: float


func _init(config: Dictionary) -> void:
	episode = clampi(int(config.get("episode", 0)), 0, 5)
	zone = clampi(int(config.get("zone", 0)), 0, 2)
	leg = clampi(int(config.get("leg", 0)), 0, 2)
	reduced = config.get("reduced", false)
	assist = config.get("assist", true)
	free_flight = config.get("free", false)
	seed_value = 74204 + 31469 * episode + 7193 * zone + 199 * leg
	if free_flight:
		seed_value = int(config.get("seed", randi()))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_phase = rng.randf_range(-PI, PI)
	_sign = -1.0 if (leg + zone + episode) % 2 == 1 else 1.0
	_wave = rng.randf_range(31.0, 41.0)
	_lift = rng.randf_range(0.7, 1.6) + 0.27 * leg
	var forks := [10, 23, 36] if not free_flight else [7, 15, 23, 31, 39]
	var hoops := [5, 17, 30, 41] if not free_flight else [3, 11, 19, 27, 35]
	var previous_side := 0.0
	for i in 43:
		var distance := 17.0 + 17.0 * i
		if forks.has(i):
			var index := junctions.size()
			junctions.append(distance)
			var side := _sign if index % 2 == 0 else -_sign
			if free_flight:
				side = rng.randf_range(-1, 1)
				side = signf(side) if absf(side) > 0.25 else -previous_side
				if side == 0.0:
					side = -1.0
			previous_side = side
			var height := rng.randf_range(-0.65, 0.65) if not free_flight else rng.randf_range(-1.5, 1.5)
			targets.append(Target.new(BUDDY, distance, Vector2(side * 4.25, height), index))
			targets.append(Target.new(BOOST, distance, Vector2(-side * 4.25, -height), index))
		elif not forks.has(i + 1):
			var lane := _trail(distance)
			if forks.has(i + 2):
				lane = Vector2.ZERO
			if forks.has(i - 1):
				lane *= 0.25
			targets.append(Target.new(BOOST if hoops.has(i) else STAR, distance, lane))


func center(d: float) -> Vector3:
	var t := d / _wave
	var bend := sin(t + _phase) * 5.1 + sin(d / 25.0 + leg * 1.7) * 2.45
	var lift := sin(d / 45.0 - _phase) * _lift + sin(d / 28.0) * 0.74
	var amount := 0.45 if reduced else 1.0
	return Vector3(bend * amount, lift * amount, -d)


func _trail(d: float) -> Vector2:
	# Two easy rewards to learn the controls, then a different movement
	# vocabulary for each story. The free course combines two waves.
	var t := maxf(d - 34.0, 0.0)
	var u := t / (23.0 - leg * 1.9)
	var height := 1.33 + zone * 0.21 + leg * 0.12
	var lane: Vector2
	var destination: Vector2
	if free_flight:
		lane = Vector2(
			sin(u * 1.41 + _phase) * 3.95 + sin(t / 39.0) * 1.32,
			cos(t / 22.0 + _phase) * 1.7 + sin(t / 14.0) * 0.81
		)
	else:
		match episode:
			0:
				lane = Vector2(sin(u) * 4.65, sin(u * 0.86) * height)
			1:
				lane = Vector2(sin(u * 0.89) * 4.52, sin(u * 1.42) * height)
			2:
				lane = Vector2(sin(u) * 3.61 + sin(t / 40.0) * 1.25, -sin(u * 0.98) * height)
			3:
				lane = Vector2(cos(u) * 4.65, sin(u) * height)
			4:
				lane = Vector2(sin(u) * 4.42, sin(u * 2.0) * height)
			_:
				lane = Vector2(sin(u * 1.24) * 4.02 + cos(u * 0.54), cos(u * 0.82) * height)
	return lane * Vector2(_sign, 1) * smoothstep(0.0, 34.0, t)


## In free flight, the pilot chooses the next section of the course. A buddy
## leads a gentle curve on its side of the sky. A blue ring crosses the lane.
## Four uncollected points ease into their new positions as the pilot passes.
func choose(gate: Target) -> void:
	if not free_flight or gate.fork < 0:
		return
	var side := signf(gate.lane.x)
	for item in targets:
		var step := roundi((item.distance - gate.distance) / 17.0)
		if step < 1 or step > 4 or item.collected:
			continue
		var f := float(step) / 4.0
		if gate.kind == BUDDY:
			item.destination = Vector2(side * (4.97 - f * f * 4.29), sin(f * PI) * 2.12)
		else:
			item.destination = Vector2(side * cos(PI * f) * 4.81, -sin(PI * f) * 1.48)
