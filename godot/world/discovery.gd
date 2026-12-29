extends RefCounted

## Bit reacts to a toy when the player investigates and to the world
## changing when a station works. Nothing here predicts a puzzle answer.
## Each pair gives a discovery and the consequence of powering the device.
const REACTIONS := {
	"charger": ["My ears tickle near those batteries!", "Full power! The lights came on."],
	"fan": ["Careful, Pip. That fan could fluff your tail.", "Feel that breeze!"],
	"rocket": ["Do you think it has room for a robot?", "Our rocket is off!"],
	"dish": ["That dish can hear a pin drop in space.", "The dish is picking something up!"],
	"tower": ["Hello? Is anybody out there?", "The tower is sending a call."],
	"radio": ["I can hear my own echo. Echo!", "The radio crackles into life."],
	"doorbell": ["Is anyone home?", "Ding! The tower doorbell lights up!"],
	"talking_door": ["I think the bell wants to talk.", "It spoke! The door swung open!"],
	"scope": ["You can see my house from here!", "The telescope is looking for a clue."],
	"mirror": ["That robot in the mirror looks just like me.", "The mirror caught the light!"],
	"beam": ["One last turn, Captain.", "The light reached the gate!"],
	"rescue": ["Look who’s peeking out of that ring!", "A baby star is coming aboard!"],
	"valve": ["Which way do I twist this thing?", "The valve is open!"],
	"hoist": ["I’d like a turn in that crane.", "Up goes the crate!"],
	"heater": ["Good thing I brought my fluffy socks.", "The heater is glowing!"],
	"lamp": ["This light needs our help.", "It’s shining!"],
	"ice": ["Brrr. Even my circuits feel chilly.", "The ice slid apart!"],
	"stack": ["I think one crate is full of biscuits.", "That crate is on its way!"],
	"cart": ["Can I ride on top?", "There goes the trolley!"],
	"ticket": ["Paper goes in. A message comes out!", "The printer is working!"],
	"tray": ["I can smell the icing!", "Tea is served!"],
	"hamper": ["I’d better check for crumbs.", "Our box is packed!"],
	"stall": ["Pip, please save me one with a cherry.", "The café is open!"],
	"banners": ["I stitched the tiny paws myself!", "Up go the banners!"],
	"clock": ["Did I wind that clock this morning?", "The hands are moving!"],
	"signals": ["The signal is waiting for us.", "Our lights came on!"],
	"train": ["Any window seats left?", "The train is moving!"],
	"show": ["I packed a whole box of fireworks.", "Look up! Here comes the sky show."],
	"tracks": ["Did something step here?", "The prints are glowing!"],
	"crystals": ["Even a whisper comes back in here.", "A little light shows the way."],
	"sign": ["All these signs make me dizzy.", "The sign lights up!"],
	"passage": ["Something is moving behind those doors.", "It’s safe to go into the tunnel."],
	"cave": ["A soft hello might help.", "Hello, Flick! We’re glad you’re here."],
	"bookcase": ["I hope they have a book about robots!", "The shelves are ready."],
	"desk": ["This pen is almost as big as Pip.", "The pen can write again!"],
	"diary": ["There’s a smudge on this page.", "I can read the words again!"],
	"flick": ["Flick waves with a wing.", "Look at Flick fly!"],
	"family": ["Flick is listening for an answer.", "Flick’s family is here!"],
	"floats": ["I packed my rubber duck.", "The platform floats!"],
	"wheel": ["I bet this thing splashes.", "The big wheel is turning!"],
	"shell": ["A shell on the bow for good luck!", "The little boat is afloat!"],
	"gears": ["There’s sand between the teeth.", "The gears are turning!"],
	"fold": ["I saw something shine down there.", "Look! A fold of silver paper."],
	"beacon": ["It’s a long way up to the lantern room.", "The lighthouse beam is searching."],
	"boat": ["The light can guide a little boat.", "It’s a tiny paper boat!"],
	"net": ["This net could catch a cloud.", "Ready to catch that boat!"],
	"river": ["Keep your tail out of the ink, Pip!", "We caught the pages!"],
	"pages": ["Ink on my paws. Wait, I don’t have paws.", "Loose pages! Follow the river."],
	"drawbridge": ["I wonder what’s on the other side.", "The bridge came down!"],
	"nest": ["It looks cosy in that nest.", "A flutter of wings!"],
	"book": ["Come on down, little book.", "A soft landing for our friend!"],
	"keeper": ["Anyone home up there?", "Wick came out to meet us!"],
	"orbit": ["Watch those little wings.", "The moths are flying in circles!"],
	"base": ["That looks like a good place for a lamp.", "Now we have a base."],
	"frame": ["Those posts will hold our lantern.", "The frame fits!"],
	"forge": ["There’s a pocket of sunshine inside.", "A soft glow for the moths!"],
	"path": ["I can see the way home.", "Flick is lighting the path!"],
	"flock": ["Those wings look like little sails.", "The moths are coming in!"],
	"gate": ["Just a little further, friends.", "Everyone is home. Thank you, Captain!"],
}

