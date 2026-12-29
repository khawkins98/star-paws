extends Control

## Two real 3D performers. The wooden proscenium stays fixed behind them.
const Friend := preload("res://world/companion.gd")
const Props := preload("res://theatre/props.gd")
const Encore := preload("res://theatre/encore.gd")
const Kit := preload("res://world/kit.gd")
const UI := preload("res://ui/kit.gd")
const Blocking := preload("res://theatre/blocking.gd")
const FLOOR := -1.32
const PIXELS := 188.
const CENTRE := Vector2(800, 345)
const GOLD := Color("ffe780")
const ICE := Color("a6fffa")
var lens: Camera3D
var viewport: SubViewport
var puppets: Array[Node3D] = []
var shadows: Array[Node3D] = []
var view: TextureRect
var path_layer: Control
var cue := ""
var ending := 0
var encore: Encore
var elapsed := 1.
var lighting := ShaderMaterial.new()
var trails: Array[Vector2] = []
var selected := -1
var focus_point := Vector2.ZERO
var ink: Control


func _build_cast(id: int, resolution: Vector2i, still: bool) -> void:
	viewport = SubViewport.new()
	viewport.size = resolution
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	add_child(viewport)
	lens = Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 690. / PIXELS
	lens.position = Vector3(0, 0, 6)
	viewport.add_child(lens)
	lens.make_current()
	var friend := Friend.new()
	friend.configure(Friend.IDS[id], still)
	puppets = [friend, Props.new().make(id)]
	var k := Kit.new()
	for puppet in puppets:
		var shadow := Node3D.new()
		shadow.rotation.x = .27
		k.shadow(Vector3.ZERO, 1.14, .65, .78, Color("601b21"))
		k.flush(shadow)
		viewport.add_child(shadow)
		shadows.append(shadow)
		viewport.add_child(puppet)
	encore = Encore.new()
	viewport.add_child(encore)
	encore.prepare(id, friend, puppets[1])


## A single tiny render of an ending, shared by every matching shelf card.
## This uses the same actors and timing as the real stage, with no animation.
func postcard(id: int, pick: int) -> Texture2D:
	set_process(false)
	_build_cast(id, Vector2i(320, 180), true)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	lens.size = 3.64
	cue = "curtain"
	encore.set_cue(cue, pick)
	_place_cast(1.)
	return viewport.get_texture()


func prepare(id: int) -> void:
	_build_cast(id, Vector2i(1280, 552), UI.reduced)
	lighting.shader = preload("res://theatre/footlights.gdshader")
	var light := ColorRect.new()
	UI.mount(self, light, Rect2(0, 0, 1600, 690))
	light.material = lighting
	# Keep the trick behind the puppets in playback so the path never
	# cuts across a face. Sketch mode has its own layer above the actors.
	path_layer = UI.view(self)
	view = UI.texture(self, Rect2(0, 0, 1600, 690), viewport.get_texture(), false)
	ink = UI.view(self)
	ink.draw.connect(_glitter)
	_pose()
	set_process(not UI.reduced)


func curtain(last_pick: int) -> void:
	ending = last_pick
	play("curtain")


func play(verb: String) -> void:
	cue = verb
	encore.set_cue(cue, ending)
	elapsed = 0.
	trails.clear()
	_pose()


func _process(dt: float) -> void:
	if elapsed >= 1. and trails.is_empty():
		return
	elapsed = minf(1., elapsed + dt / Blocking.ACT_TIME)
	_pose()


