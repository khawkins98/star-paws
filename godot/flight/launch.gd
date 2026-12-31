extends Control

## A live inspection of the ship the captain will actually fly. All three
## choices are optional and permanent until changed. Launch is always ready.
signal changed(gadget: int)
const Batch = preload("res://flight/batch.gd")
const Ship = preload("res://flight/ship.gd")
const Gadget = preload("res://flight/gadget.gd")
const UI = preload("res://ui/kit.gd")
var ship := Ship.new()
var gear := Gadget.new()
var view := SubViewport.new()
var plate := Node3D.new()
var tray := Node3D.new()
var keys: Array[Button] = []
var turn := .0
var default_yaw := PI - .62
var drag := false
var time := .0
var quiet := false
var index := 0
var lens := Camera3D.new()
var shine: MeshInstance3D
var fit: Control
var hero: TextureRect


func display(config: Dictionary) -> void:
	quiet = config.reduced
	index = config.gadget
	ship.configure(config)
	ship.in_flight = OS.has_feature("web")
	view.transparent_bg = true
	_fit_preview()
	get_viewport().size_changed.connect(_fit_preview)
	if not OS.has_feature("web"):
		view.msaa_3d = Viewport.MSAA_2X
	view.own_world_3d = true
	add_child(view)
	view.add_child(lens)
	lens.current = true
	lens.fov = 29.2
	lens.position = Vector3(0, 4.76, 8.48)
	lens.look_at(Vector3(0, -.144, 0))
	view.add_child(tray)
	view.add_child(plate)
	tray.add_child(ship)
	tray.add_child(gear)
	_deck()
	hero = UI.texture(self, Rect2(0, 41, 962, 580), view.get_texture(), false)
	hero.mouse_filter = Control.MOUSE_FILTER_STOP
	hero.mouse_default_cursor_shape = Control.CURSOR_DRAG
	hero.gui_input.connect(_spin)
	fit = UI.panel(self, Rect2(979, 87, 554, 468), Color("0a184df2"), Color("7cd8ff"), 34, 3)
	UI.label(fit, Rect2(12, 9, 530, 73), "Pick a power", 39, UI.GOLD, UI.TITLE)
	for i in Gadget.NAMES.size():
		var key := UI.button(
			fit,
			Rect2(22, 90 + i * 120, 509, 105),
			"",
			_select.bind(i),
			"",
			"blue",
			30,
			Gadget.NAMES[i] + ". " + Gadget.HELP[i]
		)
		key.tooltip_text = ""
		var icon := UI.icon(key, Rect2(27, 30, 44, 44), Gadget.SYMBOLS[i])
		icon.name = "Symbol"
		var nameplate := UI.label(
			key, Rect2(99, 5, 337, 47), Gadget.NAMES[i], 34, Color.WHITE, UI.TITLE, HORIZONTAL_ALIGNMENT_LEFT
		)
		nameplate.name = "Name"
		var body := UI.label(
			key, Rect2(99, 45, 389, 55), Gadget.HELP[i], 24, UI.PALE, UI.BOLD, HORIZONTAL_ALIGNMENT_LEFT, true
		)
		body.name = "Role"
		var tick := UI.icon(key, Rect2(449, 12, 35, 35), "CircleCheck", UI.INK)
		tick.name = "Tick"
		keys.append(key)
	_highlight()
	_pose(0.)
	UI.arrive(fit, 0., 21.)


func _fit_preview() -> void:
	# The layout uses 1600 × 900 design units even in small browser windows.
	var factor := clampf(get_screen_transform().get_scale().x, .35, 1.)
	view.size = Vector2i(Vector2(962, 580) * factor)
	if quiet:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _deck() -> void:
	var b := Batch.new(0)
	var pos := Vector3(0, -.878, 0)
	b.tube(0x26366e, pos, 2.735, 2.82, .22, Vector3.ZERO, .05, 64, true)
	b.tube(0x0d2156, pos + Vector3.UP * .127, 2.68, 2.67, .07, Vector3.ZERO, .08, 64, true)
	b.tube(0x29427b, pos + Vector3.UP * .17, 2.44, 2.46, .018, Vector3.ZERO, .06, 64, true)
	b.ring(0x4effff, pos + Vector3.UP * .113, 2.726, .038, Batch.Z_AXIS, .98, 64)
	b.ring(0x47c5ff, pos + Vector3.UP * .178, 2.427, .024, Batch.Z_AXIS, .96, 64)
	b.ring(0x3e68ae, pos + Vector3.UP * .183, 2.062, .018, Batch.Z_AXIS, .15, 64)
	b.ring(0x48cfff, pos + Vector3.UP * .184, .865, .026, Batch.Z_AXIS, .38, 48)
	for i in 12:
		var r := float(i) * TAU / 12.
		b.box(
			0x4c6bae,
			pos + Vector3(.0, .181, 2.257).rotated(Vector3.UP, r),
			Vector3(.065, .017, .302),
			Vector3(0, r, 0),
			.08
		)
		b.box(
			0xffc42c,
			pos + Vector3(0, .098, 2.756).rotated(Vector3.UP, r),
			Vector3(.408, .148, .157),
			Vector3(0, r, 0),
			.47,
			.026
		)
	var paint := Batch.material(0xa6efff, .0, .0, true)
	Batch.put(plate, b.mesh(paint))
	var shade := Batch.new()
	shade.orb(0x172b52, Vector3(0, -.678, 0), Vector3(1.448, .04, .925))
	shine = Batch.put(tray, shade.mesh(paint))


func _select(i: int) -> void:
	index = i
	changed.emit(i)
	_highlight()
	if not quiet:
		var show := create_tween()
		tray.scale = Vector3.ONE * .91
		show.tween_property(tray, "scale", Vector3.ONE, .25).set_trans(Tween.TRANS_BACK).set_ease(
			Tween.EASE_OUT
		)
	else:
		_pose(0.)


func _highlight() -> void:
	gear.choose(index, quiet)
	for i in keys.size():
		var key := keys[i]
		var on := index == i
		key.theme_type_variation = &"MintDeck" if on else &"BlueDeck"
		key.get_node("Symbol").modulate = UI.INK if on else UI.GOLD
		key.get_node("Tick").visible = on
		key.get_node("Name").add_theme_color_override("font_color", UI.INK if on else Color.WHITE)
		key.get_node("Role").add_theme_color_override("font_color", UI.INK if on else UI.PALE)


func _spin(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		drag = e.pressed
	elif e is InputEventMouseMotion and drag:
		turn += e.relative.x * .012
		_pose(0.)


func _pose(_dt: float) -> void:
	var phase := 0. if quiet else time
	ship.rotation.y = default_yaw + .313 * sin(phase * .81) + turn
	ship.position.y = .187 + .061 * sin(phase * 2.74)
	ship.rotation.z = cos(phase * 1.436) * .041 if not quiet else 0.
	gear.advance(ship, phase, 0., true)
	plate.rotation.y = phase * .165
	shine.rotation.y = ship.rotation.y
	if quiet:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _process(delta: float) -> void:
	if not quiet:
		time += minf(delta, .11)
		_pose(delta)
