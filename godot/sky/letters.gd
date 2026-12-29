extends RefCounted

## Each island gets one letter. Both replies lead to the next stop.
## Title, Mallow’s letter, Lucian’s first reply and its result, then the second pair.
const MAIL := [
	# Skygrove
	[
		"My first delivery",
		"My first parcel is for a star called Dot. It’s a long way up. My fins have gone all wobbly.",
		"Just swim to the first pine.",
		"I made it! From here the next tree looks quite close. I’ll try that one too.",
		"I’ll count you in. Three, two, one!",
		"Whoosh! I’m above the trees! I think I left my wobbles in a bush."
	],
	# Ember Canyon
	[
		"The goat test",
		"I hear a jingle in the canyon. Is it coming from my parcel? There’s a goat here wearing a bell.",
		"Ask the goat to stand still.",
		"The goat stands like a statue. I wiggle. Jingle! It’s my parcel.",
		"You keep still. Let the goat play.",
		"I stop. The goat’s bell goes CLONK. I move. There’s the jingle. It’s my parcel!"
	],
	# Frostfall
	[
		"A missing letter",
		"Snow has covered part of the name on my parcel. I can see D_t. I remember it rhymes with ‘hot’.",
		"Pop an ‘o’ in the gap.",
		"Dot! Hot, pot, dot. Now I’m making up rhymes with every flick of my tail.",
		"Give the label a little puff.",
		"I blew the snow off. There’s the ‘o’ in Dot! Now I’ve got snow up my nose."
	],
	# Cargo Docks
	[
		"Twelve stars, please",
		"My parcel needs 12 stars to get through the docks. I can use stamps with 3 stars or stamps with 4 stars.",
		"Use three stamps with 4 stars each.",
		"Four, eight, twelve. Three big thumps and we’re through! I do love a good thump.",
		"Use four stamps with 3 stars each.",
		"Three, six, nine, twelve. Four neat stamps. The dock clerk stamps my fin for luck."
	],
	# Comet Café
	[
		"Is that spaghetti?",
		"I’ve spotted a curly red thread poking out of Dot’s parcel. It looks just like the chef’s spaghetti.",
		"Ask the chef to take a look.",
		"The chef puts on her glasses. “Wool!” she says. “That would need a LOT of sauce.”",
		"Feel it with the tip of your fin.",
		"It’s soft, fluffy wool. Phew. I’d hate to deliver cold spaghetti to a star."
	],
	# Festival Express
	[
		"One whale ticket",
		"My train ticket says ‘window seat’. When I sit down, my tail flaps in the driver’s face.",
		"Ask if you can swim alongside.",
		"I swim level with the window. The driver and I have a whistle contest. It’s a draw!",
		"Try sitting backwards.",
		"My nose fits by the window. My tail fans the passengers. One has ordered a deckchair."
	],
	# Forest Radio
	[
		"Is that you, Dot?",
		"A tiny voice on the radio asks, “Is somebody bringing my parcel?” I’m so shy I can only squeak.",
		"Try two squeaks. I’ll listen.",
		"Two little squeaks come back! Dot and I have invented a language.",
		"I’ll tell her your name.",
		"“Dot, it’s Mallow!” you call. She whispers my name. I whisper hers."
	],
	# Echo Caves
	[
		"How many bells?",
		"I tilt my parcel. Ting! TING! TING! The cave echoes so much I can’t count the bells inside.",
		"Listen outside the cave.",
		"I tip the box slowly. Five little bells, each a bit higher than the last.",
		"Listen with your cheek on the box.",
		"I can feel the bells knock against the lid. Five taps in a row. It tickles!"
	],
	# Frostfall Station
	[
		"A rhyme for the road",
		"I’m writing a poem for Dot while I wait at the station. “The bells in your parcel go ting in the snow…”",
		"“I’ve come all this way to say hello!”",
		"I draw a waving fin beside ‘hello’. My first poem fits on the back of a ticket!",
		"“I’ll follow the light of your glow.”",
		"I draw a tiny star by ‘glow’. Now the whole platform is chanting our rhyme."
	],
	# Tidepool Wharf
	[
		"High tide",
		"I’d love a splash in the rock pool. Where can I put my red post bag to keep Dot’s parcel dry?",
		"Hang it on the big hook.",
		"I hang it high above the waves. A crab takes the chance to try on my bag. It’s a bit big.",
		"Wear it as a hat!",
		"I paddle with my nose in the air. The bag stays dry. I seem to be wearing a seagull too."
	],
	# Gear Reef
	[
		"Bubble power",
		"The reef gate opens after 8 turns of a wheel. Each bubble I blow spins the wheel twice. Ready?",
		"Four bubbles, one at a time.",
		"Two, four, six, eight! The gate lifts. I sail through in a shower of foam.",
		"Blow two pairs of bubbles.",
		"Four turns for the first pair. Four more for the next pair. Up goes the gate in two big hops!"
	],
	# Storm Spire
	[
		"A bell in the fog",
		"I’m looking for the lighthouse in the fog. I hear a bell, but it might be the bells in my bag.",
		"Hold your parcel still.",
		"I hug the box. The bell keeps ringing! I follow it to a warm window and a mug of cocoa.",
		"Ask the keeper to ring twice.",
		"Ding dong! There’s the keeper waving a sock at me. His flag’s in the wash."
	],
	# Canopy Bridge
	[
		"A bird with a plan",
		"A bird on the bridge wants the wool sticking out of my parcel for her nest. I know where there’s soft moss.",
		"Bring her a beakful of moss.",
		"I bring a whole finful. She pats it into a tiny sofa and sits down to test it.",
		"Show her the mossy branch.",
		"She flies straight to it. Now she’s building a nest with a spare room for me!"
	],
	# Ink River
	[
		"A sign with a grin",
		"I’ve come to a bend in the Ink River. The sign says ‘Keep write’. I think it’s playing a trick on me.",
		"Turn right. It sounds the same!",
		"I turn right. The sign winks. “You read that just right!”",
		"Write a note to ask the sign.",
		"I dip my tail in the ink and write ‘Which way?’ The sign grows an arrow pointing right."
	],
	# Starlight Archive
	[
		"Two Dots",
		"I’ve found two Dots on the star map. One is my star. The other is a drop of jam. They both shine!",
		"Tilt the map and see which slides.",
		"The jam slides down the page. I’ve found the real Dot! She lives at the Aurora Gate.",
		"Ask the librarian for a damp cloth.",
		"One wipe and there’s Dot by the Aurora Gate. The librarian hides a sticky bun."
	],
	# Sunforge
	[
		"Five of a kind",
		"I’m warming my fins. Dot sends a note. “All five of my points are freezing!” Wool, five bells… Any ideas?",
		"Five woolly hats with bells on top?",
		"I draw a hat on each point. The bottom two keep falling off. I’d better draw some straps.",
		"Maybe five little socks?",
		"I picture Dot in five socks with bells on. Imagine the noise she’d make on the stairs!"
	],
	# Mirror Vale
	[
		"One last wobble",
		"In every mirror I see a little blue whale with a parcel. What if I go all squeaky when I meet Dot?",
		"Let’s practise a tiny hello.",
		"I whisper to the whale in the nearest mirror. My fins still wobble a bit, but I’m ready.",
		"Try a wave. She’ll know.",
		"I wave. A hundred whales wave back. One’s upside down. Oh. That’s me."
	],
	# Aurora Gate
	[
		"Special delivery",
		"I did it! Dot unwraps five woolly mittens with a bell on each. She’s shy too. How shall I say hello?",
		"Give her your best squeak.",
		"I squeak. Dot jingles. She writes you a note. “Thank you for sending me a friend.”",
		"Wave one wobbly fin.",
		"I wave one fin. Dot waves ALL FIVE mittens! She’s sent you a hug. I’m bringing it myself."
	]
]
