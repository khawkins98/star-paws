extends SceneTree
## Exercise synthetic profiles against reordered and shortened copies of the atlas.

const Pilot := preload("res://game/pilot.gd")
var profile := "user://revisions-%s.json" % OS.get_process_id()
var checks := 0
var failures := 0


func _check(ok: bool, rule: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL. ", rule)


func _pilot() -> Pilot:
	var pilot := Pilot.new()
	pilot.path = profile
	return pilot


func _legacy() -> void:
	var pilot := _pilot()
	pilot.active = 0
	pilot.run.at = 1
	pilot.run.phase = "task"
	pilot.run.seed = 1
	pilot.run.help = true
	pilot.run.support = Pilot.RETRY
	pilot.progress[5] = {"at": 17, "phase": "task", "seed": 999999, "help": true}
	var data := {
		"version": 1, "active": 0, "progress": pilot.progress, "sparks": 9,
		"logbook": [{"id": 1, "seed": 1, "help": true}, {"id": 1, "seed": -1, "help": false}]
	}
	var file := FileAccess.open(profile, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	pilot = _pilot()
	pilot.resume()
	_check(pilot.run.seed == 1 and pilot.run.help and pilot.run.support == Pilot.RETRY, "legacy attempt")
	_check(pilot.logbook.size() == 1 and pilot.logbook[0].support == Pilot.OLDER_HINT, "legacy log")
	var clock: Dictionary = pilot.progress[5]
	_check(clock.seed == 0 and not clock.help and not clock.support, "invalid seed starts fresh")
	pilot.store()
	var saved := Pilot.read_file(profile)
	var revision: String = pilot.atlas.items[1].variants[1].revision
	_check(saved.version == 1 and saved.progress[0].revision == revision, "stamp legacy bookmark")
	_check(saved.logbook[0].revision == revision and saved.logbook[0].seed == 1, "stamp legacy log")


func _revisions() -> void:
	var pilot := _pilot()
	pilot.start(0)
	pilot.run.at = 1
	var last: int = pilot.atlas.items[1].variants.size() - 1
	pilot.counts["1"] = last
	pilot.set_phase("task")
	var revision: String = pilot.atlas.items[1].variants[last].revision
	pilot.run.help = true
	pilot.run.support = Pilot.REQUESTED | Pilot.CLUES
	pilot.solve(1, last, true, true, Pilot.RETRY)
	pilot = _pilot()
	pilot.atlas.items[1].variants.reverse()
	pilot.resume()
	_check(pilot.run.seed == 0 and pilot.run.revision == revision, "resume reordered question")
	_check(pilot.run.help and pilot.run.support == (Pilot.REQUESTED | Pilot.CLUES), "keep its clues")
	_check(pilot.logbook[0].seed == 0 and pilot.logbook[0].support == Pilot.RETRY, "move prior turn")
	_check(pilot.seed_for(1) == 1, "rotate from the new slot")
	pilot.store()
	pilot = _pilot()
	pilot.atlas.items[1].variants.pop_back()
	pilot.resume()
	_check(pilot.run.at == 1 and pilot.run.phase == "task", "keep the station after retirement")
	_check(pilot.run.revision != revision and pilot.run.seed == 0, "replace retired prompt")
	_check(not pilot.run.help and not pilot.run.support, "replacement starts without help")
	_check(pilot.logbook.is_empty() and pilot.counts["1"] == last + 1 and pilot.sparks == 3, "keep credit")
	pilot.store()
	pilot = _pilot()
	pilot.resume()
	_check(pilot.logbook[0].seed == last and pilot.logbook[0].revision == revision, "restore old turn")
	_check(pilot.run.seed == 0, "returning content leaves the new attempt intact")


func _clock_pair() -> void:
	var pilot := _pilot()
	pilot.start(5)
	pilot.run.at = 16
	pilot.set_phase("task")
	var revision: String = pilot.atlas.items[152].variants[0].revision
	pilot.solve(151, 0, false, false)
	pilot.solve(152, 1, false, true)
	pilot = _pilot()
	for id in [151, 152]:
		pilot.atlas.items[id].variants.reverse()
	pilot.resume()
	_check(pilot.run.phase == "walk" and pilot.run.revision == revision, "preserve the upcoming clock")
	pilot.set_phase("task")
	_check(pilot.run.seed == pilot.atlas.items[152].variants.size() - 1, "follow the paired flash")
	pilot = _pilot()
	pilot.resume()
	_check(pilot.run.seed == 0 and pilot.run.revision == revision, "resume the second clock")
	pilot.solve(152, 0, false, false)
	_check(not pilot.run.has("revision") and pilot.run.at == 18, "retire the bookmark on success")


func _initialize() -> void:
	_legacy()
	_revisions()
	_clock_pair()
	for suffix: String in ["", ".new", ".bak"]:
		if FileAccess.file_exists(profile + suffix):
			DirAccess.remove_absolute(profile + suffix)
	print("REVISIONS ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
