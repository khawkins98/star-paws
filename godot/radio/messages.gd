extends RefCounted
## Each row is a real piece of radio copy. Vertical bars mark editable sections.
## Title, task, worked model, copy, tiles in order, extra tiles, first clue, result.
## A ninth entry is the base word for a spelling operation in the first socket.

const PER_CHANNEL := 6
const TOTAL := 36
const STATIONS := ["Cargo Docks", "Gear Reef", "Ink River", "Echo Caves", "Cloud Pier", "Sky Festival"]
const PLACES := ["docks", "reef", "ink", "caves", "express", "festival"]
const MODELS := ["Word starts", "Word endings", "Spelling tools", "Sound twins", "Copy desk", "Live on air"]
const LINES := [
	"Captain Lucian, six stations are trying to reach us! Bit’s radio keeps chopping up their words.",
	"That parcel was empty, but listen! I can hear a tiny bell all the way from Gear Reef.",
	"A bell for a door? Hang on. There’s a picture coming through, one little dot at a time.",
	"Two pointy ears! Could this be a message for me? Let’s ask the voices in Echo Caves.",
	"The next scrap shows a metal paw. Mine are furry! Whose paw could that be?",
	"Metal paws and pointy ears. It’s Bit! Quick, Captain, help me put the surprise on air!",
	"Every crew you helped wants to thank you, Bit. Captain Lucian, the fireworks are all yours!",
]
const CUES := [51, 52, 53, 54, "radio-intro", 55, 56]
const HEADLINES := [
	"Who’s it for?",
	"A bell under the sea",
	"A picture in the static",
	"Whose ears are those?",
	"A paw made of metal",
	"A secret for Bit",
	"Thank you, Bit!",
]
const STORY := [
	"Bit reads out the thank-you messages after every flight. Tonight he can only hear “For B…” Help him fix the radio and find out who the message is for.",
	"Turn the word endings into signals to start the radio motor. Perhaps the bell will tell us where to tune in next.",
	"The picture is printing on a paper roll. Mend each word to make the printer turn. Watch what happens to the last letter.",
	"Two voices are coming through together. Their words sound the same. Put each one where it makes sense.",
	"The train to Cloud Pier has the rest of the picture. Give the printer its missing letters and marks so we can see it.",
	"Bit thinks he’s delivering a message for someone else. Help the crew finish their broadcast before he guesses!",
	"Bit folds the message into a tiny square and slips it next to his heart. “My first letter!” he says.",
]

