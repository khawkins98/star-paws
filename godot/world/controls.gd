extends RefCounted

## Kept separate from flight and UI navigation. Install once for all legs,
## respecting any remaps already supplied by the host.
const LEFT = &"paws_walk_left"
const RIGHT = &"paws_walk_right"
const UP = &"paws_walk_up"
const DOWN = &"paws_walk_down"
const USE = &"paws_walk_use"
const JUMP = &"paws_walk_jump"
const PLAY = &"paws_bit_catch"
const POST = &"paws_sky_mail"


static func install() -> void:
	_bind(LEFT, [KEY_A, KEY_LEFT], JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.)
	_bind(RIGHT, [KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.)
	_bind(UP, [KEY_W, KEY_UP], JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.)
	_bind(DOWN, [KEY_S, KEY_DOWN], JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.)
	_bind(USE, [KEY_E, KEY_ENTER, KEY_KP_ENTER], JOY_BUTTON_X)
	_bind(JUMP, [KEY_SPACE], JOY_BUTTON_A)
	_bind(PLAY, [KEY_F], JOY_BUTTON_Y)
	_bind(POST, [KEY_M], JOY_BUTTON_RIGHT_SHOULDER)


static func _bind(
	action: StringName, keys: Array, button: JoyButton, axis := JOY_AXIS_LEFT_X, amount := 0.
) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, .25)
	for code: Key in keys:
		var key := InputEventKey.new()
		key.physical_keycode = code
		InputMap.action_add_event(action, key)
	var pad := InputEventJoypadButton.new()
	pad.button_index = button
	pad.device = -1
	InputMap.action_add_event(action, pad)
	if amount != 0.:
		var stick := InputEventJoypadMotion.new()
		stick.axis = axis
		stick.axis_value = amount
		stick.device = -1
		InputMap.action_add_event(action, stick)
