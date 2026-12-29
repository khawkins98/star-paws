extends RefCounted

## Offline sentence lookup. This has no dependency on the game, UI or save.
var sentences: Dictionary = {}


func load_index() -> bool:
	if not sentences.is_empty():
		return true
	const INDEX := "res://data/readings.json"
	if not FileAccess.file_exists(INDEX):
		return false
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(INDEX)) != OK or not json.data is Dictionary:
		return false
	sentences = json.data
	return not sentences.is_empty()


# Decode just the current card. A failed integrity check must never leave
# another question's words playing over this one.
func reading(key: String) -> AudioStreamMP3:
	if not key.begins_with("read-") or not load_index():
		return null
	var buffer := PackedByteArray()
	for id: String in key.trim_prefix("read-").split("-"):
		if id.length() != 16 or not id.is_valid_hex_number():
			return null
		var entry: Variant = sentences.get(id)
		if not entry is Array or entry.size() != 3:
			return null
		if typeof(entry[0]) not in [TYPE_INT, TYPE_FLOAT] or typeof(entry[1]) not in [TYPE_INT, TYPE_FLOAT]:
			return null
		var offset := int(entry[0])
		var size := int(entry[1])
		var file := FileAccess.open("res://assets/readings/%s.pvoice" % id[0], FileAccess.READ)
		if not file or offset < 0 or size < 1440 or size % 144 or offset > file.get_length() - size:
			return null
		file.seek(offset)
		var frames := file.get_buffer(size)
		if frames.size() != size:
			return null
		var hash := HashingContext.new()
		hash.start(HashingContext.HASH_SHA256)
		hash.update(frames)
		if hash.finish().hex_encode() != entry[2]:
			return null
		buffer.append_array(frames)
	var line := AudioStreamMP3.new()
	line.data = buffer
	line.resource_name = key
	return line