const DOCKS := [
	[
		[
			"The parcel lock",
			"The parcel is locked. Undo the action so Bit can open it.",
			"Put un at the front to undo an action. Tie → untie.",
			"Please || the box.",
			["un", "lock"],
			["re"],
			"Start with the part that means undo. Use lock after it.",
			"Unlock opens the box. A wire pops up to catch radio signals!"
		],
		[
			"The parcel lid",
			"The lid is tied shut. Tell Pip to undo the knot.",
			"Put un at the front to undo an action. Fasten → unfasten.",
			"Please || the knot.",
			["un", "tie"],
			["re"],
			"Tie makes the knot. The part that goes before it must undo it.",
			"Untie loosens the knot. A spring lifts the lid!"
		],
	],
	[
		[
			"The coiled cable",
			"The cable is in a coil. Tell Bit to undo the winding.",
			"A prefix is a word part at the front. Un + tie = untie.",
			"|| the cable.",
			["Un", "wind"],
			["Re", "pack"],
			"Use wind. It rhymes with find. Put the part for undoing in front.",
			"Unwind lets the cable stretch to the radio."
		],
		[
			"The cloth map",
			"Pip has a folded map. Tell him to open it out.",
			"A prefix is a word part at the front. Un + tie = untie.",
			"|| the map.",
			["Un", "fold"],
			["Re", "wind"],
			"Use fold as the main word. Add the part that undoes it.",
			"Unfold opens the map. A little star marks our radio."
		],
	],
	[
		[
			"A fresh start",
			"Bit started the radio once. Ask him to start it again.",
			"Re at the front can mean again. Play → replay.",
			"Can you || it?",
			["re", "start"],
			["un", "stop"],
			"The main word is start. The part meaning again goes first.",
			"Restart gets the radio going again. One light blinks."
		],
		[
			"A second sound",
			"Pip heard a squeak. Ask him to play the sound again.",
			"Re at the front can mean again. Read → reread.",
			"Can you || it?",
			["re", "play"],
			["un", "plug"],
			"Use play with the part that means again at the front.",
			"Replay gives us a second squeak. Bit writes it down."
		],
	],
	[
		[
			"Fix the hook",
			"Pip painted the hook blue. Now he must paint it again.",
			"A prefix can change what to do. Rebuild means build again.",
			"I will || the hook.",
			["re", "paint"],
			["un", "pack"],
			"Which part means again? Put that part just before paint.",
			"Repaint gives the hook a gold stripe. A wire sticks to it."
		],
		[
			"A torn note",
			"The note has torn. Pip must write the message again.",
			"A prefix can change what to do. Rebuild means build again.",
			"I will || the note.",
			["re", "write"],
			["un", "tie"],
			"Keep write. Add a prefix before it to show he will do it again.",
			"Rewrite gives us a fresh note. Ink glows through the paper."
		],
	],
	[
		[
			"Mixed-up letters",
			"Bit read B as D. He read the label wrongly. Use read.",
			"Mis can mean wrongly. Misspell means spell wrongly.",
			"I || the label.",
			["mis", "read"],
			["re", "hear"],
			"Reread means read again. You need the start that means wrongly.",
			"Misread tells us the mix-up. Bit changes D back to B."
		],
		[
			"Mixed-up sounds",
			"Bit heard bell as shell. He heard the word wrongly. Use heard.",
			"Mis can mean wrongly. Misspell means spell wrongly.",
			"I || the word.",
			["mis", "heard"],
			["un", "read"],
			"Heard tells us he used his ears. Put mis before it.",
			"Misheard explains the mix-up. Bit draws a bell."
		],
	],
	[
		[
			"The last plug",
			"Pull the plug out. Use plug with the prefix that undoes it.",
			"Repack means pack again. Unpack takes things out.",
			"|| the cable.",
			["Un", "plug"],
			["Re", "lock"],
			"Put Un before the action to reverse it.",
			"Unplug frees the cable. The wire springs up. The parcel is empty!"
		],
		[
			"The last wire",
			"The wire fell off. Tell Pip to connect it again.",
			"Refill means fill again. Unroll undoes roll.",
			"|| the wire.",
			["Re", "connect"],
			["Un", "fill"],
			"Put the prefix meaning again before connect.",
			"Reconnect joins the wire again. The radio lights up. The box is empty!"
		],
	],
]