func _place_cast(finish: float) -> void:
	encore.pose(finish, cue)
	for i in 2:
		var puppet := puppets[i]
		if encore.visible:
			Blocking.apply(puppet, i, "", 1., true)
			encore.actor(puppet, i, finish)
		else:
			Blocking.apply(puppet, i, cue, elapsed, UI.reduced)
		var point := puppet.position
		if i == selected:
			puppet.scale *= lerpf(.76, .44, smoothstep(458., 565., focus_point.y))
			point.z = 1.5
			point.x = (focus_point.x - CENTRE.x) / PIXELS
			point.y = (CENTRE.y - focus_point.y) / PIXELS
			puppet.position = point
		var shade := shadows[i]
		shade.position = Vector3(point.x, FLOOR, 0.)
		var height := clampf((point.y - FLOOR) * .15, 0., .5)
		shade.scale = Vector3.ONE * (1. - height) * minf(1., puppet.scale.y)
		shade.scale.y = 1.


func _pose() -> void:
	_place_cast(1. if UI.reduced else elapsed)
	if not UI.reduced and elapsed < .8 and cue and selected < 0:
		var i := 1 if cue in Blocking.TOYS else 0
		var point := _point(i)
		if trails.is_empty() or point.distance_to(trails.back()) > 14.:
			trails.append(point)
			if trails.size() > 24:
				trails.pop_front()
	elif not trails.is_empty():
		trails.pop_front()
	var a := .72 if UI.reduced else sin(PI * elapsed)
	var power := Vector2(.33, .33)
	if encore.visible:
		power += Vector2.ONE * (.31 + .14 * a)
	if cue in Blocking.LEADS or cue in Blocking.DUETS:
		power.x += a
	if cue in Blocking.TOYS or cue in Blocking.DUETS:
		power.y += a
	lighting.set_shader_parameter("left", _point(0))
	lighting.set_shader_parameter("right", _point(1))
	lighting.set_shader_parameter("power", power)
	queue_redraw()
	ink.queue_redraw()


func _point(i: int) -> Vector2:
	var where := puppets[i].position
	return CENTRE + Vector2(where.x, -where.y) * PIXELS


func _draw() -> void:
	if puppets.is_empty():
		return
	for i in 2:
		var spot := _point(i)
		var active := (
			elapsed < 1
			and (
				(i == 0 and cue in Blocking.LEADS)
				or (i == 1 and cue in Blocking.TOYS)
				or cue in Blocking.DUETS
			)
		)
		var base := GOLD if i == 0 else ICE
		if active and (UI.reduced or cue == "shine"):
			draw_arc(spot, 157, 0., TAU, 60, Color(base, .6), 3., true)
			for j in 10:
				_star(self, spot + Vector2(168, 0).rotated(j * TAU / 10.), 7., base)


static func _star(host: Control, at: Vector2, s: float, c: Color) -> void:
	# Subpixel tips collapse to the same point during the final fade.
	if s < 1.:
		return
	var shape := PackedVector2Array()
	for i in 8:
		shape.append(at + Vector2.UP.rotated(i * TAU / 8.) * s * (.33 if i % 2 else 1.))
	host.draw_colored_polygon(shape, c)


func _glitter() -> void:
	if UI.reduced or not cue or cue == "teeter":
		return
	var amount := sin(PI * elapsed)
	if amount <= .002:
		return
	for i in trails.size():
		var p := trails[i] + Vector2(0, 99 + sin(i * 1.22) * 23)
		_star(ink, p, (5. + i * .25) * amount, Color(GOLD, amount * .65))
	for i in 2:
		if i == 0 and cue in Blocking.TOYS or i == 1 and cue in Blocking.LEADS:
			continue
		var centre := _point(i)
		var base := ICE if i else GOLD
		for j in 17:
			var u := fposmod(elapsed * 1.58 + float(j) * .62, 1.)
			var angle := j * TAU / 17. + elapsed
			var offset := Vector2(114 + 119 * u, 0.).rotated(angle)
			offset.y = offset.y * .74 - 45. * u
			var amount_here := amount * sin(u * PI)
			if amount_here < .04:
				continue
			_star(ink, centre + offset, amount_here * 13., Color(base, amount_here))


func move_to(i: int, local_point: Vector2) -> void:
	selected = i
	focus_point = local_point
	_pose()


func release() -> void:
	selected = -1
	_pose()
