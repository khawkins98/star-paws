extends RefCounted

## Shared cockpit theme. Screen scenes supply text, illustrations and actions.
const Tile := preload("res://ui/tile.tscn")
const Frame := preload("res://ui/frame.tscn")
const Copy := preload("res://ui/type.tscn")
const ImageView := preload("res://ui/illustration.tscn")
const View := preload("res://ui/view.tscn")
const BODY := preload("res://assets/fonts/body.ttf")
const BOLD := preload("res://assets/fonts/bold.ttf")
const TITLE := preload("res://assets/fonts/title.ttf")
const NAVY := Color("0d1d50fa")
const LINE := Color("6088da")
const GOLD := Color("ffdc52")
const MINT := Color("6cf5ed")
const PALE := Color("c1daff")
const INK := Color("102054")
const SCREEN := Rect2(0, 0, 1600, 900)
const SWATCH := {
	"blue": ["2449a6", "91c4ff", "112963", "ffffff"],
	"dark": ["11245aee", "5984d5", "06163e", "ffffff"],
	"gold": ["ffdb44", "fff599", "cf6612", "211e50"],
	"mint": ["5ef3d5", "bafff7", "117991", "032c4a"],
	"violet": ["713cc7", "d1acff", "351f80", "ffffff"],
	"clear": ["00000000", "00000000", "00000000", "ffffff"],
	"dim": ["182d5c", "375386", "102147", "a9ccf9"]
}
static var reduced: bool = false
static var pad: bool = false
static var controller: bool = false
static var skin: Theme
static var paintings: Dictionary[String,Texture2D] = {}
static var glyphs: Dictionary[String,Texture2D] = {}
static var audio: Callable


static func shape(
	fill: Color, edge: Color, radius: int, stroke: int = 3, depth: int = 0, lip: Color = Color("030e36b8")
) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_corner_radius_all(radius)
	box.set_border_width_all(stroke)
	box.corner_detail = 12
	box.set_content_margin_all(0)
	box.shadow_color = lip
	box.shadow_size = 1 if depth else 0
	box.shadow_offset = Vector2(0, depth)
	return box


static func theme() -> Theme:
	if skin:
		return skin
	skin = Theme.new()
	skin.default_font = BODY
	skin.default_font_size = 30
	for key: String in SWATCH:
		var variant := StringName(key.capitalize() + "Deck")
		var palette: Array = SWATCH[key]
		var clear := key == "clear"
		var fg := Color(palette[0])
		var edge := Color(palette[1])
		var lip := Color(palette[2])
		var hover := Color(0.7, 0.9, 1, 0.11) if clear else fg.lightened(0.13)
		var focus_box := shape(Color.TRANSPARENT, Color("fffacedf"), 34, 5)
		focus_box.set_expand_margin_all(5)
		focus_box.draw_center = false
		skin.set_type_variation(variant, "Button")
		skin.set_stylebox("normal", variant, shape(fg, edge, 29, 3, 6, lip))
		skin.set_stylebox("hover", variant, shape(hover, edge.lightened(0.5), 29, 3, 6, lip))
		skin.set_stylebox("pressed", variant, shape(hover.darkened(0.1), edge, 29, 3, 2, lip))
		skin.set_stylebox("focus", variant, focus_box)
		skin.set_stylebox("disabled", variant, shape(fg.darkened(0.3), edge.darkened(0.38), 29, 2))
	return skin


static func clear(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


static func focus(btn: Control) -> void:
	if btn and btn.is_inside_tree() and btn.focus_mode != Control.FOCUS_NONE:
		btn.grab_focus(not pad)


static func mount(parent: Node, item: Control, rect: Rect2) -> void:
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	item.position = rect.position
	item.size = rect.size
	item.pivot_offset_ratio = Vector2(0.5, 0.5)


static func view(parent: Node) -> Control:
	var item: Control = View.instantiate()
	parent.add_child(item)
	return item


static func panel(
	parent: Node, rect: Rect2, fill: Color = NAVY, edge: Color = LINE, radius: int = 28, stroke: int = 3
) -> Panel:
	var frame: Panel = Frame.instantiate()
	frame.add_theme_stylebox_override("panel", shape(fill, edge, radius, stroke, 6 if stroke else 0))
	mount(parent, frame, rect)
	return frame


static func label(
	parent: Node,
	rect: Rect2,
	text: String,
	px: int = 32,
	colour: Color = Color.WHITE,
	font: Font = BODY,
	align: int = HORIZONTAL_ALIGNMENT_CENTER,
	wrap: bool = false
) -> Label:
	var item: Label = Copy.instantiate()
	item.text = text
	item.horizontal_alignment = align
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", font)
	item.add_theme_font_size_override("font_size", px)
	item.add_theme_color_override("font_color", colour)
	item.add_theme_constant_override("line_spacing", -3)
	item.resize_font_to_fit = true
	item.minimum_font_size = mini(px, 18)
	item.maximum_font_size = px
	if wrap:
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mount(parent, item, rect)
	return item


static func texture(parent: Node, rect: Rect2, res: Texture2D, cover: bool) -> TextureRect:
	var img: TextureRect = ImageView.instantiate()
	img.texture = res
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)
	mount(parent, img, rect)
	return img


