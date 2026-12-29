extends SceneTree

## Run normally to verify the audio map. To play every line through the actual
## Godot mixer in real time, omit --fixed-fps and pass -- --mix. Optional
## --takes=/existing/folder writes one WAV of the game's output per play.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const Scripts := preload("res://theatre/scripts.gd")
var checks := 0
var failures := 0
var longest := 0.
var total := 0.
var capture: AudioEffectRecord
var game: Node
var live := false
var takes := ""
var cursor := -1
var expected := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--mix":
			live = true
		if arg.begins_with("--takes="):
			takes = arg.trim_prefix("--takes=")
	exercise.call_deferred()


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL. " + label)
		if failures >= 4:
			quit(1)


func _test_rows() -> void:
	for i in Scripts.PLAYS.size():
		var seen := {}
		for s in 8:
			var bits := [s & 1, (s >> 1) & 1, (s >> 2) & 1]
			var lines := Scripts.script(i, bits)
			for j in 5:
				var number := Scripts.voice_line(j, bits)
				_check(seen.get(number, lines[j]) == lines[j], "one sentence per recording")
				seen[number] = lines[j]
		_check(seen.size() == 9, "all branches")
		for n in 9:
			var path := "res://assets/audio/plays/%02d-%d.mp3" % [i, n]
			_check(ResourceLoader.exists(path), "missing " + path)
			var clip := load(path) as AudioStreamMP3
			if not clip:
				continue
			var seconds := clip.get_length()
			longest = maxf(longest, seconds)
			total += seconds
			_check(not clip.loop and seconds >= .9 and seconds < 7.5, "single take " + path)


func _new_line(id: int, row: int) -> void:
	if row < 0:
		return
	_check(id == cursor and row == expected, "expected %d, received %d" % [expected, row])
	var voice: AudioStreamPlayer = game.sound.voice
	_check(voice.playing, "audible voice line " + str(row))
	if voice.stream:
		_check(voice.stream.resource_path.ends_with("/%02d-%d.mp3" % [id, row]), "actual path")


func _play(i: int) -> void:
	cursor = i
	game._theatre(i)
	var theatre: Control = game.pages.get_child(0)
	theatre.recite.connect(_new_line)
	if capture:
		capture.set_recording_active(true)
	# Play two complete casts, with opposite choices, covering every clip.
	for pick in 2:
		theatre.reel.picks.assign([pick, pick, pick])
		expected = 0
		theatre._watch()
		for j in 5:
			_check(theatre.beat == j and theatre.mode == "movie", "page " + str(j))
			expected = Scripts.voice_line(j + 1, theatre.reel.picks) if j < 4 else -2
			if i == 0 and pick == 0 and j == 1:
				await create_timer(.65).timeout
				theatre._hold()
				var start: float = theatre.timer
				await create_timer(.6).timeout
				_check(game.sound.voice.stream_paused and theatre.timer == start, "pause mid sentence")
				theatre._hold()
				_check(not game.sound.voice.stream_paused, "resume sentence")
			if live:
				var limit := Time.get_ticks_msec() + 11000
				while theatre.beat == j and theatre.mode == "movie" and Time.get_ticks_msec() < limit:
					await create_timer(.06).timeout
					if (
						theatre.beat == j
						and theatre.mode == "movie"
						and theatre.timer > theatre.line_seconds + .46
					):
						_check(not game.sound.voice.playing, "line fits on page %d of %d" % [j, i])
			else:
				theatre._next()
		_check(theatre.mode == "end", "last line")
	if capture:
		capture.set_recording_active(false)
		var clip := capture.get_recording()
		_check(clip != null and clip.get_length() > 35., "master signal")
		if clip:
			_check(clip.save_to_wav(takes.path_join("play-%02d.wav" % i)) == OK, "save playback")
	game._deck("home")
	await process_frame
	print("Show ", i + 1, " played. Checks ", checks, ", failures ", failures)


func exercise() -> void:
	_test_rows()
	game = Game.instantiate()
	root.add_child(game)
	game.pilot = Pilot.new()
	game._apply()
	game.sound.voice.volume_db = -.5
	if live and takes:
		capture = AudioEffectRecord.new()
		AudioServer.add_bus_effect(0, capture)
	for i in 18:
		await _play(i)
	if capture:
		AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1)
	game.pilot.options.voice = false
	game._apply()
	game._theatre(0)
	_check(not game.sound.voice.playing, "voice setting")
	game.sound.quiet()
	game.queue_free()
	await process_frame
	OS.delay_msec(210)
	await process_frame
	print(
		"Stage audio 162 recordings • ",
		snappedf(total, .1),
		" seconds • longest ",
		snappedf(longest, .01),
		" • ",
		checks,
		" checks, ",
		failures,
		" failures."
	)
	quit(1 if failures else 0)
