extends RefCounted

## Each play pairs an island friend with an object from home. A beat has a
## sentence, then two possible phrases and their corresponding stage directions.
## Earlier lines stay in the play too, so each cast can perform
## eight complete scripts. Each saved version keeps the three decisions and its trick.
const PLAYS := [
	[
		"One Tiny Sneeze",
		"Sprig’s nose tickled. The tulip looked worried.",
		["Sprig _ towards the pot.", "tiptoed", "creep", "bounded", "hop"],
		["Achoo! The tulip _.", "shot up", "grow", "trembled", "shake"],
		["Now they both had the sneezes. They _.", "took off", "rocket", "hid", "hide"],
		["Look up! That new red star is a tulip.", "Two tiny sneezes came from behind the curtain."]
	],
	[
		"Too Hot to Hold",
		"Pepper’s volcano sandwich began to rumble.",
		["Pepper _ to the rescue.", "swooped", "dive", "skipped", "hop"],
		["The cheese bubbled. The sandwich _.", "wobbled", "shake", "swelled", "grow"],
		["To cool the cheese they _ in the breeze.", "spun", "orbit", "swayed", "sway"],
		["A ring of melted cheese landed on the moon.", "Just right! Pepper saved you half."]
	],
	[
		"A Snowflake in Summer",
		"Flurry had promised to bring snow to the beach.",
		["Flurry _ up to a lonely snowflake.", "crept", "creep", "danced", "twirl"],
		["In the sunshine the snowflake _.", "sparkled", "shine", "shrank", "shrink"],
		["They _ all the way to the sea.", "raced", "race", "waltzed", "orbit"],
		[
			"Just in time for the world’s smallest snowball fight!",
			"The waves made a frothy white dance floor."
		]
	],
	[
		"The Sock Machine",
		"Widget had built a robot to fold socks. It needed a test.",
		["Widget _ over in bright yellow boots.", "slid", "slide", "hopped", "hop"],
		["With a loud click the little robot _.", "spun round", "spin", "rattled", "shake"],
		["Out popped two gloves! They _.", "took a bow", "bow", "ran away", "race"],
		["The glove machine won first prize.", "Two angry socks chased them all the way home."]
	],
	[
		"The Last Biscuit",
		"Crumb was saving the last biscuit for Pip.",
		["Crumb _ over to sniff it.", "edged", "creep", "bounced", "hop"],
		["The biscuit _ on its edge.", "twirled", "spin", "teetered", "teeter"],
		["When Pip arrived they _.", "played dead", "sleep", "leapt up", "leap"],
		["Pip tucked them in and ate a carrot instead.", "Surprise! It was Pip’s birthday."]
	],
	[
		"A Train for Two",
		"The Festival Express was small enough to fit in a pocket.",
		["Whistle _ down the platform.", "skidded", "slide", "fluttered", "flutter"],
		["Toot! The little engine _.", "grew", "grow", "lit up", "shine"],
		["Together they _ past the moon.", "zoomed", "race", "looped", "orbit"],
		["Next stop, the very edge of bedtime!", "Whistle counted the same crater six times."]
	],
	[
		"Who Woke the Cave?",
		"It was quiet in the caves. Too quiet for Echo.",
		["Echo _ up to the trumpet.", "crept", "creep", "strutted", "strut"],
		["One puff! The trumpet _.", "shuddered", "shake", "flew up", "lift"],
		["When the cave tooted back they _.", "froze", "freeze", "danced", "sway"],
		["A tiny voice asked for another tune.", "Three caves joined in. Echo had a band!"]
	],
	[
		"The Purple Clue",
		"Amethyst knew the crystal was hiding a secret.",
		["Amethyst _ in for a closer look.", "glided", "slide", "swooped", "dive"],
		["In the dark the crystal _.", "glowed", "shine", "turned", "spin"],
		["A hidden door opened. They _ inside.", "slipped", "hide", "sprang", "leap"],
		["Someone had saved them two seats at the theatre.", "What a landing! The floor was a trampoline."]
	],
	[
		"The Roaring Egg",
		"Pipette wanted to teach a dragon egg to roar.",
		["Pipette _ forward and squeaked.", "marched", "strut", "tumbled", "roll"],
		["Something inside the egg roared! It _.", "rocked", "shake", "bounced", "bounce"],
		["Then the two of them _.", "curled up", "sleep", "took a bow", "bow"],
		["Even the egg snored louder than Pipette.", "The egg had been teaching Pipette all along."]
	],
	[
		"The Bubble Race",
		"Splash and a goldfish had one bubble ticket between them.",
		["Splash _ towards the start.", "bobbed", "hop", "dived", "dive"],
		["The goldfish took a huge breath and _.", "puffed up", "grow", "shot up", "lift"],
		["Inside one giant bubble they _.", "drifted", "sway", "blasted off", "rocket"],
		["They forgot the race and watched the sunset.", "Pop! It rained on the winner. Both of them."]
	],
	[
		"The Music Box",
		"A tiny dancer was missing from Cog’s music box.",
		["Cog _ onto the dance floor.", "spun", "twirl", "slid", "slide"],
		["At the first note the music box _.", "sparkled", "shine", "jumped", "bounce"],
		["For their last trick they _.", "twirled", "orbit", "bowed", "bow"],
		["The missing dancer came out to join in.", "The audience bowed back. Even the chairs."]
	],
	[
		"Captain Paperclip",
		"A paper boat had never seen the sea. Skipper had a plan.",
		["Skipper _ towards the boat.", "sauntered", "strut", "flittered", "flutter"],
		["A gust of wind came. The boat _.", "rose", "lift", "spun", "spin"],
		["They _ over a wave of clouds.", "leapt", "leap", "sailed", "sway"],
		["For one second the boat saw every sea at once.", "The stars looked like little silver fish."]
	],
	[
		"A Book That Bit",
		"Quill heard a growl coming from a bedtime story.",
		["Quill _ over to the book.", "crept", "creep", "cartwheeled", "roll"],
		["The book _ and snapped its pages.", "shivered", "shake", "doubled in size", "grow"],
		["After a snack they _.", "settled down", "sleep", "flew away", "rocket"],
		["The last page yawned. The end was fast asleep.", "A new chapter began above the treetops."]
	],
	[
		"One Purple Dot",
		"Blot needed a full stop. The ink had other ideas.",
		["Blot _ across an empty page.", "skated", "slide", "skipped", "hop"],
		["The ink bottle _ at the edge.", "toppled", "fall", "wobbled", "shake"],
		["As the purple puddle spread they _.", "stood still", "freeze", "spun round", "orbit"],
		["Two pairs of feet made four neat full stops.", "The full stop grew a tail. A comma!"]
	],
	[
		"An Extra Hour",
		"The moon asked Cosmo for one more hour of night.",
		["Cosmo _ between the stars.", "dipped", "dive", "danced", "twirl"],
		["The sleepy moon _.", "flickered", "shine", "nodded", "nod"],
		["They _ as the sun peeked out.", "hid", "hide", "waved", "wave"],
		["The sun gave them five more minutes.", "The sun took over. The moon took a nap."]
	],
	[
		"Sunrise in a Jar",
		"Ember kept a tiny sunrise ready for rainy days.",
		["Ember _ over to the jar.", "strolled", "strut", "fluttered", "flutter"],
		["There was a flash. The jar _.", "shone", "shine", "floated", "lift"],
		["The clouds parted. They _.", "shot upwards", "rocket", "did a jig", "sway"],
		["A warm ray of light dried every sock in town.", "Every puddle got its own little sun."]
	],
	[
		"Copycat",
		"Glint suspected the mirror was copying every move.",
		["Glint _ towards it.", "tiptoed", "creep", "rolled", "roll"],
		["Instead of copying, the mirror _.", "spun", "spin", "shrank", "shrink"],
		["This time Glint copied it. They _.", "bowed", "bow", "hopped", "leap"],
		["Both said “After you!” and bowed all over again.", "Someone in the next mirror joined in."]
	],
	[
		"The Littlest Light",
		"One last moon moth wanted to say goodnight.",
		["Luna _ down to listen.", "swooped", "dive", "drifted", "float"],
		["The moth _ like a little star.", "twinkled", "shine", "rose", "lift"],
		["Under the stars they _.", "fell asleep", "sleep", "waved", "wave"],
		["Two tiny lights went out. The sky kept watch.", "A sleepy dragon waved back. Goodnight, Captain."]
	]
]


static func line(id: int, step: int, pick: int) -> String:
	var beat: Array = PLAYS[id][2 + step]
	return str(beat[0]).replace("_", beat[1 + 2 * pick] if pick >= 0 else "_____")


static func action(id: int, step: int, pick: int) -> String:
	return PLAYS[id][2 + step][2 + 2 * pick]


static func ending(id: int, picks: Array) -> String:
	return PLAYS[id][5][picks[2]]


static func voice_line(beat: int, picks: Array) -> int:
	if beat == 0:
		return 0
	if beat == 4:
		return 7 + picks[2]
	return 1 + (beat - 1) * 2 + picks[beat - 1]


static func script(id: int, picks: Array) -> PackedStringArray:
	var lines := PackedStringArray([PLAYS[id][1]])
	for step in picks.size():
		lines.append(line(id, step, picks[step]))
	if picks.size() == 3:
		lines.append(ending(id, picks))
	return lines
