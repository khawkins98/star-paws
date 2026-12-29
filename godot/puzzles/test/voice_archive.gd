extends SceneTree
## Exercise the same index, byte ranges, digest and MP3 decoder as the live game.


func _initialize() -> void:
	var reader := preload("res://game/recordings.gd").new()
	if not reader.load_index():
		printerr("No speech index")
		quit(1)
		return
	var seconds := 0.0
	for id: String in reader.sentences:
		var clip := reader.reading("read-" + id)
		if not clip or clip.get_length() <= 0.2:
			printerr("Failed to load reading ", id)
			quit(1)
			return
		seconds += clip.get_length()
	var first: String = reader.sentences.keys()[0]
	var meta: Array = reader.sentences[first]
	for bad: Variant in [null, [], [0, "x", ""], [-1, 1440, ""], [0, 1000000000, ""], [meta[0], meta[1], "wrong"]]:
		reader.sentences[first] = bad
		if reader.reading("read-" + first):
			printerr("Corrupt entry accepted")
			quit(1)
			return
	print("Loaded %d speech recordings, %.1f minutes. Invalid ranges and checksums refused." % [reader.sentences.size(), seconds / 60])
	quit()
