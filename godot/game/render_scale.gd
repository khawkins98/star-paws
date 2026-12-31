extends RefCounted

## Carry measured performance between flights and islands. Only the 3D world
## changes resolution. Menus, the HUD and puzzle text stay at display resolution.
var low_detail := false
var scale := 1.
var _enabled := DisplayServer.get_name() != "headless"
var _sampled := false
var _original := 1.
var _seconds := 0.
var _frames := 0


# A saved walk or an immediate skip can reach the island before the first
# 3D sample. Use recent browser frames only until we have our own reading.
func light_island(recent_fps: float) -> bool:
	return low_detail or (not _sampled and recent_fps > 0. and recent_fps < 25.)


func begin(view: Viewport) -> void:
	_original = view.scaling_3d_scale
	# Ignore loading and shader compilation when timing the first frames.
	_seconds = -.8
	_frames = 0
	view.scaling_3d_scale = _original * scale


func update(view: Viewport, delta: float) -> void:
	if not _enabled:
		return
	_seconds += delta
	if _seconds < 0.:
		return
	_frames += 1
	if _seconds < 1. or _frames < 5:
		return
	_sampled = true
	var fps := _frames / _seconds
	if fps < 25.:
		low_detail = true
		scale = maxf(.62, scale - .19)
	elif fps > 52.:
		scale = minf(1., scale + .1)
		if scale >= 1.:
			low_detail = false
	if not is_equal_approx(view.scaling_3d_scale, _original * scale):
		view.scaling_3d_scale = _original * scale
	_frames = 0
	_seconds = 0.


func restore(view: Viewport) -> void:
	if is_instance_valid(view):
		view.scaling_3d_scale = _original
