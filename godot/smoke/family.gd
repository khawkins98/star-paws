extends SceneTree

## Exercise the same Grown-ups view an adult opens after the player quits.
## Only an isolated profile is used. Do not write to the real save.
const Game := preload("res://game/game.tscn")
const Pilot := preload("res://game/pilot.gd")
const Review := preload("res://ui/activity.gd")
var checks := 0
var failed := 0
var game: Node

func _initialize() -> void:
	exercise.call_deferred()

func _check(value: bool, rule: String) -> void:
	checks += 1
	if not value:
		printerr("FAIL. "+rule)
		failed += 1

func _button(name:String)->void:
	for child: Button in root.find_children("*","Button",true,false):
		if child.is_visible_in_tree() and child.accessibility_name == name:
			child.pressed.emit()
			return
	_check(false,"missing button "+name)

func _done(state: Review) -> int:
	var n:=0
	for c in state.cards:
		n+=int(c.done)
		_check(not c.title.is_empty() and not c.goal.is_empty(),"review title and task")
		_check(not c.detail.is_empty() and not c.ask.is_empty(),"worked example and conversation")
	return n

func exercise()->void:
	game=Game.instantiate()
	var pilot: Pilot=game.pilot
	pilot.path="user://club-%s.json" % OS.get_process_id()
	pilot.can_write=false
	root.add_child(game)
	await process_frame
	pilot.projects=JSON.parse_string(JSON.stringify({
		"courier":{"completed":[0,20],"hints":{"0":true,"20":false},"sent":{"0":"L.R.","20":"LRRR."}},
		"haven":{"earned":["twins","party"]},
		"radio":{"version":1,"index":6,"stage":"edit","trip":0},
		"rail":{"medals":[4,6,7,8,14]}
	}))
	var review:=Review.new()
	for i in 4:
		review.prepare(pilot,i)
		_check(_done(review)==[2,6,2,5][i],"JSON stamps for "+Review.NAMES[i])
		_check(review.slot==[2,5,20,14][i],"last completed task")
	review.prepare(pilot,2)
	_check(review.cards[0].status.ends_with("Hint used"), "hint record follows job")
	_check(review.cards[0].detail.contains("2 kg  =  2 kg"),"actual recorded delivery shown")
	_check(review.cards[20].detail.contains("250 g"),"mixed sums")
	_check(review.cards[20].status.ends_with("No hint requested"),"show no requested hint")
	pilot.projects.courier.erase("hints")
	pilot.projects.courier.erase("sent")
	review.prepare(pilot,2)
	_check(review.cards[20].status.ends_with("Hint use unknown"),"never infer help for older deliveries")
	_check(not review.cards[20].detail.contains("Last delivery"),"lost receipt not reconstructed")
	game._go("adult")
	_button("Clubhouse progress")
	await process_frame
	_check(game.journal.section=="games","club log available")
	for i in 4:
		_button(Review.NAMES[i])
		await process_frame
		_check(game.journal.activity.which==i,"correct game")
		game.journal._games(i,3)
		_button("Open "+Review.NAMES[i])
		await process_frame
		_check(game.screen=="project" and game.detail==i,"game launched")
		game._escape()
		await process_frame
		_check(game.screen=="adult" and game.journal.section=="games","return to Clubhouse progress")
		_check(game.journal.activity.slot==3 and game.journal.activity.which==i,"restore selected task")
	_button("Back")
	_button("Skills and answers")
	_button("Mass and scales")
	await process_frame
	_check(game.screen=="project" and game.detail==2,"mass discovery")
	game._escape()
	await process_frame
	_check(game.journal.section=="shelves" and game.journal.subject==0,"return to maths")
	game.journal._list(7,1)
	_button("Mass and scales")
	await process_frame
	game._escape()
	await process_frame
	_check(game.journal.section=="list" and game.journal.group_id==7 and game.journal.cursor==1,"back to measures page two")
	game._go("topics")
	_button("English")
	_button("Fix Bit’s radio")
	await process_frame
	game._escape()
	await process_frame
	_check(game.journal.section=="shelves" and game.journal.subject==1,"return to English")
	game._go("episode",2)
	game._go("project",1)
	await process_frame
	game._escape()
	await process_frame
	_check(game.screen=="episode" and game.detail==2,"return to Ghost Signal")
	var ids:Array[int]=[54]
	game._practice(ids,true)
	var initial: int = game.seed_index
	game._summary()
	_button("Try the same")
	_check(not game.demo and game.seed_index==initial,"rehearse exactly")
	game._practice(ids,true)
	game._summary()
	_button("Try another")
	_check(not game.demo and game.seed_index!=initial,"switch to a fresh example")
	_check(pilot.logbook.is_empty() and pilot.sparks==0,"no practice recorded yet")
	pilot.solve(54,game.seed_index,false,true)
	var length:int=pilot.atlas.items[54].variants.size()
	for n in length:
		var next:=pilot.seed_for(54)
		_check(next==(n+2)%length,"rotate from last example seen")
		pilot.solve(54,next,false,true)
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	print("FAMILY ",checks," checks, ",failed," failures.")
	quit(1 if failed else 0)