const STARS := ["Sunny", "Peach", "Mint"]
const TOYS := ["comet", "biscuit", "letter", "bubble", "paper plane", "moth"]
const CATCH := [
	"I caught your comet!",
	"I caught the biscuit!",
	"I caught your letter!",
	"I caught the bubble! Pop!",
	"I caught your plane!",
	"The moth landed on me!"
]
const FINISH := [
	"All three stars are home. Look at that paw!",
	"Look up! Here comes the sky show.",
	"You brought Flick’s family together!",
	"A little paper boat! Where did it come from?",
	"Wick gave us a clue. The moths need a soft light!",
	"Every moth is home. Thank you, Captain!"
]
const NAMES := {
	"charger": "batteries",
	"fan": "fan",
	"rocket": "rocket",
	"dish": "dish",
	"tower": "tower",
	"radio": "radio",
	"doorbell": "bell",
	"talking_door": "bell",
	"scope": "telescope",
	"mirror": "mirror",
	"beam": "mirror",
	"rescue": "star",
	"valve": "wheel",
	"hoist": "crane",
	"heater": "heater",
	"lamp": "lamp",
	"ice": "ice",
	"stack": "crates",
	"cart": "cart",
	"ticket": "printer",
	"tray": "tray",
	"hamper": "box",
	"stall": "stall",
	"banners": "flags",
	"clock": "clock",
	"signals": "lights",
	"train": "train",
	"show": "train",
	"tracks": "blue paw",
	"crystals": "crystals",
	"sign": "sign",
	"passage": "doors",
	"cave": "doors",
	"bookcase": "shelves",
	"desk": "desk",
	"diary": "pen",
	"flick": "Flick",
	"family": "Flick",
	"floats": "raft",
	"wheel": "wheel",
	"shell": "boat",
	"gears": "gears",
	"fold": "paper",
	"beacon": "lighthouse",
	"boat": "lighthouse",
	"net": "net",
	"river": "net",
	"pages": "net",
	"drawbridge": "bridge",
	"nest": "nest",
	"book": "book",
	"keeper": "Wick",
	"orbit": "lamp",
	"base": "workshop",
	"frame": "workshop",
	"forge": "lantern",
	"path": "gate",
	"flock": "gate",
	"gate": "gate"
}


static func invite(scene: String, episode: int) -> String:
	var item: String = NAMES[scene]
	if item not in ["Flick", "Wick"]:
		item = "the " + item
	var key := "F" if Input.get_connected_joypads().is_empty() else "Pad Y"
	return "Tap %s to send Bit a %s!  •  %s" % [item, TOYS[episode], key]


static func caught(episode: int, passes: int) -> String:
	var extra := "  %d passes!" % passes if passes > 1 else "  Again?"
	return CATCH[episode] + extra


static func cue(scene: String, fixed: bool, zone: int) -> String:
	if scene == "rescue" and fixed:
		return STARS[zone] + " is coming aboard!"
	return REACTIONS[scene][1 if fixed else 0]
