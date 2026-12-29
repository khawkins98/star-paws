extends RefCounted
const Kit = preload("res://world/kit.gd")
const SkyShader = preload("res://world/sky.gdshader")

## Palette slots are zenith, day, horizon, valley, turf, island lip,
## stone, foliage, bloom, primary landmark accent, and night strength.
const ROWS = [
	[
		"Skygrove",
		"1134aa",
		"40c4ff",
		"fff2c7",
		"a0caff",
		"82d840",
		"336d55",
		"666ba4",
		"048865",
		"ffd41a",
		"29e7ee",
		0.0
	],
	[
		"Ember Canyon",
		"581687",
		"fb6887",
		"ffcf88",
		"b74c86",
		"ffb152",
		"be4e49",
		"934550",
		"56b584",
		"ff5440",
		"35efff",
		0.0
	],
	[
		"Frostfall",
		"040c41",
		"2c3998",
		"7abfff",
		"3a2f86",
		"d9ffff",
		"66ccff",
		"6878ba",
		"167eac",
		"c779ff",
		"4afffb",
		.78
	],
	[
		"Cargo Docks",
		"180a55",
		"433eac",
		"ffaeaa",
		"5a58b5",
		"94bdcd",
		"386a99",
		"3f4778",
		"40a4bc",
		"ff9741",
		"37e8fb",
		.3
	],
	[
		"Comet Café",
		"36174d",
		"b13c8a",
		"ffcea2",
		"83308c",
		"ffcbac",
		"d27577",
		"964975",
		"3dc58a",
		"ff3659",
		"ffbd28",
		.13
	],
	[
		"Festival Express",
		"090a3e",
		"651c99",
		"f691c1",
		"421d86",
		"bfa6da",
		"4e518c",
		"533378",
		"4297bf",
		"ff6381",
		"ffcd37",
		.57
	],
	[
		"Forest Radio",
		"060f3f",
		"0c497d",
		"27b9cf",
		"183670",
		"438756",
		"274c68",
		"2a4072",
		"176d76",
		"ec60fc",
		"69fbf2",
		.65
	],
	[
		"Echo Caves",
		"090732",
		"302583",
		"ad4af2",
		"281372",
		"8569b5",
		"484395",
		"393862",
		"238692",
		"ff5eb6",
		"42ffff",
		.53
	],
	[
		"Frostfall Station",
		"0d1149",
		"4949a5",
		"dfacff",
		"3242a2",
		"cffaff",
		"6bcbde",
		"515ca2",
		"5a82af",
		"949aff",
		"ffcf43",
		.62
	],
	[
		"Tidepool Wharf",
		"004db8",
		"40d9ff",
		"fff4c2",
		"24bfc8",
		"ffe0a2",
		"ed9445",
		"4d7795",
		"28af9b",
		"ff6553",
		"ffd335",
		0.
	],
	[
		"Gear Reef",
		"03266a",
		"1586ab",
		"91ffe4",
		"155da4",
		"51cbb5",
		"358998",
		"354793",
		"14a88f",
		"ff6077",
		"ffa828",
		.21
	],
	[
		"Storm Spire",
		"0e1346",
		"303b92",
		"ffc698",
		"5258b1",
		"8ea6c7",
		"4d76a2",
		"515480",
		"17768c",
		"5dccff",
		"ffd745",
		.47
	],
	[
		"Canopy Bridge",
		"005f9d",
		"24c6e7",
		"ffefa0",
		"33a2a3",
		"bcdb53",
		"429452",
		"726453",
		"238b59",
		"ff328d",
		"ffa838",
		.01
	],
	[
		"Ink River",
		"270c52",
		"8817a1",
		"ff95af",
		"441692",
		"8daf9e",
		"594699",
		"4a2d84",
		"317a8d",
		"fc9ddd",
		"74ffff",
		.38
	],
	[
		"Starlight Archive",
		"0a073b",
		"413080",
		"d28dff",
		"2e3096",
		"afa7d8",
		"7353ae",
		"445290",
		"348482",
		"ffd446",
		"fdb347",
		.56
	],
	[
		"Sunforge",
		"54114a",
		"e6552f",
		"ffc87a",
		"883d67",
		"bb7767",
		"883e4a",
		"502b63",
		"3085a1",
		"ff9759",
		"ffdb56",
		.17
	],
	[
		"Mirror Vale",
		"0f2673",
		"2b8ab7",
		"a8ffd4",
		"6087cf",
		"a4f2e6",
		"5cafca",
		"6986ba",
		"118ab2",
		"fa8dd4",
		"b999ff",
		.17
	],
	[
		"Aurora Gate",
		"010d39",
		"293aa7",
		"55e6f4",
		"4d338a",
		"cbeafd",
		"6eb6f0",
		"603a98",
		"477fa5",
		"e1ceff",
		"f9c960",
		.98
	],
]
var title: String
var id: int
var leg: int
var episode: int
var zone: int
var night: float
var turf: Color
var trim: Color
var rock: Color
var leaf: Color
var bloom: Color
var accent: Color
var mist: Color
var sky: ShaderMaterial
var reduced: bool
var k: Kit
var weather := preload("res://world/weather.gd").new()


func setup(kit: Kit, host: Node3D, cfg: Dictionary) -> void:
	k = kit
	episode = int(cfg.get("episode", 0))
	zone = int(cfg.get("zone", 0))
	leg = int(cfg.get("leg", 0))
	reduced = cfg.get("reduced", false)
	id = episode * 3 + zone
	var colors: Array = ROWS[id]
	title = colors[0]
	turf = Color(colors[5])
	trim = Color(colors[6])
	rock = Color(colors[7])
	leaf = Color(colors[8])
	bloom = Color(colors[9])
	accent = Color(colors[10])
	night = colors[11]
	mist = Color(colors[3]).lerp(Color(colors[4]), .36)
	k.lighting(mist, night)

	sky = ShaderMaterial.new()
	sky.shader = SkyShader
	for i in 4:
		tint(["zenith", "day", "mist", "sea"][i], Color(colors[1 + i]))
	tint("planet", [Color("ffdc86"), Color("c0ffe4"), Color("ffd2ff")][(id + leg) % 3])
	tint("band", [Color("ed607e"), Color("0f92c6"), Color("b360e4")][(id + leg) % 3])
	sky.set_shader_parameter("night", night)
	sky.set_shader_parameter("sign_x", 1. if leg != 1 else -1.)
	sky.render_priority = -127
	var quad := QuadMesh.new()
	quad.size = Vector2(2., 2.)
	var plate := MeshInstance3D.new()
	plate.mesh = quad
	plate.material_override = sky
	plate.extra_cull_margin = 256.
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(plate)
	weather.build(host, id, reduced, k.lite)


func tint(key: String, value: Color) -> void:
	sky.set_shader_parameter(key, Vector3(value.r, value.g, value.b))


func update_camera(cam: Camera3D, time: float) -> void:
	weather.tick(time)
	sky.set_shader_parameter("time", 0. if reduced else time)
	sky.set_shader_parameter(
		"drift", Vector2(cam.position.x * .003, (cam.position.z * .0007 + cam.rotation.x + .35) * -.62)
	)