const REEF := [
	[
		[
			"Bell test",
			"Use ring to say what the bell is doing right now.",
			"An ending is a suffix. Add ing for a sound happening now. Jump → jumping.",
			"The bell is ||.",
			["ring", "ing"],
			["ed", "buzz"],
			"Start with ring. Which ending goes with is happening now?",
			"Ringing is happening now. A bubble bursts on Pip’s nose."
		],
		[
			"Motor test",
			"Use buzz to say what the motor is doing right now.",
			"An ending is a suffix. Add ing for an action in progress. Turn → turning.",
			"The motor is ||.",
			["buzz", "ing"],
			["ed", "ring"],
			"Find buzz. Finish with the ending for an action still going on.",
			"Buzzing means the motor is working. Bit’s ears start to hum."
		],
	],
	[
		[
			"Replay a splash",
			"Use jump to report what Pip did yesterday.",
			"Ed can put an action in the past. Yesterday I looked.",
			"Yesterday Pip ||.",
			["jump", "ed"],
			["ing", "play"],
			"Yesterday tells us this already happened. Add ed to jump.",
			"Jumped puts it in the past. A recording plays back the splash!"
		],
		[
			"Replay a squeak",
			"Use squeak to say what the wheel did yesterday.",
			"Ed can put an action in the past. Yesterday I looked.",
			"The wheel || yesterday.",
			["squeak", "ed"],
			["ing", "roll"],
			"Start with squeak. Yesterday needs the same ending as looked.",
			"Squeaked happened yesterday. The wheel sounds like a mouse!"
		],
	],
	[
		[
			"The speed dial",
			"Compare two wheels. Use fast for the one that wins.",
			"Add er to compare two. The sun is brighter than a lamp.",
			"This wheel is || than that one.",
			["fast", "er"],
			["est", "ly"],
			"Than is a clue. Fastest would mean fastest of all.",
			"Faster compares the wheels. Pip chooses the quicker one."
		],
		[
			"The sound dial",
			"Compare two bells. Use loud for the one you hear best.",
			"Add er to compare two. A hill is higher than a tent.",
			"This bell is || than that one.",
			["loud", "er"],
			["est", "ly"],
			"Look for than. The ending in brighter compares two things.",
			"Louder compares the bells. A crab puts on earmuffs."
		],
	],
	[
		[
			"Four signals",
			"Use strong for the signal that beats all three others.",
			"Est can pick out the top one. Pick the tallest of four towers.",
			"That is the || signal of all.",
			["strong", "est"],
			["er", "ly"],
			"Of all tells you to go beyond comparing just two.",
			"Strongest means none is stronger. The signal reaches the reef."
		],
		[
			"Three beams",
			"Use bright for the beam that outshines all the others.",
			"Est can pick out the top one. Pick the tallest of four towers.",
			"That is the || beam of all.",
			["bright", "est"],
			["er", "ly"],
			"Of all tells you to look for the ending in tallest.",
			"Brightest means the one with the most light. The reef glows."
		],
	],
	[
		[
			"The motor key",
			"Use help to describe the crab who lends Bit a key.",
			"Ful can mean full of something. Joy → joyful. Just one l.",
			"What a || crab!",
			["help", "ful"],
			["less", "full"],
			"The crab gives us help. Put help first and use ful with one l.",
			"Helpful has one l at the end. The crab turns the key."
		],
		[
			"The tiny gear",
			"Use care to say Pip takes great care with the gear.",
			"Ful can mean full of something. Joy → joyful. Just one l.",
			"Pip is so ||.",
			["care", "ful"],
			["less", "full"],
			"Pip is full of care. The ending ful has just one l.",
			"Careful keeps one l at the end. The gear slots neatly into place."
		],
	],
	[
		[
			"A slow turn",
			"Use slow to tell Bit how to turn the key.",
			"Ly can tell us how. A soft knock → knock softly.",
			"Turn the key ||.",
			["slow", "ly"],
			["ness", "ing"],
			"We want how he turns it. Use the same ending as softly.",
			"Slowly tells Bit how. The motor turns and the bell rings!"
		],
		[
			"A quiet start",
			"Use quiet to tell Pip how to start the motor.",
			"Ly can tell us how. A soft knock → knock softly.",
			"Start it ||.",
			["quiet", "ly"],
			["ness", "ing"],
			"We want how he starts it. Use the same ending as softly.",
			"Quietly tells Pip how. The motor hums and a bell rings!"
		],
	],
]

