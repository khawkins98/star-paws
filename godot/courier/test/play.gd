extends SceneTree

const Game = preload("res://courier/courier.tscn")


func _initialize() -> void:
	call_deferred("_start")


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	var game := Game.instantiate()
	var data: Dictionary = {}
	if not args.is_empty() and args[0].is_valid_int():
		data = {"active": clampi(int(args[0]) - 1, 0, 23), "opened": [0]}
	game.configure({"data": data, "reduced": "--reduced" in args, "sparks": 14})
	game.back.connect(quit)
	game.reward.connect(func(amount: int) -> void: print("reward ", amount))
	game.sound.connect(func(cue: String) -> void: print("played ", cue))
	game.speech.connect(func(cue: int) -> void: print("speech ", cue))
	root.add_child(game)
