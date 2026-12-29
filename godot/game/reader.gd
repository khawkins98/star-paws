extends RefCounted

## On-demand accessibility for the two pieces of text shown on a puzzle.
## No text entry, networking, story script, suggested answers or recording.
const UNITS := {
	"cm": "centimetres",
	"mm": "millimetres",
	"km": "kilometres",
	"m": "metres",
	"kg": "kilograms",
	"g": "grams",
	"p": "pence"
}
const SPEECH_SETTING := "audio/general/text_to_speech"
var talking := false


static func available() -> bool:
	return (
		not OS.has_feature("web")
		and ProjectSettings.get_setting_with_override(SPEECH_SETTING)
		and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)
	)


static func english_voice() -> String:
	if not available():
		return ""
	var en := DisplayServer.tts_get_voices_for_language("en")
	for uk in DisplayServer.tts_get_voices_for_language("en_GB"):
		return uk
	return "" if en.is_empty() else en[0]


static func plain(card: Dictionary) -> String:
	var text: String = card.text.strip_edges()
	if not text.is_empty() and not text.right(1) in [".", "!", "?", "…", "”"]:
		text += "."
	text += " " + str(card.ask)
	text = text.replace("×", " times ").replace(" + ", " plus ").replace(" = ", " equals ")
	text = text.replace("<", " less than ").replace(">", " greater than ").replace("&", " and ")
	var measures := RegEx.new()
	if measures.compile("(\\d+) *(cm|mm|km|kg|m|g|p)\\b") == OK:
		var found := measures.search_all(text)
		found.reverse()
		for value: RegExMatch in found:
			var number := value.get_string(1)
			var unit: String = UNITS[value.get_string(2)]
			if number == "1":
				unit = "penny" if unit == "pence" else unit.trim_suffix("s")
			text = text.left(value.get_start()) + number + " " + unit + text.substr(value.get_end())
	return text.strip_edges()


func stop() -> void:
	if talking:
		talking = false
		DisplayServer.tts_stop()


func read(card: Dictionary) -> void:
	if talking and DisplayServer.tts_is_speaking():
		stop()
		return
	var voice := english_voice()
	if voice:
		DisplayServer.tts_speak(plain(card), voice, 75, 1., .92, 1, true)
		talking = true