const RIVER := [
	[
		[
			"Make a roll",
			"Start with make. Tell Pip what Bit is doing now.",
			"Before ing, drop the final silent e in these words. Bake → baking.",
			"Bit is || a paper roll.",
			["Drop e", "ing"],
			["Keep e", "ed"],
			"Start with make. Remove the e. Fit ing to what is left.",
			"Make loses e before ing. The new paper rolls into the printer.",
			"make"
		],
		[
			"A diving pen",
			"Start with dive. Describe what the pen is doing now.",
			"Before ing, drop the final silent e in these words. Bake → baking.",
			"The pen is || into the ink.",
			["Drop e", "ing"],
			["Keep e", "ed"],
			"The e in dive is silent. Take it off before adding ing.",
			"Dive loses e before ing. A trail of black bubbles rises.",
			"dive"
		],
	],
	[
		[
			"The first line",
			"Start with write. What is the pen doing right now?",
			"Try a silent e. Ride loses its last e before ing. Ride → riding.",
			"The pen is || a line.",
			["Drop e", "ing"],
			["Keep e", "s"],
			"Think of ride and riding. Make the same change to write.",
			"Writing has no e. A long line curves up the paper.",
			"write"
		],
		[
			"The first curve",
			"Start with trace. Say what Bit is doing right now.",
			"Try a silent e. Ride loses its last e before ing. Ride → riding.",
			"Bit is || the picture.",
			["Drop e", "ing"],
			["Keep e", "s"],
			"The last e in trace works like the e in ride.",
			"Trace loses e before ing. Bit draws a curl in blue ink.",
			"trace"
		],
	],
	[
		[
			"The ink drum",
			"Start with tap. A crab is hitting the drum right now.",
			"Short vowel, one last consonant. Double it here. Hop → hopping.",
			"A crab is || the drum.",
			["Double p", "ing"],
			["Keep one p", "ed"],
			"Tap rhymes with cap. Keep its short sound with pp before ing.",
			"Tapping has two ps. Taping would mean using tape. The drum wakes up!",
			"tap"
		],
		[
			"A quick hop",
			"Start with hop. A frog is moving across the page now.",
			"Short vowel, one last consonant. Double it here. Tap → tapping.",
			"A frog is || on the page.",
			["Double p", "ing"],
			["Keep one p", "ed"],
			"Use pp to keep the short sound in hop. Add ing for right now.",
			"Hopping has two ps. Hoping is wishing for something. The frog jumps off!",
			"hop"
		],
	],
	[
		[
			"A sudden stop",
			"Start with stop. The printer shut down yesterday.",
			"This works before ed too. A short vowel and one last consonant. Clap → clapped.",
			"Yesterday it ||.",
			["Double p", "ed"],
			["Keep one p", "ing"],
			"Stop ends like hop. Double the p, then mark the past.",
			"Stopped needs pp before ed. The printer spits out an old ticket.",
			"stop"
		],
		[
			"The jumping light",
			"Start with skip. The light missed a page yesterday.",
			"This works before ed too. A short vowel and one last consonant. Clap → clapped.",
			"It || a page yesterday.",
			["Double p", "ed"],
			["Keep one p", "ing"],
			"Skip has a short vowel before one p. Double it and use the past ending.",
			"Skipped needs pp before ed. There’s the missing page!",
			"skip"
		],
	],
	[
		[
			"The ferry log",
			"Start with carry. Report what the ferry did last night.",
			"After a consonant, change y to i before ed in these words. Try → tried.",
			"It || the ink last night.",
			["y to i", "ed"],
			["Keep y", "ing"],
			"The r before y is a consonant. Swap y for i and add ed.",
			"Carry becomes carried. A squid signs the ferry log with a splat.",
			"carry"
		],
		[
			"The paper fan",
			"Start with dry. Report what the fan did yesterday.",
			"After a consonant, change y to i before ed in these words. Try → tried.",
			"It || the ink yesterday.",
			["y to i", "ed"],
			["Keep y", "ing"],
			"The r before y is a consonant. Change y to i before ed.",
			"Dry becomes dried. The ink stays put when Pip rubs it.",
			"dry"
		],
	],
	[
		[
			"A steady paw",
			"Start with copy. Bit is doing this right now.",
			"Keep y before ing, even after a consonant. Try → trying. Try → tried.",
			"Bit is || the picture.",
			["Keep y", "ing"],
			["y to i", "ed"],
			"The action is still happening. Before ing, leave the y alone.",
			"Copy keeps y in copying. Two little ears appear on the paper!",
			"copy"
		],
		[
			"A final test",
			"Start with try. The printer is still working on the picture.",
			"Keep y before ing, even after a consonant. Cry → crying. Cry → cried.",
			"It is || again.",
			["Keep y", "ing"],
			["y to i", "ed"],
			"Use ing for now. This ending lets y stay in the word.",
			"Try keeps y in trying. The ink spreads into two pointy ears!",
			"try"
		],
	],
]

