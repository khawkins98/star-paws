extends RefCounted


## A fixed-frame test can simulate a second before the audio thread mixes once.
## Let the game stop its players, then give the mixer real time to release them.
static func close(game: Node) -> void:
	var tree := game.get_tree()
	game.queue_free()
	await tree.process_frame
	OS.delay_msec(210)
	await tree.process_frame
