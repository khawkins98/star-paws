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


func aim(step: float, walking: bool, project: bool, level: int, hero: Vector3, snap := false) -> void:
	var blend := 1. if snap or quiet else 1. - exp(-step * 11.)
	var base_yaw := .253 if walking else .314 if project else .338
	var angle := base_yaw + QUARTER * side
	var inclination := -.421 if walking else -.772 if project else -.683
	yaw = lerp_angle(yaw, angle, blend)
	pitch = lerpf(pitch, inclination, blend)
	rotation = Vector3(pitch, yaw, 0)
	if walking:
		var just_arrived := projection != Camera3D.PROJECTION_PERSPECTIVE
		projection = Camera3D.PROJECTION_PERSPECTIVE
		if just_arrived:
			fov = 15.
		fov = lerpf(fov, 55., blend)
		var survey := project and layers >= 2
		var aim_at := hero + Y * (2.12 if survey else 1.068) + Vector3(0, 0, -1.89).rotated(Y, yaw)
		focus = focus.lerp(aim_at, blend)
		var depth := clampf((8.58 if survey else 5.83) / zoom, 4.78, 10.) / tan(deg_to_rad(fov * .5))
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
