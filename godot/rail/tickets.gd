extends RefCounted

## Each sample is a proof of feasibility and a guide, never an answer mask.
## Rows contain the story and [corners, trees, stops, constraint, scale].
const LENGTH := 24
const TOY := LENGTH
const MARKS := 0
const TURNS := 1
const SCALE := 2
const MAPS := ["The missing track", "Blossom Falls", "Cinnamon Valley", "The winged cloud", "Train table"]
const DIALOGUE := [
	"Cloudline Express! He’s got a train, a whistle and a very smart hat. But no track!",
	"A ticket just blew in through the window. It says, pick up the first star at Blossom Falls. Who sent it?",
	"A second ticket! It’s covered in glitter, and it smells of cinnamon. I know that smell!",
	"Look! That cloud has a tail. And wings. Flick, do you think your family’s planning something?",
	"A whole train full of birthday buns! One for every friend we’ve made. Happy birthday, Flick!",
]
const ROWS := [
	[
		"Whistle test",
		"Draw a line from Flick to the flag.",
		"Tap the next square or go straight to the flag.",
		"Toot toot! The engine wakes up. A tiny ticket flutters past.",
		"A3 I3",
		"",
		"",
		0,
		1
	],
	[
		"The blue pines",
		"Take the track around the trees.",
		"Turn on a clear square before the pines. The track will bend itself.",
		"The pines tickle Flick’s nose. His sneeze blows the ticket away!",
		"A4 C4 C2 I2",
		"D3 D4 E4 F4 F5 G3",
		"",
		0,
		1
	],
	[
		"An extra passenger",
		"Collect the star, then go to the flag.",
		"Lay track through F2. The star will hop on when the train arrives.",
		"The star gives Pip and Bit a gift each. A ticket sails towards the water tower!",
		"A2 F2 F5 I5",
		"D3 D4 G2 H2",
		"F2",
		0,
		1
	],
	[
		"A pair of bends",
		"Use exactly 2 turns from here to the flag.",
		"Every bend is one quarter turn. Go up, then back across.",
		"Bit checks his new compass. Two quarter turns! Flick is facing the way he came.",
		"A4 C4 C2 I2",
		"E4 F4 E5 F5 D3",
		"",
		1,
		1
	],
	[
		"The water tower",
		"Pick up both stars. Stop at 3 turns.",
		"Meet star 1 before star 2. Try travelling straight up into the flag at the end.",
		"Two stars, three turns. Pip looks through his new spyglass. There’s the ticket, in a puddle!",
		"A5 D5 D2 I2 I1",
		"D1 E5 F4 B3 H4",
		"C5 F2",
		1,
		1
	],
	[
		"Petal tunnel",
		"Use 4 turns to visit the star and come back to this row.",
		"Go up, travel across and come down before the flag.",
		"The ticket is soggy. Two words appear as it dries. Blossom Falls!",
		"A4 C4 C2 G2 G4 I4",
		"D3 E4 F4 E5 E3",
		"E2",
		1,
		1
	],
	[
		"Blossom Falls",
		"Pick up a star at D3. Then reach the flag.",
		"Follow column D down to row 3. That square is D3.",
		"The star has a parcel. It sounds as if something inside is jingling.",
		"A4 D4 D3 I3",
		"E4 F4 B2 G5",
		"D3",
		0,
		1
	],
	[
		"Hide and seek",
		"Find the star at F5. Then reach the flag.",
		"Look below the letter F and across from number 5.",
		"Bit finds a little silver bell and fits it to the train.",
		"A3 C3 C5 I5",
		"B4 D3 F2 F4 H3",
		"F5",
		0,
		1
	],
	[
		"Ticket for two",
		"Go to C4 before G2. Take both stars to the flag.",
		"Collect stars in ticket order, starting at C4.",
		"The stars brought ribbon for a parcel. Who is it for?",
		"A2 C2 C4 E4 E2 I2",
		"D2 D3 E5 G4 H1",
		"C4 G2",
		0,
		1
	],
	[
		"A royal visit",
		"Visit B2, then E5, then H5.",
		"One letter tells you the column. The number tells you the row.",
		"Three guests brought a paper crown. A little big for a star!",
		"A4 B4 B2 E2 E5 I5",
		"A2 C3 C4 D4 F2 F3 F4",
		"B2 E5 H5",
		0,
		1
	],
	[
		"A sleepy star",
		"Visit G3 after D5. Then reach the flag.",
		"Read “after” carefully. D5 comes first.",
		"The sleepy star hands Flick a paper bag and starts to snore.",
		"A3 D3 D5 G5 G3 I3",
		"E2 E3 E4 F2 F4 H5",
		"D5 G3",
		0,
		1
	],
	[
		"Back for the bag",
		"Visit F2, D4 and G5 in that order.",
		"Sometimes you need to turn back to the left on a different row.",
		"The bag still feels warm. There’s a new ticket inside!",
		"A2 F2 F4 D4 D5 I5",
		"C3 E3 G2 H3 B5 F6",
		"F2 D4 G5",
		0,
		1
	],
	[
		"Cinnamon Valley",
		"Build exactly 10 km of track to the flag.",
		"Here each new square adds 1 km. The start counts as zero.",
		"Ten sections. Ten kilometres. One very curious dragon.",
		"A2 D2 D4 I4",
		"E2 E3 F5 G2 B3",
		"",
		2,
		1
	],
	[
		"The long rails",
		"Reach the flag in 16 km.",
		"Each new square adds 2 km. Count in twos.",
		"Bit puts up a sign. Eight sections at two kilometres each!",
		"A3 I3",
		"D2 E2 F4 E4 G4",
		"",
		2,
		2
	],
	[
		"Double distance",
		"Visit E4 and make a 20 km route.",
		"Two kilometres per step. How many steps make 20 km?",
		"The star brought a spoon as long as a canoe.",
		"A3 C3 C4 G4 G3 I3",
		"D3 E3 F3 H4 B4",
		"E4",
		2,
		2
	],
	[
		"A glittery bridge",
		"Make a 36 km journey with one star.",
		"Here each step is 3 km. Try 10 steps, then 2 more.",
		"The glitter from the bridge sticks to Flick’s nose.",
		"A4 C4 C2 F2 F4 I4",
		"D3 D4 D5 E3 G2 H3",
		"E2",
		2,
		3
	],
	[
		"Honey halt",
		"Visit D2 then G4 in exactly 50 km.",
		"Use jumps of 5 km. Five pairs of jumps make ten jumps.",
		"There’s a sticky honey jar in the parcel. The lid is loose.",
		"A2 D2 D4 I4",
		"E2 F3 B4 H2 C5",
		"D2 G4",
		2,
		5
	],
	[
		"One more bend",
		"Pick up the star and make 60 km.",
		"Count in fives. Go two rows down to the star and then back up.",
		"The smell gives it away. Somewhere, someone is baking.",
		"A3 D3 D5 F5 F3 I3",
		"C4 E3 E4 F2 H4",
		"E5",
		2,
		5
	],
	[
		"The winged cloud",
		"Visit E2 after C4. Use exactly 2 turns.",
		"Stay on row 4 until you pass C4. Start your climb before the trees.",
		"The cloud just sneezed. Flick sneezes back.",
		"A4 D4 D2 I2",
		"E3 E4 E5 F3 H4",
		"C4 E2",
		1,
		1
	],
	[
		"Where is the hat?",
		"Reach the flag in 24 km via F2.",
		"A 2 km step means 12 steps in all.",
		"A gust lifts Flick’s hat off. The wind smells of cinnamon too.",
		"A4 B4 B2 G2 G4 I4",
		"C3 D4 D5 F3 F4 H2",
		"F2",
		2,
		2
	],
	[
		"Sticky wheels",
		"Visit F4 after B2. Stop at 4 turns.",
		"The honey is leaking. Go down to row 4, then back up.",
		"The cloud reaches out a claw to tighten the lid. Thank you, cloud!",
		"A2 D2 D4 G4 G2 I2",
		"C3 E2 E3 F2 H5",
		"B2 F4",
		1,
		1
	],
	[
		"Parcel post",
		"Use 42 km to deliver to C5, F2, then H2.",
		"Count in threes. Ten steps cover 30 km. Four more add 12 km.",
		"Three parcels delivered. Three pairs of wings flutter in the clouds.",
		"A3 C3 C5 F5 F2 I2 I3",
		"B4 D3 D4 E2 E3 G3 G4",
		"C5 F2 H2",
		2,
		3
	],
	[
		"Back for the crown",
		"Visit E2 before C4, then H5. Use 6 turns.",
		"Go left between E2 and C4. Rise before the last turn towards the flag.",
		"The crown fits Flick. The parcel is for him!",
		"A2 E2 E4 C4 C5 H5 H3 I3",
		"B4 D3 F2 F4 G3 I5",
		"E2 C4 H5",
		1,
		1
	],
	[
		"Birthday special",
		"Go to D5, then G2, then H4. Make a 30 km journey.",
		"Each step adds 2 km. Make 15 steps to bring everyone home.",
		"The cloud opens. Flick’s family are waiting with the biggest tray of buns in the sky.",
		"A3 D3 D5 G5 G2 H2 H4 I4",
		"B5 C2 E3 E4 F3 H5",
		"D5 G2 H4",
		2,
		2
	],
	[
		"Train table",
		"Build any track. Run the train as often as you like.",
		"Tap a track to roll back to that square. Undo also works after a test ride.",
		"",
		"A3 I3",
		"",
		"",
		0,
		1
	]
]
