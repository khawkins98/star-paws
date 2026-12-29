extends Node

## Streams are local. Music transitions live in the interactive stream itself.
const TRACKS := ["theme.mp3", "flight.mp3", "outdoors.ogg", "tides.ogg", "books.ogg", "moths.ogg"]
# Duration, starting and ending frequency, filtered air, gain.
const SOUNDS := {
	"click": [.068, 490, 710, .07, .17],
	"jump": [.28, 205, 565, .11, .21],
	"land": [.14, 155, 68, .4, .21],
	"glide": [.47, 105, 179, .48, .105],
	"boost": [.69, 128, 335, .38, .185],
	"magnet": [.54, 198, 875, .26, .16],
	"spring": [.35, 134, 637, .06, .22],
	"spark": [.27, 1140, 1760, .025, .17],
	"win": [.74, 436, 1150, .045, .2],
	"place": [.14, 296, 645, .02, .22],
	"bridge": [.89, 66, 280, .33, .23],
	"undo": [.12, 630, 360, .025, .16],
	"portal": [1.25, 189, 680, .57, .2],
	"clear": [.25, 560, 180, .5, .17],
	"trade": [.33, 300, 900, .15, .13],
	"rail": [.115, 187, 69, .74, .116],
	"whistle": [.81, 505, 810, .27, .146],
	"secret": [.53, 614, 1415, .025, .18],
	"ready": [.2, 470, 650, .05, .135]
}
var streams: Dictionary = {}
var recordings := preload("res://game/recordings.gd").new()
var players: Array[AudioStreamPlayer] = []
var channel := 0
var voice: AudioStreamPlayer
var music: AudioStreamPlayer
var track := -1
var opts: Dictionary
var duck := 0.0
var effects_bus := -1
var last_spark := 0


func _ready() -> void:
	for bus: String in ["Score", "Crew", "Effects"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	voice = _player("Crew")
	music = _player("Score")
	effects_bus = AudioServer.get_bus_index("Effects")
	for i in 9:
		players.append(_player("Effects"))
	for key: String in SOUNDS:
		streams[key] = _make(SOUNDS[key])
	var group := AudioStreamInteractive.new()
	group.clip_count = TRACKS.size()
	for i in TRACKS.size():
		group.set_clip_name(i, TRACKS[i].get_basename())
		group.set_clip_stream(i, load("res://assets/audio/" + TRACKS[i]))
	group.add_transition(
		AudioStreamInteractive.CLIP_ANY,
		AudioStreamInteractive.CLIP_ANY,
		AudioStreamInteractive.TRANSITION_FROM_TIME_IMMEDIATE,
		AudioStreamInteractive.TRANSITION_TO_TIME_START,
		AudioStreamInteractive.FADE_CROSS,
		0.68
	)
	music.stream = group
	music.volume_db = -6
	voice.volume_db = -0.5


func _player(bus: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(player)
	return player


func apply(options: Dictionary) -> void:
	opts = options
	for key: String in ["Score", "Crew", "Effects"]:
		var type: String = {"Score": "music", "Crew": "voice", "Effects": "effects"}[key]
		AudioServer.set_bus_mute(AudioServer.get_bus_index(key), options.mute or not options[type])
	if not opts.voice or opts.mute:
		voice.stop()


func _process(delta: float) -> void:
	duck = move_toward(duck, 1.0 if voice.playing else 0.0, delta * (7.0 if voice.playing else 1.65))
	music.volume_db = -6.5 - duck * 11.5 - (4.0 if get_tree().paused else 0.0)
	# The first syllable of an action often starts with its sound effect.
	AudioServer.set_bus_volume_db(effects_bus, -7.0 if voice.playing else -7.0 * duck)


func score(next: int) -> void:
	if DisplayServer.get_name() == "headless" and not "--mix" in OS.get_cmdline_user_args():
		return
	if next == track and music.playing:
		return
	track = next
	if not music.playing:
		music.stream.initial_clip = next
		music.play()
	else:
		var playback := music.get_stream_playback() as AudioStreamPlaybackInteractive
		if playback:
			playback.switch_to_clip(next)


func speak(cue: int) -> void:
	voice.stop()
	voice.stream_paused = false
	if cue <= 0 or opts.mute or not opts.voice:
		return
	var file := "res://assets/audio/pip/%d.mp3" % cue
	if ResourceLoader.exists(file):
		voice.stream = load(file)
		voice.play()


func narrate(key: String) -> AudioStreamPlayer:
	if key.begins_with("read-"):
		speak(0)
		if opts.mute or not opts.voice:
			return null
		var line := recordings.reading(key)
		if not line:
			return null
		voice.stream = line
		voice.play()
		return voice
	return _recording("lessons", key)


func spell(word: String) -> AudioStreamPlayer:
	return _recording("words", word.replace("’", ""))


# Use one interruptible Crew player for all recorded speech. A quick replay,
# a different clue or a scene change must cancel the previous line immediately.
func _recording(folder: String, key: String) -> AudioStreamPlayer:
	speak(0)
	if opts.mute or not opts.voice or key.is_empty():
		return null
	var path := "res://assets/audio/%s/%s.mp3" % [folder, key]
	if not ResourceLoader.exists(path):
		return null
	voice.stream = load(path)
	voice.play()
	return voice


func stage_line(id: int, line: int) -> void:
	speak(0)
	if opts.mute or not opts.voice or line < 0:
		return
	var file := "res://assets/audio/plays/%02d-%d.mp3" % [id, line]
	if ResourceLoader.exists(file):
		voice.stream = load(file)
		voice.play()


func hold_line(paused: bool) -> void:
	voice.stream_paused = paused


func fx(key: String) -> void:
	if key not in streams or opts.get("mute", false) or not opts.get("effects", true):
		return
	if key == "spark":
		if Time.get_ticks_msec() - last_spark < 85:
			return
		last_spark = Time.get_ticks_msec()
	var step := players[channel]
	channel = (channel + 1) % players.size()
	step.stream = streams[key]
	step.pitch_scale = randf_range(.94, 1.06)
	step.play()


static func _make(values: Array) -> AudioStreamWAV:
	const RATE := 24000
	var count := roundi(values[0] * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase := 0.0
	var air := 0.0
	for i in count:
		var t := float(i) / count
		var envelope := minf(1.0, t * 24) * pow(1.0 - t, 1.45)
		phase += TAU * lerpf(values[1], values[2], t * (2 - t)) / RATE
		air = air * 0.81 + randf_range(-0.19, 0.19)
		var pulse := sin(phase) + sin(phase * 2.013) * 0.22 + sin(phase * 2.985) * 0.1
		var value := envelope * lerpf(pulse, air * 3.0, values[3]) * float(values[4])
		bytes.encode_s16(i * 2, roundi(clampf(value, -1, 1) * 32760))
	var sample := AudioStreamWAV.new()
	sample.mix_rate = RATE
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.data = bytes
	return sample


func quiet() -> void:
	for child in get_children():
		if child is AudioStreamPlayer:
			child.stop()
			child.stream = null


func _exit_tree() -> void:
	quiet()
