extends SceneTree

const Route := preload("res://rail/route.gd")
const Tickets := preload("res://rail/tickets.gd")
var checked := 0
var failed := 0


func check(ok: bool, rule: String) -> void:
	checked += 1
	if not ok:
		failed += 1
		printerr("Rail %s" % rule)


func _initialize() -> void:
	var game := Route.new()
	game.restore({})
	var rng := RandomNumberGenerator.new()
	rng.seed = 1924
	var units := [
		8, 10, 11, 10, 12, 12, 9, 10, 12, 13, 12, 15, 10, 16, 20, 36, 50, 60, 10, 24, 12, 42, 17, 30
	]
	var curves := [0, 2, 2, 2, 3, 4, 2, 2, 4, 4, 4, 4, 2, 0, 4, 4, 2, 4, 2, 4, 4, 5, 6, 6]
	var sum := 0
	for i in Tickets.LENGTH:
		game.select(i)
		for trial in 40:
			game.clear()
			for attempt in 14:
				var pos := Vector2i(rng.randi_range(0, 8), rng.randi_range(0, 5))
				game.extend(pos)
				game.report()
			var shortened := 0
			for turn in 64:
				if game.complete():
					break
				var step := game.next_move()
				check(Route.valid(step), "valid guide %d" % i)
				if step in game.path:
					shortened += 1
				check(game.extend(step), "one legal change %d" % i)
			check(game.complete() and shortened <= 1, "guide finds solution %d" % i)
		game.clear()
		for p in Route.read(game.row[4]).slice(1):
			var before := game.path.duplicate()
			check(game.extend(p), "build straight %d" % i)
			var after := game.path.duplicate()
			check(game.undo() and game.path == before, "undo line %d" % i)
			check(game.redo() and game.path == after, "redo line %d" % i)
			var copy := Route.new()
			copy.restore(JSON.parse_string(JSON.stringify(game.save())))
			check(copy.path == game.path and copy.medals == game.medals, "resume %d" % i)
		check(game.path == game.proof, "free sample %d" % i)
		check(game.complete(), "sample meets ticket %d" % i)
		game.clear()
		check(game.undo() and game.complete(), "recover lifted track %d" % i)
		check(
			(game.path.size() - 1) * game.unit == units[i],
			"distance %d = %d" % [i, (game.path.size() - 1) * game.unit]
		)
		check(game.row[4].count(" ") - 1 == curves[i], "turns %d" % i)
		sum += game.award()
		game.restore(JSON.parse_string(JSON.stringify(game.save())))
		check(game.award() == 0, "reward once %d" % i)
	check(sum == 120, "five sparks per ride")
	game.select(3)
	game.clear()
	for p in ["B4", "B2", "I2"]:
		game.extend(Route.cell(p))
	check(game.complete() and game.path != game.proof, "other paths")
	game.select(Tickets.TOY)
	game.extend(Route.cell("I3"))
	game.extend(Route.cell("I6"))
	check(game.award() == 0 and game.path.size() == 12, "free mode")
	game.select(1)
	check(game.complete(), "persistent per mission")
	game.restore(
		{"version": 1, "level": null, "medals": [-2, "cow", 0], "visited": {}, "tracks": {"0": "A3 G7 32"}}
	)
	check(game.path.size() == 1 and game.medals == [0], "recover partial")
	print("CLOUDLINE ", checked, " checks with ", failed, " failures.")
	quit(1 if failed else 0)
