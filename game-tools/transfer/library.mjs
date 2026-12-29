import { build, choose } from './cards.mjs'

export const library = {
  // Canopy Bridge • down from the treetops and on to a trail of ink
  108: [
    choose(
      'Four acorns rattle in a box by the bridge. Three acorns are carved into the lock. A squirrel drops two more on Bit.',
      'How many acorns are carved into the lock?',
      ['Three', 'Four', 'Two'],
      'Mark “carved”. Look for the number on that line. Leave the loose acorns where they are.',
      'Three acorns are carved into the lock. Bit taps three times. The squirrel taps back.',
    ),
    choose(
      'Pip follows a row of circles up the post. A spiral marks the bridge key. A square marks the key to the biscuit tin.',
      'Which shape marks the key for the bridge?',
      ['A spiral', 'A square', 'A circle'],
      'Find “bridge key”. Go back to the start of that sentence. Which shape belongs with this key?',
      'The bridge key has a spiral. Pip tries it in the lock. Bit pockets the square key for later.',
    ),
  ],
  109: [
    choose(
      'In the wind the vine rocks gently from side to side, like a baby’s cradle. The sign on it rocks too.',
      'Which word means the same as “rocks” here?',
      ['Sways', 'Falls', 'Spins'],
      'Use the cradle clue. Does it go round, drop down or move first one way and then the other?',
      'A cradle sways from side to side. The sign swings close enough for Bit to catch it.',
    ),
    choose(
      'Pip pulls the vine until it is taut. The loose loop is gone. When he plucks the vine, it twangs like a guitar string.',
      'How does the vine feel now?',
      ['Pulled tight', 'Loose and soft', 'Curled in a loop'],
      'Find what happened to the loose loop. Picture a guitar string ready to play.',
      '“Taut” means pulled tight. A loose loop would flop. The twang wakes the bridge keeper’s bell.',
    ),
  ],
  110: [
    build(
      'The bridge has a round wheel with a handle. It needs one full turn. Tell Bit what to do.',
      'Build a command for Bit.',
      ['Turn', 'that', 'wheel.'],
      'Give the action first. Use the pointing word next to the thing you want Bit to move.',
      '“Turn” is the action. “That wheel” shows what to turn. The bridge rolls down with a rumble.',
    ),
    build(
      'A peg made of wood is stuck in the bridge gears. The gears can move once the peg is free.',
      'Give Bit the order to release the peg.',
      ['Free', 'the', 'wooden', 'peg.'],
      'Start with the action. Put the word for the material just before the thing it describes.',
      '“Free” gives the order. “Wooden” describes the peg. The gears spin and the bridge comes down.',
    ),
  ],
  111: [
    choose(
      '“I can hardly lift this wing. It feels so ___,” says the book. Pip offers a rest.',
      'Which spelling means the wing has little strength?',
      ['weak', 'week', 'wake'],
      'One spelling names seven days. The book is talking about how strong its wing feels.',
      '“Weak” means lacking strength. A week is seven days. Pip holds up a branch for the wing.',
    ),
    choose(
      'The book is too shy to speak. Pip offers a pencil. “You can ___ your answer on my sleeve.”',
      'Which word means to make words with a pencil?',
      ['write', 'right', 'white'],
      'The action starts with a silent letter, like “wrap”. The other sound-alike can mean correct.',
      '“Write” starts with a silent w. The book writes “Hello” in six colours on Pip’s sleeve.',
    ),
  ],
  112: [
    choose(
      'A little lock holds the book’s heavy cover shut. The book gives Bit a key. “Please unlock it so I can flap.”',
      'What is the book asking Bit to do?',
      ['Open the lock', 'Shut the lock', 'Paint the lock'],
      'What happens when you lock something? Think of “un” as a way to reverse that action.',
      'Locking fastens the cover. Unlocking releases it. The book stretches one wing.',
    ),
    choose(
      'The book’s wing is caught on a hook. “I hooked my bag there earlier,” says Pip. “Let me unhook your wing.”',
      'How will Pip help the book?',
      ['Lift it off the hook', 'Put it on the hook', 'Polish the hook'],
      'Compare “hook” with “unhook”. If the wing is already on the hook, what would undo that?',
      '“Unhook” reverses “hook”. Pip lifts the wing clear. It flaps straight into his whiskers.',
    ),
  ],
  113: [
    build(
      'A low tunnel runs under some leaves. Show the book how to dip down and fly through it.',
      'Send a direction using a word for “under”.',
      ['Swoop', 'beneath', 'those', 'leaves.'],
      'Start with the flying action. Then say how low to go. Keep “those” with the things overhead.',
      '“Beneath” means under. The book swoops below the leaves and lands with a tiny bow.',
    ),
    build(
      'Pip sets down his bag. There is a quiet spot next to it where the little book can take a break.',
      'Give Pip’s direction for a rest.',
      ['Rest', 'beside', 'my', 'bag.'],
      'Lead with the action. Follow it with the word for “next to”, then name the object.',
      '“Beside” places the book next to Pip’s bag. It settles there and closes its cover.',
    ),
  ],
  114: [
    choose(
      'The sign reports a missing chapter. “The book with three ribbons ___ for help.”',
      'Which word completes the report in the present tense?',
      ['cries', 'cry', 'crying'],
      'Leave out “with three ribbons” for a moment. How many books are calling?',
      'Just one book cries. The three ribbons describe it. Pip kneels down to listen.',
    ),
    choose(
      'It is raining. The talking sign warns us, “The letters on this page ___ together in the wet.”',
      'Which verb matches what the letters do now?',
      ['run', 'runs', 'running'],
      'Who or what does the action? Try replacing “The letters on this page” with “They”.',
      'Many letters run together, just as “they run” fits. A purple trickle leads off the page.',
    ),
  ],
  115: [
    choose(
      'Bit calls to the little book. “Pip and I spotted some ink. We can follow it for you.”',
      'Who does Bit mean by “We”?',
      ['Bit and Pip', 'Pip and the book', 'Bit and the book'],
      'Find out who is speaking. That is who “I” means. Who else was with the speaker?',
      'Bit is speaking, so “Pip and I” means Pip and Bit. Together they set off after the ink.',
    ),
    choose(
      'Two drops of ink fell off a page onto a leaf. Pip watched them roll down the leaf and fall into the river.',
      'What does “them” stand for?',
      ['The two drops', 'The page', 'The leaf'],
      'Try each answer in place of “them”. Which answer means more than one thing and can roll?',
      '“Them” stands for the two drops. Neither the leaf nor the page rolled. Pip peers into the water.',
    ),
  ],
  116: [
    choose(
      'A wheel turns in the river. Its front is clean. Bit peeks round the back and sees words stuck to the wood.',
      'Where should Pip look for the missing paper?',
      ['Behind the wheel', 'In front of the wheel', 'On top of the wheel'],
      'Where did Bit have to look before he saw the words? The clean side can wait.',
      '“Round the back” means behind the wheel. Pip finds a paper scrap and spots more in the river.',
    ),
    choose(
      'The bank is bare. Across the water, wet pages poke out between tall green reeds. A frog sits under a rock.',
      'Where would Bit find the wet pages?',
      ['Among the reeds', 'Under the rock', 'On the bare bank'],
      'Find “between”. Picture the plants on either side of the pages. Who is at the rock?',
      'The pages sit among the reeds. The frog is under the rock. Bit waves to Pip for a net.',
    ),
  ],

  // Ink River • a careful rescue and two witnesses
  117: [
    choose(
      'Only a low boat can slip under the bridge. On the far side, ink rains down. We need a roof to stay dry.',
      'Which boat can make the trip and keep us dry?',
      ['Low with a roof', 'Tall with a roof', 'Low with no roof'],
      'Check the height first. Of the boats that can pass under the bridge, which keeps the ink off?',
      'A low boat fits under the bridge. A roof keeps off ink. Purple drops drum on the roof.',
    ),
    choose(
      'Pip needs a slim boat to fit between the rocks. He also needs a long pole on board to push off the river bed.',
      'Which boat gives Pip both things?',
      ['Narrow with a pole', 'Wide with a pole', 'Narrow with a sail'],
      'Slim means narrow here. Find the boats that fit, then look for the tool Pip will use.',
      'A narrow boat fits between the rocks. The pole lets Pip push away. Off we glide!',
    ),
  ],
  118: [
    choose(
      'Bit scooped up the wet pages. A big hole opened in the bottom of the net, so ___.',
      'Which ending shows the effect of the hole?',
      ['the pages floated out', 'Pip wore a blue hat', 'the sun came up'],
      '“So” introduces a result here. Picture what a hole would mean for the things inside the net.',
      'The hole gave the pages a way out. Bit catches them in his upside-down hat.',
    ),
    choose(
      'The rescue net was tied to the boat. Pip found a loose end in his paw. “The net came free because ___.”',
      'Which reason fits what Pip found?',
      ['a knot came loose', 'a page had a hole', 'the ink changed colour'],
      'What was holding the net to the boat? Which ending explains a loose end?',
      'When the knot came loose, the rope could slip free. Pip ties it again with a double knot.',
    ),
  ],
  119: [
    build(
      'Dry your paws after scooping out the pages. Before you scoop, roll up your sleeves.',
      'Put the jobs in order, from first to last.',
      ['Roll sleeves', 'Scoop pages', 'Dry paws'],
      'Find the job mentioned twice. One job goes before it and the other comes after it.',
      'Roll up first to keep your sleeves dry. Scoop the pages, then dry your paws. Bit hands over a towel.',
    ),
    build(
      'Tie down the lid after the pages go into the basket. Line the basket before you put any pages in.',
      'Pack the rescued pages in the right order.',
      ['Line basket', 'Add pages', 'Tie lid'],
      'What belongs under the pages? What must wait until the pages are inside?',
      'The lining goes first, then the pages. The lid goes on last to stop them blowing away.',
    ),
  ],
  120: [
    choose(
      'One fox has left an inky paw print in the log. Bit labels the drawing “A sketch of ___”.',
      'Which words show that the paw belongs to one fox?',
      ['the fox’s paw', 'the foxes’ paw', 'the foxes paw'],
      'Keep the name for one animal. Put the little high mark just after the owner, then add s.',
      'One fox owns the paw, so we add ’s to fox. Pip checks his paw. A perfect match!',
    ),
    choose(
      'An owl lent us a stamp to mark the dry pages. “This is ___,” reads the label. Only one owl owns it.',
      'Which label makes the owner clear?',
      ['the owl’s stamp', 'the owls’ stamp', 'the owls stamp'],
      'Cover the word “stamp”. Look at the letters before the apostrophe. Do they name one owner?',
      'The owner is one owl. Put ’s after owl. The stamp prints a tiny pair of eyes.',
    ),
  ],
  121: [
    choose(
      'The wet paper has a rip. Last night’s log reads, “A sharp twig ___ the corner off my map.”',
      'Which past form of “tear” belongs in the gap?',
      ['tore', 'tears', 'teared'],
      'Say “Today I tear the paper. Yesterday I …” The past form for ripping rhymes with “door”.',
      'For a rip, “tear” changes to “tore”. Bit matches the torn edge with a scrap from the net.',
    ),
    choose(
      'A sketch appears as the log dries. The line under it says, “Yesterday I ___ a picture of the keeper.”',
      'Which form of “draw” belongs under the sketch?',
      ['drew', 'draws', 'drawed'],
      'The drawing is finished. Try “Yesterday I …” The word you need sounds like “flew” at the end.',
      'The past of “draw” is “drew”. Pip tilts the sketch towards the light. Is that a leaf on top?',
    ),
  ],
  122: [
    build(
      'The names of both witnesses are hard to read. Raindrops made the letters fuzzy. Report what happened.',
      'Start the report with the cause.',
      ['Rain', 'blurred', 'two', 'names.'],
      'Start with what fell from the sky. Follow it with the past action. End with what changed.',
      'Rain did the blurring. “Blurred” tells us it already happened. Bit looks for another copy.',
    ),
    build(
      'Yesterday the net moved a little. A fish had given it a gentle push. Send the crew a report.',
      'Tell who did it and what happened.',
      ['A fish', 'nudged', 'our', 'net.'],
      'Name the creature first. Use the past action for a gentle push, then say what moved.',
      '“Nudged” tells how the fish pushed our net. A note floats out from under it.',
    ),
  ],
  123: [
    choose(
      '“A pair of books flew past my boat,” says a crab. “Two books flew past my nest,” says a duck.',
      'What do both witnesses agree on?',
      ['Two books flew past', 'They passed a boat', 'They passed a nest'],
      'A pair means two. Read both lines again with that change. Which part stays the same?',
      'Both saw two books fly past. Only the crab mentions a boat. The duck points us towards the books.',
    ),
    choose(
      'Pip saw a light go out above the river. From the bank, Bit saw the same light go dark just as a bell rang.',
      'What did both friends see happen?',
      ['A light went out', 'A bell rang', 'Bit was on the bank'],
      'Try “go dark” in place of “go out”. Look for an event in each report, even if the words differ.',
      '“Go out” and “go dark” describe the same change. Both saw it. Bit saves the reports for Wick.',
    ),
  ],
  124: [
    choose(
      'A key with Wick’s name on it lies by the boat. A mouse finds it there at noon.',
      'Which claim still needs evidence?',
      ['Wick dropped the key', 'A mouse found the key', 'The key was by a boat'],
      'A name on a key tells us something. Does it tell us who last held it?',
      'We know who found the key. We never saw who dropped it. Bit keeps that question for Wick.',
    ),
    choose(
      '“The owl shut the logbook with a bang and flew to the archive,” says Pip.',
      'Which idea are we still guessing about?',
      ['The owl was cross', 'The owl flew away', 'The book shut loudly'],
      'What could Pip see or hear? Can the sound of a book tell us for sure how the owl felt?',
      'A bang can have many causes. Pip heard it, but the owl’s feelings are still a mystery.',
    ),
  ],
  125: [
    build(
      'Both pages name Wick. A voice at the archive door offers to check if the keeper is in the room.',
      'Ask if the keeper is there. Use the name Wick.',
      ['Is', 'Wick', 'inside?'],
      'To turn “Bit is here” into a question, try “Is Bit here?” Use the same change for Wick.',
      '“Is” before the name makes a question. The door says yes. A copper foot pokes out.',
    ),
    build(
      'The archive door says, “Ask nicely and I might open.” Pip and Bit need to go in together.',
      'Ask the door to let both friends enter.',
      ['Will', 'you', 'let', 'us', 'in?'],
      'Speak to the door with “Will you”. Use the little word for both friends after the action.',
      '“Will you” starts a request. “Us” includes both friends. A book swings open like a door.',
    ),
  ],

  // Starlight Archive • a keeper with a kind plan
  126: [
    choose(
      'Under the map, find a leaf and metal feet. On a rug a leaf bobs over copper toes. On a chair a feather bobs over copper toes.',
      'Where do both clues point?',
      ['On the rug', 'On the chair', 'Both places'],
      'Copper is a metal. The feet match in both places. What can you see above them?',
      'On the rug we see a leaf as well as copper toes. A small face peeps out. “I’m Wick.”',
    ),
    choose(
      'A label describes the keeper. “A leaf grows out of my head. My feet are the metal used for the copper bell.”',
      'Which pair of details should we look for?',
      ['A leaf and copper feet', 'A leaf and wooden feet', 'A bell and copper feet'],
      'The bell gives a clue about the feet. Check what actually grows on the keeper’s head.',
      'A leaf grows on top. The feet are copper like the bell. We hear a little clink under the map.',
    ),
  ],
  127: [
    choose(
      'Wick points at the ceiling and calls out. The speech marks must hold the whole shout, even its exclamation mark.',
      'Which line records Wick’s shout correctly?',
      ['“Look up!”', '“Look up”!', 'Look “up!”'],
      'Check the first word and the end mark. Both belong inside the pair of speech marks.',
      'Wick says both words. The exclamation mark goes inside too. A star map opens overhead.',
    ),
    choose(
      'Wick gives a three-word greeting. The recorder needs every word of it inside the speech marks.',
      'Which line puts all the speech and its full stop inside?',
      ['“I am Wick.”', '“I am Wick”.', 'I “am Wick.”'],
      'Put one speech mark before the first spoken word. Where should its partner go after the last word?',
      'The marks open before “I” and close after the full stop. Now the recorder knows Wick’s voice.',
    ),
  ],
  128: [
    build(
      'Wick points to a row of lamps. The light in each one faded in turn. Pip needs to know which one faded first.',
      'Ask about the first lamp to lose its glow.',
      ['Which', 'lamp', 'faded', 'first?'],
      'Use the question word for choosing from a group. Keep it with the thing you want to pick.',
      '“Which lamp” asks Wick to choose. “First” tells which one Pip means. Wick points to the blue one.',
    ),
    build(
      'Wick was watching at the window when the lights faded. Bit wants a report about what was in sight.',
      'Ask Wick to describe the view at that moment.',
      ['What', 'did', 'you', 'see?'],
      'Ask for a thing, then use “did” for the past. Speak straight to Wick with “you”.',
      '“What” asks for a detail. “Did you see” asks Wick to remember. “Little silver wings,” says Wick.',
    ),
  ],
  129: [
    choose(
      'A line under Wick’s sketch reads, “The moths scattered. One went north, two flew south, the rest shot east.”',
      'What did the moths do when they “scattered”?',
      ['Spread out', 'Huddled together', 'Landed together'],
      'Mark the directions. Could the moths stay in one bunch if they all went different ways?',
      'The directions show the moths spreading out. Bit follows one trail with his finger.',
    ),
    choose(
      'Wick’s diary says, “One moth hovered by the lamp. Its wings beat fast, but it stayed in the same spot above my hand.”',
      'What did the moth do when it “hovered”?',
      ['Hung in one spot', 'Landed on a hand', 'Sped past the lamp'],
      'Check the place word “above”. Did the moth touch Wick? Did it travel any distance?',
      'The moth stayed in one spot in the air, beating its wings. Pip draws a circle round it.',
    ),
  ],
  130: [
    choose(
      'Wick moved a lamp along the wall. The moths flew sideways too. When the glow stopped, the little flock stopped.',
      'What most likely led the flock sideways?',
      ['The moving glow', 'The shape of the wall', 'The size of the flock'],
      'Find two things that started moving together and stopped together. Which could be a guide?',
      'The moths matched the glow each time it moved or stopped. Wick tries a slower slide.',
    ),
    choose(
      'One soft lamp came on. All the moths went towards it. A second lamp lit up behind them and half the flock turned back.',
      'What most likely split the flock?',
      ['Two lights at once', 'Just one soft lamp', 'No light at all'],
      'When did the moths start going different ways? Look for the change just before that.',
      'The split came when the second lamp lit up. Some moths followed each light. Wick marks the spot.',
    ),
  ],
  131: [
    choose(
      'The map unrolled. The baby moths landed on it and rested for a long time. A bell rang above the door.',
      'Which clue best supports Pip’s idea that the moths were tired?',
      ['They rested on the map', 'The map unrolled', 'A bell rang'],
      'Which detail describes what the moths chose to do with their wings?',
      'Taking a long rest fits tired wings. The bell tells us about a sound. Pip brings a cushion.',
    ),
    choose(
      'Wick lit a lamp. The moths waited beside it until it moved again. One window was open.',
      'Which clue suggests the moths rely on the glow?',
      ['They waited by the lamp', 'A window was open', 'Wick lit a lamp'],
      'Watch what the moths did and when they did it. Leave the room details for later.',
      'The moths waited where the lamp was until it moved again. Pip adds that clue to the map.',
    ),
  ],
  132: [
    choose(
      'Bit thinks the lamps blew out. A film shows Wick sliding a cover over each lamp. Light still shines through the little holes.',
      'Which account fits the film?',
      ['Wick covered the lamps', 'The flames blew out', 'Bit hid the lamps'],
      'Follow Wick’s hands. What would the light in the holes tell you about the flames?',
      'Light still escapes through the holes. The covers hid the glow. Bit spots Wick lifting one to peek.',
    ),
    choose(
      'Pip suspects a mistake. Wick’s plan says, “At dusk, turn every star off.” A recording shows Wick checking the time and doing it.',
      'What do the plan and the recording show together?',
      ['Wick chose darkness', 'It was an accident', 'Pip turned them off'],
      'Read the plan first. Then check who acted and whether the action matched the plan.',
      'Wick planned to darken the sky and followed the plan at dusk. Pip wonders why.',
    ),
  ],
  133: [
    choose(
      'Wick writes, “In the bright sky, the babies kept missing the little glow above their door. I hid every other light.”',
      'Why did Wick leave that one light on?',
      ['To show the way in', 'To hide the way in', 'To send them away'],
      'Which light could the babies see more easily now? Where would it lead them?',
      'The one glow marks the doorway. Wick wanted the babies to find the way in. Pip smiles.',
    ),
    choose(
      '“When each star shone, the little moths flew apart. They were calling for one another. I left just one lamp,” wrote Wick.',
      'Why did Wick leave the moths a single lamp?',
      ['To keep the flock close', 'To split the flock up', 'To hide every moth'],
      'The moths were calling for each other. Picture where they would go if they all followed one light.',
      'A shared light gives the flock one place to meet. Wick wanted the little moths together.',
    ),
  ],
  134: [
    build(
      'A bright flash makes the little moths blink. Invite Wick to help make a gentler light instead.',
      'Suggest a plan the crew can work on together.',
      ['Let’s', 'make', 'a', 'softer', 'light.'],
      '“Let’s” includes the whole crew. Put the action next. Finish with the kind of light to make.',
      '“Let’s make” invites Wick to join in. A softer light will be gentler on little eyes. Wick nods.',
    ),
    build(
      'Wick is worried about the moths. Reassure the keeper that our lamp can guide the little ones.',
      'Build a message about what our lamp will do.',
      ['Our', 'lamp', 'will', 'help', 'them.'],
      'Name what belongs to us. Then use “will” for a future action. End with the word for the moths.',
      '“Will help” is a promise about the future. “Them” means the moths. Wick unrolls the lantern plans.',
    ),
  ],
}
