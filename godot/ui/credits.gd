extends RefCounted

## Show the local notices even when a family is playing without a connection.
const UI := preload("res://ui/kit.gd")


static func show(page: Control, leave: Callable) -> void:
	UI.backdrop(page, "goodnight", .75)
	var back := UI.button(page, Rect2(38, 38, 172, 67), "Back", leave, "ArrowLeft", "dark", 32)
	UI.focus(back)
	UI.label(page, Rect2(254, 34, 1092, 87), "Made for Captain Lucian", 60, Color.WHITE, UI.TITLE)
	var box := UI.panel(page, Rect2(140, 153, 1320, 675))
	var text := RichTextLabel.new()
	text.add_theme_font_override("normal_font", UI.BODY)
	text.add_theme_font_size_override("normal_font_size", 26)
	text.add_theme_color_override("default_color", UI.PALE)
	text.add_theme_constant_override("line_separation", 6)
	text.selection_enabled = true
	text.focus_mode = Control.FOCUS_ALL
	text.accessibility_name = "Game credits and software licences"
	UI.mount(box, text, Rect2(43, 38, 1234, 604))
	text.mouse_filter = Control.MOUSE_FILTER_STOP
	text.get_v_scroll_bar().custom_minimum_size.x = 29
	text.text = licences()
	UI.arrive(box)


static func licences() -> String:
	var lines := PackedStringArray(
		[
			(
				"STAR PAWS    •    THE LOST CONSTELLATION    •    "
				+ str(ProjectSettings.get_setting("application/config/version"))
			),
			"An original adventure for Lucian, Pip and Bit.",
			"Created with OpenAI Codex. Original illustrations and title art by OpenAI ImageGen. Character voices and original music created with OpenAI Sound. Question and letter readings recorded with Kokoro-82M by hexgrad using kokoro-onnx. All voices play offline.",
			(
				"Built in Godot "
				+ str(Engine.get_version_info().string)
				+ " with help from EL4CTEO’s Godot Skills. Typefaces include Nunito and Lilita One. Icons by Lucide."
			),
			"This game saves the captain’s progress on this device.",
			"GODOT ENGINE",
			Engine.get_license_text(),
			"ART, TYPE AND SOFTWARE NOTICES",
			FileAccess.get_file_as_string("res://assets/THIRD_PARTY_NOTICES.txt"),
			"ENGINE COMPONENTS"
		]
	)
	for source: Dictionary in Engine.get_copyright_info():
		var info := PackedStringArray([source.name])
		for part: Dictionary in source.parts:
			info.append("Licence  •  " + part.license)
			info.append_array(part.copyright)
		lines.append("\n".join(info))
	var licences := Engine.get_license_info()
	for key: String in licences:
		lines.append(key)
		lines.append(licences[key])
	return "\n\n".join(lines)