const CAVES := [
	[
		[
			"Looking out",
			"Pip looks out of the cave. Which words fit his message?",
			"Homophones sound the same. I wear a pair of boots. I eat a juicy pear.",
			"I can | the blue |.",
			["see", "sea"],
			[],
			"Think of two eyes and two e’s. Which gap says what Pip can do?",
			"We see (s-e-e) with our eyes. The sea (s-e-a) is salt water. A wave rolls into the cave."
		],
		[
			"A blue wave",
			"Bit points to the water. Which word belongs in each gap?",
			"A pear grows on a tree. A pair of socks goes on my feet. The other words help me choose.",
			"The | is all I can |.",
			["sea", "see"],
			[],
			"Which gap names the water? Look for the letters ea, as in beach.",
			"A wave on the sea (s-e-a) rocks Bit’s boat. All he can see (s-e-e) is water!"
		],
	],
	[
		[
			"Behind the rock",
			"Call Pip over to this spot and ask him to listen.",
			"Hear has ear in it. Here points to a place, like where.",
			"Come | to | the bell.",
			["here", "hear"],
			[],
			"First say where Pip should come. Then say what he can do with his ears.",
			"Here is the spot. Hear is the action. The rocks ring like bells."
		],
		[
			"A tiny voice",
			"Bit wants to know if Pip can pick up a sound in this spot.",
			"Hear has ear in it. Here points to a place, like where.",
			"Can you | me from |?",
			["hear", "here"],
			[],
			"The first gap is about listening. The last one tells us where.",
			"Hear is about sound. Here means this spot. A tiny voice answers."
		],
	],
	[
		[
			"The chalk arrow",
			"Pip must use chalk. The arrow points the opposite way to left.",
			"Write means make words. Right can be a direction.",
			"Please | the word “|”.",
			["write", "right"],
			[],
			"First give the action for using chalk. Then name the direction.",
			"Write is the job. Right is the direction. A chalk door swings open."
		],
		[
			"A chalk note",
			"Turn the opposite way to left. Use the chalk after turning.",
			"Write means make words. Right can be a direction.",
			"Turn | and | a note.",
			["right", "write"],
			[],
			"A turn needs a direction. A note needs a writing action.",
			"Right gives the direction. Write tells us what to do. A door slides open."
		],
	],
	[
		[
			"The second voice",
			"Bit recognised a sound. The speaker had just arrived.",
			"Knew is the past of know. New describes something fresh.",
			"Bit | that voice was |.",
			["knew", "new"],
			[],
			"First say what Bit once knew. Then describe the voice he just heard.",
			"Knew tells us about Bit. New tells us about the voice. It says hello."
		],
		[
			"A fresh clue",
			"Pip has just found a fresh sign. Bit already recognised the code.",
			"Knew is the past of know. New describes something fresh.",
			"A | sign! Bit | the code.",
			["new", "knew"],
			[],
			"The sign is fresh. The second gap is something Bit did earlier.",
			"New describes the sign. Knew goes with Bit. The code opens a screen."
		],
	],
	[
		[
			"The hidden team",
			"Two friends left a guide light in that spot.",
			"Their means it belongs to them. There points to a place.",
			"They left | lamp over |.",
			["their", "there"],
			["they’re"],
			"Whose lamp is it? Then say where it is. They’re would mean they are.",
			"Their lamp belongs to the friends. There is the spot. The lamp flickers."
		],
		[
			"An echo returns",
			"Two voices call from one spot. Their bell is ringing.",
			"Their means it belongs to them. There points to a place.",
			"Over | I can hear | bell.",
			["there", "their"],
			["they’re"],
			"First point to a spot. Then say whose bell it is.",
			"There is the spot. Their shows who owns the bell. Sparks fly overhead."
		],
	],
	[
		[
			"Keep one pair of bugs",
			"Send one pair of bugs to the gate. Pip wants to come as well.",
			"Two counts. To points the way. Too can mean as well.",
			"Send | bugs | the gate. Pip comes |.",
			["two", "to", "too"],
			[],
			"A pair means two. The next gap gives a direction. End with as well.",
			"Two, to and too each have a job. A lamp shows a shiny metal paw!"
		],
		[
			"An extra seat",
			"Point to the left. Ask for a pair of seats as well.",
			"Two counts. To points the way. Too can mean as well.",
			"Go | the left. We need | seats |.",
			["to", "two", "too"],
			[],
			"Start with direction. Then count seats. The final gap means as well.",
			"To gives the direction. Two counts. Too adds the seats. A metal paw appears!"
		],
	],
]