static func art(parent: Node, rect: Rect2, key: String, cover: bool = false) -> TextureRect:
	# Keep just the recently seen paintings alive between adjacent activities.
	var resource := paintings.get(key) as Texture2D
	if resource:
		paintings.erase(key)
	else:
		resource = load("res://assets/art/%s.webp" % key)
	if paintings.size() >= 12:
		paintings.erase(paintings.keys()[0])
	paintings[key] = resource
	return texture(parent, rect, resource, cover)


static func icon(parent: Node, rect: Rect2, key: String, colour: Color = Color.WHITE) -> TextureRect:
	if not glyphs.has(key):
		glyphs[key] = load("res://assets/icons/%s.svg" % key)
	var img := texture(parent, rect, glyphs[key], false)
	img.modulate = colour
	return img


static func button(
	parent: Node,
	rect: Rect2,
	title: String,
	action: Callable,
	symbol: String = "",
	style: String = "blue",
	px: int = 34,
	alt: String = ""
) -> Button:
	var btn: Button = Tile.instantiate()
	btn.theme = theme()
	btn.theme_type_variation = StringName(style.capitalize() + "Deck")
	btn.accessibility_name = alt if not alt.is_empty() else title
	if title.is_empty() and alt:
		btn.tooltip_text = alt
	var ink := Color(SWATCH[style][3])
	mount(parent, btn, rect)
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var w := rect.size.x
	var h := rect.size.y
	var side := minf(h * 0.54, minf(px * 1.12, w * 0.6))
	var gap := 12.0 if title and symbol else 0.0
	var left := side + gap if symbol else 0.0
	var fit := minf(TITLE.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x, w - left - 26)
	if symbol:
		icon(btn, Rect2((w - fit - gap - side) / 2, (h - side) / 2, side, side), symbol, ink)
	if title:
		var txt := label(btn, Rect2((w - fit + left) / 2 - 2, 0, fit + 4, h), title, px, ink, TITLE)
		txt.name = "Caption"
	btn.pressed.connect(
		func() -> void:
			if audio.is_valid():
				audio.call("click")
			if action.is_valid():
				action.call()
	)
	btn.mouse_entered.connect(_tilt.bind(btn, 1.027))
	btn.mouse_exited.connect(_tilt.bind(btn, 1.0))
	btn.button_down.connect(_tilt.bind(btn, 0.96))
	btn.button_up.connect(_tilt.bind(btn, 1.0))
	return btn


static func _tilt(btn: Button, speed: float) -> void:
	if not btn.is_inside_tree() or reduced or btn.disabled:
		return
	if speed > 1. and btn.has_meta(&"waiting_for_pointer"):
		return
	if btn.has_meta(&"wiggle"):
		var old: Tween = btn.get_meta(&"wiggle")
		old.kill()
	var tween := btn.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2.ONE * speed, 0.09)
	btn.set_meta(&"wiggle", tween)


static func arrive(item: Control, wait: float = 0.0, drop: float = 26) -> void:
	if reduced:
		return
	item.offset_transform_enabled = true
	item.offset_transform_position.y = drop
	item.modulate.a = 0.0
	var tween := item.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(item, "offset_transform_position:y", 0.0, 0.38).set_delay(wait)
	tween.tween_property(item, "modulate:a", 1.0, 0.23).set_delay(wait)


static func float_icon(item: Control, rise: float = 9) -> void:
	if reduced:
		return
	var loop := item.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	loop.tween_property(item, "position:y", item.position.y - rise, 1.8)
	loop.tween_property(item, "position:y", item.position.y, 1.8)


static func sparkle(parent: Node, burst: bool = false) -> void:
	if not reduced:
		var dust := preload("res://ui/sparks.gd").new()
		dust.burst = burst
		parent.add_child(dust)


static func card(
	parent: Node, rect: Rect2, picture: String, edge: Color = LINE, radius: float = 30, dark: float = 0.98
) -> TextureRect:
	var img := art(parent, rect, picture, true)
	var material := ShaderMaterial.new()
	material.shader = preload("res://ui/postcard.gdshader")
	material.set_shader_parameter("card_size", rect.size)
	material.set_shader_parameter("rim", edge)
	material.set_shader_parameter("radius", radius)
	material.set_shader_parameter("darken", dark)
	img.material = material
	return img


static func backdrop(parent: Node, picture: String, dim: float = 0.68) -> TextureRect:
	var bg := art(parent, SCREEN, picture, true)
	if dim > 0:
		panel(parent, SCREEN, Color(0.012, 0.038, 0.162, dim), Color.TRANSPARENT, 0, 0)
	sparkle(parent)
	return bg
