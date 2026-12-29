extends Camera3D
## Equal-size targets when building. An over-the-shoulder view for visits.
const Plot = preload("res://haven/settlement.gd")
const QUARTER := PI * .5
const Y := Vector3.UP
var side := 0
var zoom := 1.
var centre := Vector3.ZERO
var quiet := false
var focus := Vector3.ZERO
var yaw := .338
var pitch := -.694
var layers := 0
var landmarks: Array[Vector3] = []
var trail_pitch := -.56


func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	near = .11
	far = 194.
	current = true


func orbit(direction: int) -> void:
	side = posmod(side + direction, 4)


func reset() -> void:
	side = 0
	zoom = 1.
	centre = Vector3.ZERO


func pan(delta: Vector2) -> void:
	var pixel := size / get_viewport().get_visible_rect().size.y
	var shift := Vector3(-delta.x, 0, -delta.y / maxf(.28, -sin(pitch))) * pixel
	centre = (centre + shift.rotated(Y, yaw)).limit_length(14.)


func frame_project(key: String, points: Array[Vector3]) -> void:
	landmarks = points
	match key:
		"gate", "steps", "twins":
			trail_pitch = -.414
		"picnic":
			trail_pitch = -.94
		"mirror":
			trail_pitch = -.68
		_:
			trail_pitch = -.55


func _composition(tangent: float) -> Vector3:
	# Solve for the tightest perspective shot that leaves room for the
	# controls at all four edges. Closer objects need a wider margin.
	var limits := Vector2(1.105, .648) * tangent
	var high := Vector2(-INF, -INF)
	var low := Vector2(INF, INF)
	var axes := transform.basis.transposed()
	for mark in landmarks:
		var here: Vector3 = axes * mark
		var plane := Vector2(here.x, here.y)
		high = high.max(plane + limits * here.z)
		low = low.min(plane - limits * here.z)
	var pivot := (high + low) * .5
	var gaps := (high - low) * .5 / limits
	return Vector3(pivot.x, pivot.y, maxf(maxf(gaps.x, gaps.y), 6.28 / tangent))


func aim(step: float, walking: bool, project: bool, level: int, hero: Vector3, snap := false) -> void:
	var blend := 1. if snap or quiet else 1. - exp(-step * 11.)
	var base_yaw := .253 if walking else .314 if project else .338
	var angle := base_yaw + QUARTER * side
	var inclination := -.421 if walking else -.772 if project else -.683
	var framed := 0.
	if walking and not landmarks.is_empty():
		# Stay on the whole project while playing the trail. Move back
		# behind Pip when the player zooms in or leaves to explore.
		var beyond := (maxf(absf(hero.x), absf(hero.z)) - 7.42) / 3.6
		framed = 1. - clampf(maxf(beyond, (zoom - 1.) / .56), 0., 1.)
		inclination = lerpf(inclination, trail_pitch, framed)
	yaw = lerp_angle(yaw, angle, blend)
	pitch = lerpf(pitch, inclination, blend)
	rotation = Vector3(pitch, yaw, 0)
	if walking:
		var just_arrived := projection != Camera3D.PROJECTION_PERSPECTIVE
		projection = Camera3D.PROJECTION_PERSPECTIVE
		if just_arrived:
			fov = 15.
		fov = lerpf(fov, lerpf(55., 38., framed), blend)
		var survey := project and layers >= 2
		var aim_at := hero + Y * (2.12 if survey else 1.068) + Vector3(0, 0, -1.89).rotated(Y, yaw)
		var tangent := tan(deg_to_rad(fov * .5))
		var depth := clampf((8.58 if survey else 5.83) / zoom, 4.78, 10.) / tangent
		if framed > 0.:
			var shot := _composition(tangent)
			aim_at = aim_at.lerp(transform.basis * Vector3(shot.x, shot.y, 0), framed)
			depth = lerpf(depth, shot.z / zoom, framed)
		focus = focus.lerp(aim_at, blend)
		position = focus + transform.basis.z * depth
		return
	if projection != Camera3D.PROJECTION_ORTHOGONAL:
		projection = Camera3D.PROJECTION_ORTHOGONAL
		size = 18.
	var span := (26.4 if project else 39.5) / zoom
	if not walking and level > 0:
		span += minf(4.5, level * .875)
	size = lerpf(size, span, blend)
	var target := centre - Y * span * .078
	target += Y * maxi(0, level) * Plot.SIDE
	if project and level < 0:
		target += Y * 1.84
	focus = focus.lerp(target, blend)
	position = focus + transform.basis.z * 55.