const PIER := [
	[
		[
			"The station name",
			"Repair the first letter of Pip’s name. End the statement with a full stop.",
			"Names need capitals. A plain statement ends with a full stop. Bit is here.",
			"|ip is at the gate|",
			["P", "."],
			["p", "?"],
			"Start Pip’s name with a capital. A statement tells us something.",
			"Pip has a capital P. The full stop ends the line. A ticket slides out."
		],
		[
			"A name tag",
			"Fix Bit’s name. Finish this statement with a full stop.",
			"Names need capitals. A plain statement ends with a full stop. Pip is here.",
			"Here is |it|",
			["B", "."],
			["b", "?"],
			"A name always needs a capital, even in the middle of a sentence.",
			"Bit needs B. A full stop finishes the statement. A gate opens."
		],
	],
	[
		[
			"A question for Pip",
			"Ask Pip directly. Separate his name with a comma. End the question.",
			"When you call someone by name, set it apart. Bit, are you ready?",
			"Pip| is that our train|",
			[",", "?"],
			[".", "!"],
			"Pause after Pip with a comma. A question needs a question mark.",
			"The comma separates Pip’s name. The question mark asks for a reply. “Yes!”"
		],
		[
			"A question for Bit",
			"Ask Bit directly. Separate his name with a comma. End the question.",
			"When you call someone by name, set it apart. Pip, can you see me?",
			"Can you help| Bit|",
			[",", "?"],
			["!", "."],
			"Place the comma before the name this time. The question ends after Bit.",
			"The comma keeps the name separate. Bit answers, “Of course!”"
		],
	],
	[
		[
			"A loose ticket",
			"Show that just one fox named Pip owns the ticket. Finish the question.",
			"For one owner, add ’s to the name. This is Bit’s hat.",
			"Is that Pip|s ticket|",
			["’", "?"],
			[",", "."],
			"Put the high mark before s for ownership. End with a question mark.",
			"The apostrophe in Pip’s shows who owns it. Pip fishes it out of his boot."
		],
		[
			"A silver glove",
			"Show that the glove belongs to one robot named Bit. Finish the question.",
			"For one owner, add ’s to the name. This is Pip’s boot.",
			"Is this Bit|s glove|",
			["’", "?"],
			[",", "."],
			"Use an apostrophe in the name and a question mark at the end.",
			"Bit’s tells us it belongs to him. The glove points at the train."
		],
	],
	[
		[
			"The short reply",
			"Shorten I am. End with an exclamation mark to show excitement.",
			"An apostrophe can replace missing letters. We are → we’re.",
			"I|m on the train|",
			["’", "!"],
			[".", ","],
			"The a in am disappears. Put the high mark where it was.",
			"I’m means I am. The shout reaches the driver and the doors slide shut."
		],
		[
			"A fast message",
			"Shorten we are. End with an exclamation mark for excitement.",
			"An apostrophe can replace missing letters. You are → you’re.",
			"We|re on our way|",
			["’", "!"],
			[".", ","],
			"Put an apostrophe where the a was. Save the loud mark for the end.",
			"We’re means we are. The message races the train up the track."
		],
	],
	[
		[
			"A missing list",
			"Separate the first two things in the list. End this statement with a full stop.",
			"A comma separates items. We packed maps, ropes and flags.",
			"We need ink| pens and paper|",
			[",", "."],
			["’", "?"],
			"A comma goes between ink and pens. This line tells us what we need.",
			"Ink, pens and paper are three things. Bit prints a picture on the ticket."
		],
		[
			"Cargo list",
			"Separate the first two things in the list. End this statement with a full stop.",
			"A comma separates items. We packed pens, ink and maps.",
			"We found bells| lights and flags|",
			[",", "."],
			["’", "?"],
			"Separate bells from lights with a comma. End the statement with a dot.",
			"Bells, lights and flags make three things. The flags show a silver paw."
		],
	],
	[
		[
			"A secret question",
			"Fix Pip’s name. Ask him directly if he recognises the picture.",
			"A name needs a capital. Separate it when calling someone. Bit, is that you?",
			"|ip| is this our friend|",
			["P", ",", "?"],
			["p", "!"],
			"Use a capital, a comma after the name and a question mark at the end.",
			"Pip leans in. Two pointy ears. A shiny paw. A smiling face. “It’s Bit!”"
		],
		[
			"Look closely",
			"Fix Pip’s name. Ask him directly if he can see the final picture.",
			"A name needs a capital. Separate it when calling someone. Bit, is that you?",
			"Can you see it| |ip|",
			[",", "P", "?"],
			["p", "!"],
			"First separate the name with a comma. Then fix its capital and end the question.",
			"Pip sees the ears, the paw and a familiar smile. “Hang on. That’s Bit!”"
		],
	],
]

const FESTIVAL := [
	[
		[
			"Power the tower",
			"Use connect. Join the tower to the radio again.",
			"A prefix changes the meaning. Refill means fill again.",
			"Let’s || the tower.",
			["re", "connect"],
			["un", "build"],
			"Keep connect. Put the prefix that means again in front of it.",
			"Reconnect joins the wire again. Every light in the tower flicks on."
		],
		[
			"Open the case",
			"Use zip. Undo the zip on Pip’s case.",
			"A prefix changes the action. Unpack undoes pack.",
			"Let’s || the case.",
			["un", "zip"],
			["re", "lock"],
			"Which prefix undoes the action? Put it before zip.",
			"Unzip opens the case. A tower of coloured lights springs out."
		],
	],
	[
		[
			"The live picture",
			"Start with wave. Describe what the crew are doing right now.",
			"Drop the silent e in this pattern. Smile → smiling.",
			"The crew are ||.",
			["Drop e", "ing"],
			["Keep e", "ed"],
			"Start with wave. Take off the silent e before ing.",
			"Wave becomes waving. The camera lights up and every paw waves at Bit!",
			"wave"
		],
		[
			"A last dance",
			"Start with dance. Describe what the crew are doing right now.",
			"Drop the silent e in this pattern. Smile → smiling.",
			"The crew are ||.",
			["Drop e", "ing"],
			["Keep e", "ed"],
			"Drop the silent e from dance. Add the ending for right now.",
			"Dance becomes dancing. The camera catches Pip doing a moonwalk.",
			"dance"
		],
	],
	[
		[
			"A tiny delay",
			"Tell the crew to wait for the bell before they cheer.",
			"Until gives a stopping point. Wait until the door opens.",
			"| | |",
			["Stay quiet", "until", "the bell rings."],
			["because"],
			"Begin with what to do. Until tells us when the wait ends.",
			"Until gives the bell a job. Everyone holds their breath. Ding!"
		],
		[
			"The right moment",
			"Make sure the light comes on before the crew speak.",
			"Until gives a stopping point. Wait until the door opens.",
			"| | |",
			["Wait", "until", "the light shines."],
			["because"],
			"Start with what the crew should do. Use until to tell them when to stop.",
			"The crew wait until the lamp glows. A microphone pops up!"
		],
	],
	[
		[
			"The reason why",
			"Say why we can hear Pip. The microphone is on.",
			"Because introduces a reason. I smiled because I was happy.",
			"| | |",
			["We hear Pip", "because", "the mic is on."],
			["but"],
			"Start with what happens. Put because before the reason.",
			"Because joins the sound to its cause. Pip tries a very small roar."
		],
		[
			"The big grin",
			"Tell us why the crew are smiling. Bit has come back.",
			"Because introduces a reason. We cheer because we are happy.",
			"| | |",
			["We smile", "because", "Bit is back."],
			["but"],
			"Say how we react, then give the reason with because.",
			"Because explains the smiles. Bit grins so hard his ears wiggle."
		],
	],
	[
		[
			"The whole crew",
			"Say they are here with a banner that belongs to them.",
			"They’re means they are. Their shows who owns something. There is a place.",
			"Look! | here with | banner.",
			["They’re", "their"],
			["There", "there"],
			"The first gap means they are. The banner belongs to the crew.",
			"They’re here! Their banner rolls out. Bit squints at the giant letters."
		],
		[
			"Bright flags",
			"Say they are waving flags that belong to them.",
			"They’re means they are. Their shows who owns something. There is a place.",
			"Wow! | waving | flags.",
			["They’re", "their"],
			["There", "there"],
			"Use the short form of they are first. Then tell us whose flags they are.",
			"They’re waving their flags. The flags spell a message in giant letters."
		],
	],
	[
		[
			"Say it to Bit",
			"Thank Bit directly. Put a comma before his name and finish with a cheer.",
			"A name can come last when you call someone. Well done, Pip!",
			"| || |",
			["Thank", "you", ",", "Bit!"],
			["?"],
			"Start with Thank. Keep you before the comma. End with Bit’s name.",
			"Thank you, Bit! All six stations light up together. The banner is for him!"
		],
		[
			"A sky full of love",
			"Send Bit the crew’s love. Separate his name with a comma.",
			"When calling a name at the end, put a comma before it. Great job, Pip!",
			"| || |",
			["We love", "you", ",", "Bit!"],
			["?"],
			"Start with We love. Put the comma after you, before Bit’s name.",
			"We love you, Bit! The six stations flash a giant heart in the sky."
		],
	],
]

const BANK := [DOCKS, REEF, RIVER, CAVES, PIER, FESTIVAL]

# Both transmissions for a job teach the same move. The festival revisits
# earlier repairs, so choose by job rather than assuming one per channel.
const START := ["radio-first", "radio-first-help", "radio-first-example"]
const ENDING := ["radio-last", "radio-last-help", "radio-last-example"]
const DROP := ["radio-tool", "radio-tool-help", "radio-drop"]
const DOUBLE := ["radio-tool", "radio-tool-help", "radio-double"]
const LETTER := ["radio-tool", "radio-tool-help", "radio-letter"]
const SOUND := ["radio-sound", "homophones-help", "homophones-example"]
const COPY := ["radio-copy", "radio-copy-help", "radio-copy-example"]
const MESSAGE := ["message-ask", "message-help", "message-example"]
const LESSONS := [
	[START, START, START, START, START, START],
	[ENDING, ENDING, ENDING, ENDING, ENDING, ENDING],
	[DROP, DROP, DOUBLE, DOUBLE, LETTER, LETTER],
	[SOUND, SOUND, SOUND, SOUND, SOUND, SOUND],
	[COPY, COPY, COPY, COPY, COPY, COPY],
	[
		START, DROP, ["command-ask", "command-help", "command-example"],
		MESSAGE, SOUND, MESSAGE
	],
]


static func job(index: int, run: int) -> Dictionary:
	var channel := floori(index / float(PER_CHANNEL))
	var row: Array = BANK[channel][index % PER_CHANNEL][run % 2]
	var answer: Array = row[4].duplicate()
	var pieces: Array = answer + row[5]
	# A stable shuffle keeps the same shelf when a player returns mid-repair.
	var rng := RandomNumberGenerator.new()
	rng.seed = 19231 + index * 257 + run * 1013
	for i in range(pieces.size() - 1, 0, -1):
		var other := rng.randi_range(0, i)
		var temp: String = pieces[i]
		pieces[i] = pieces[other]
		pieces[other] = temp
	if pieces.slice(0, answer.size()) == answer:
		pieces.append(pieces.pop_front())
	var stem: String = row[8] if row.size() == 9 else ""
	return {
		"title": row[0],
		"goal": row[1],
		"model": row[2],
		"frame": row[3],
		"answer": answer,
		"pieces": pieces,
		"clue": row[6],
		"result": row[7],
		"stem": stem,
		"lesson": LESSONS[channel][index % PER_CHANNEL],
	}


static func transform(stem: String, tool: String) -> String:
	match tool:
		"Drop e":
			return stem.trim_suffix("e")
		"Double p":
			return stem + "p"
		"y to i":
			return stem.trim_suffix("y") + "i"
		_:
			return stem


static func message(task: Dictionary, filled: Array) -> String:
	var segments: PackedStringArray = task.frame.split("|")
	var text := segments[0]
	for i in filled.size():
		var part: String = filled[i]
		if part.is_empty():
			part = "[%d]" % (i + 1)
		elif i == 0 and not task.stem.is_empty():
			part = transform(task.stem, part)
		text += part + segments[i + 1]
	return text


static func reply(index: int, task: Dictionary, filled: Array) -> String:
	# Respond to a plausible word with a different meaning. Otherwise give the job's first clue.
	var chosen: String = transform(task.stem, filled[0]) if task.stem else filled[0]
	chosen = (chosen + filled[1]).to_lower()
	var contrasts := {
		"relock": "Relock would lock the box again. We want it open. Which part means undo?",
		"retie": "Retie makes another knot. We need the knot undone. Try the prefix for undoing.",
		"rewind": "Rewind would wind the cable up again. We need the cable to stretch out.",
		"refold": "Refold means fold again. We need the map open. Which prefix undoes fold?",
		"reread": "Reread means read again. Bit read the letter wrongly. Which prefix means wrongly?",
		"replug": "The plug needs to come out. Re would plug it in again. Which prefix undoes an action?",
		"fastest": "Fastest picks a winner from a group. Look for than. We only want to compare two wheels.",
		"loudest": "Loudest picks a winner from a group. Look for than. We only want to compare two bells.",
		"stronger": "Stronger compares two. Here we need the strongest signal of all. Change the ending.",
		"brighter": "Brighter compares two. We want the top beam of all. Which ending goes with all?",
		"helpless": "Helpless means unable to help yourself. Our crab gives help. Change the ending.",
		"careless": "Careless means taking too little care. Pip took great care. Try another ending.",
		"helpfull":
		"Full is a word by itself. The ending ful only needs one l. Try changing just the ending.",
		"carefull":
		"Full is a word by itself. The ending ful only needs one l. Try changing just the ending.",
		"slowness": "Slowness names a quality. The action needs a word for how. Try the ending in softly.",
		"quietness": "Quietness names a quality. We want how Pip starts the motor. Try the ending in softly.",
		"taping": "Taping would stick tape to the drum. For little taps, keep the short a by doubling p.",
		"hoping": "Hoping means wishing. The frog needs to jump. Keep the short o by doubling p.",
		"rezip": "Rezip would close the case again. We need it open. Try the prefix for undoing.",
	}
	if chosen in contrasts:
		return contrasts[chosen]
	if index >= 24 and index <= 29 and "’" in filled and not "’" in task.answer:
		return "The high mark is an apostrophe. A comma sits down low. Check which mark goes in the gap."
	if index in [26, 27] and "," in filled:
		return "A comma sits down low. For a missing letter or an owner we use the high mark, an apostrophe."
	if index == 22 and "they’re" in filled:
		return "Try replacing they’re with they are. Does it fit? Their is for owners. There points to a place."
	return task.clue
