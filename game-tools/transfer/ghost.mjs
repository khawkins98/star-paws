import { build, choose } from './cards.mjs'

export const ghost = {
  // Forest Radio • a clue in the woods, a call and a broken name
  54: [
    choose(
      'Pip finds a feather in a puddle. Between two logs, the first gold print sparkles. A snail sits on a stump.',
      'Where is the gold print?',
      ['Between two logs', 'In a puddle', 'On a stump'],
      'Mark “gold print”. Read back to the start of that sentence for a place.',
      '“Between two logs” is where the print sparkles. Bit squeezes through and spots the next one.',
    ),
    choose(
      '“A star!” says Bit, looking at a leaf. Pip brushes it off the footprint. A heart shines in the heel and a dot on each toe.',
      'Which shape is in the heel of the footprint?',
      ['A heart', 'A star', 'A dot'],
      'Look for “heel”. Which shape goes with it? Check what Bit was looking at.',
      'The heart is in the heel. The star was on a leaf. Pip finds a whole trail of tiny hearts.',
    ),
  ],
  55: [
    choose(
      'Rain smudged the tracks. Where Pip had seen five neat toes, there was now one messy streak of gold.',
      'What does “smudged” mean here?',
      ['Smeared', 'Made brighter', 'Washed away'],
      'Compare the toes before and after the rain. Is there still a mark? What shape is it?',
      'The rain smeared the neat marks into a streak. Bit follows it with a very muddy finger.',
    ),
    choose(
      'The tracks zigzag across the path. Left to a fern, right to a bush, left to a log, then right again.',
      'How do the tracks go when they “zigzag”?',
      ['From side to side', 'Round in a circle', 'Straight ahead'],
      'Trace the route with a finger. What changes at the fern, the bush and the log?',
      'The tracks keep changing sides. Pip copies the zigzag and nearly bumps into the tower.',
    ),
  ],
  56: [
    build(
      'Pip sees dots of gold all the way to the radio tower. Send Bit a report about the path.',
      'Describe what the specks do.',
      ['Gold', 'specks', 'mark', 'a', 'path.'],
      'Name the colour and the tiny dots first. Then give their action. Finish with the full stop.',
      '“Gold specks” names the dots. They “mark a path”. Bit follows it to the door.',
    ),
    build(
      'The footprints are small. They go across the tower steps. Bit wants one sentence for his log.',
      'Report where the prints go.',
      ['Little', 'prints', 'cross', 'the', 'steps.'],
      'Keep the size beside the thing it describes. Next say what the prints do.',
      '“Little” describes the prints. “Cross” tells where they go. A bell rings at the top step.',
    ),
  ],
  57: [
    choose(
      'The doorbell is scared of strangers. “I need to ask if I can open the door safely,” it whispers.',
      'Give the bell’s question the right end mark.',
      ['Is it safe?', 'Is it safe.', 'Is it safe,'],
      'The bell wants an answer. Look for the curved mark with its own dot underneath.',
      'The question mark shows the bell wants a reply. Pip nods. A tiny bolt slides back.',
    ),
    choose(
      'Someone presses the talking bell with a wet nose. The bell wants to know who did it.',
      'Which line is marked as a question?',
      ['Who rang?', 'Who rang,', 'Who rang.'],
      'Read it aloud as a question. Which mark would finish “Who called” in the same way?',
      '“Who” asks for a name, so this line needs a question mark. Pip points at his own nose.',
    ),
  ],
  58: [
    choose(
      'Bit waves Pip over to a spot by the radio. “Stand right ___ on the star. I need both paws on the button.”',
      'Which word points to the spot?',
      ['here', 'hear', 'her'],
      'Try “in this place” in the gap. The word with “ear” inside would be for listening.',
      '“Here” points to a place. Pip stands on the star. Two lights blink on under his paws.',
    ),
    choose(
      'At first the radio is silent. Pip turns the dial. “Now I ___ a tiny sneeze between the beeps!”',
      'Which spelling fits what Pip can do now?',
      ['hear', 'here', 'hair'],
      'Is Pip finding a place or picking up a noise? Look for the body part he listens with.',
      '“Hear” has “ear” inside. Pip hears a sneeze and offers the radio a tissue.',
    ),
  ],
  59: [
    build(
      'A new switch flashes. Bit wants to know if it works. He needs a yes or no answer from the caller.',
      'Ask about the switch using “this”.',
      ['Does', 'this', 'work?'],
      'Start with the helping word. Put “this” where the switch would go. Save the question mark.',
      '“Does” starts a yes or no question. “This” stands for the switch. A voice says, “Yes!”',
    ),
    build(
      'Bit sent a test signal. Now he wants to ask the caller if it got through.',
      'Build Bit’s question about his signal.',
      ['Did', 'my', 'signal', 'reach', 'you?'],
      'This happened earlier. Start with “Did”, name what Bit sent, then ask where it went.',
      'After “Did my signal” we use “reach”. A little voice replies, “Loud and clear!”',
    ),
  ],
  60: [
    choose(
      'The message lights are asleep. Pip reads the first clue. “The lamp beside the bells ___ ready.”',
      'Which word completes the clue in the present tense?',
      ['is', 'are', 'be'],
      'Cover “beside the bells” for a moment. Is one lamp ready or are several lamps ready?',
      'One lamp is ready. “Beside the bells” tells us where it is. The lamp winks at Pip.',
    ),
    choose(
      'Bit reads the second half of a riddle. “The little lights on my hat ___ out at dawn.”',
      'Which verb fits the lights in the present tense?',
      ['go', 'goes', 'going'],
      'What goes out, the lights or the hat? Try replacing the whole group with “they”.',
      'There are several lights, so “they go out” fits. Bit lifts his hat. A message glows inside.',
    ),
  ],
  61: [
    choose(
      'Pip needs a torch. The shop’s name starts with “Echo” and ends in “ay”. A shell marks Echo Bay, a nut marks Echo Caves and a leaf marks Star Bay.',
      'Which symbol marks the shop?',
      ['A shell', 'A nut', 'A leaf'],
      'Keep only the names starting with “Echo”. Now read the last two letters of each.',
      'Echo Caves ends in “es”. Echo Bay fits both clues. Bit taps the shell and orders a torch.',
    ),
    choose(
      'To turn on the radio tower, find “…ar Hi…”. The moon labels Star Lake. The key labels Star Hill. The sun labels Echo Hill.',
      'Which map button fits both bits of the name?',
      ['The key', 'The moon', 'The sun'],
      'Check the last two letters of one word and the first two letters of the next.',
      'Star ends in “ar” and Hill starts with “Hi”. Pip presses the key. The tower sends the route to Echo Caves.',
    ),
  ],
  62: [
    build(
      'It is dark in Echo Caves. The caller needs something to see by. Four words crackle through.',
      'Rebuild the caller’s polite request.',
      ['Please', 'bring', 'a', 'light.'],
      'Start with the polite word, then say what to do. The caller wants one thing.',
      '“Please” softens the request. “Bring a light” tells us what to do. Pip packs two torches.',
    ),
    build(
      'We know the place is Echo Caves. A final message asks us to meet the caller just outside.',
      'Start with an action. Say who, then where.',
      ['Meet', 'me', 'by', 'the', 'cave.'],
      'Use “me” for the person speaking. Put it just after the action, then add the place.',
      '“Meet me” tells us who. “By the cave” means next to it. Bit sets a course for Echo Caves.',
    ),
  ],

  // Echo Caves • the hidden caller
  63: [
    choose(
      'A new message drips out of the radio. “Take the tunnel where water trickles down the stairs.”',
      'Which tunnel has both things we need?',
      ['A wet tunnel with steps', 'A dry tunnel with steps', 'A wet tunnel with a ramp'],
      'What would water do to the floor? Now picture stairs. Would you walk up a slope or steps?',
      'Trickling water means wet ground. Stairs have steps. Pip hears a tiny splash on the first step.',
    ),
    choose(
      '“Go under the bird with both eyes shut.” Over three tunnels a fox sleeps, a duck winks and an owl naps.',
      'Which animal marks the way?',
      ['The owl', 'The duck', 'The fox'],
      'First find the birds. A wink shuts one eye. Which bird has both eyes closed?',
      'The owl is a bird and is asleep. The duck has one eye open. Bit tiptoes past the owl.',
    ),
  ],
  64: [
    choose(
      '“Slippery stones ahead.” Pip puts one boot on a stone. His foot slides forward as if he were skating.',
      'What does “slippery” tell us about the stones?',
      ['Easy to slip on', 'Too high to reach', 'Easy to sink into'],
      'Picture the boot on the stone. Does it go down into the rock or slide across it?',
      'The boot slides because the stone is hard to grip. Pip swaps to boots with bumpy soles.',
    ),
    choose(
      '“Fragile crystals.” Pip barely brushes a crystal with his tail and its tip snaps off. Bit tucks the tail away.',
      'What does “fragile” mean on this sign?',
      ['Breaks easily', 'Bends like rubber', 'Feels very cold'],
      'Look at “barely brushes”. What happened after such a light touch?',
      'A tiny touch snapped the tip. Fragile things break easily. Bit gives the next crystal extra room.',
    ),
  ],
  65: [
    build(
      'A speck of gold glows in a crack high on the cave wall. Tell the torch where to point.',
      'Give the torch a command starting with an action.',
      ['Aim', 'at', 'that', 'crack.'],
      'Begin with the word for pointing. Use “at” to lead into the target.',
      '“Aim” tells the torch what to do. “At that crack” tells it where. Two eyes blink in the gap.',
    ),
    build(
      'Stone stairs lead down from the tunnel. Pip and Bit need the torch to light up the steps for them.',
      'Tell the torch what to show the two friends.',
      ['Show', 'us', 'those', 'steps.'],
      'Give the action first. Then name who needs help. “Those” belongs next to the thing to light up.',
      '“Show us” includes both friends. “Those steps” tells the torch what to light. Down we go!',
    ),
  ],
  66: [
    choose(
      'The recording says, “I have found a quiet corner.” Only one short word will fit where “I have” should go.',
      'How can Bit shorten “I have”?',
      ['I’ve', 'Ive', 'Iv’e'],
      'Keep I and the last two letters of have. Put a high mark where the missing letters were.',
      '“I’ve” keeps I and ve. The apostrophe takes the place of ha. A tiny voice fills the cave.',
    ),
    choose(
      'A soft voice says, “Please do not shout.” Pip patches the recording with a shorter version.',
      'Which word can replace “do not”?',
      ['don’t', 'dont', 'do’nt'],
      'Say both words. Keep all of “do”. Only the o in “not” disappears. Where was it?',
      'The apostrophe goes between n and t in “don’t”. Pip switches off his loudspeaker.',
    ),
  ],
  67: [
    choose(
      'Bit checks a line from last night. “When I called out, a little creature ___ under the ledge.”',
      'Which form of “run” tells what happened last night?',
      ['ran', 'runs', 'runned'],
      'The log tells us about the past. Try “Yesterday I …” with each word. The vowel changes.',
      '“Run” changes to “ran” in the past. Bit remembers a little tail sticking out from the ledge.',
    ),
    choose(
      'The radio has a record of yesterday’s noises. Bit writes, “At noon I ___ a squeak inside the wall.”',
      'Which form of “hear” fits this log?',
      ['heard', 'hear', 'heared'],
      'This happened yesterday. The past form of “hear” sounds like “herd”, a group of cows.',
      '“Hear” becomes “heard”. Only a d joins the spelling. Bit plays the squeak at half volume.',
    ),
  ],
  68: [
    choose(
      'The caller stretched one wing. When the torch shone on its face, it hid behind both paws. A crystal sparkled.',
      'Which clue suggests the light bothered the caller?',
      ['It hid its face', 'It stretched a wing', 'A crystal sparkled'],
      'Look at what the caller did just as the light touched its eyes.',
      'The paws shielded its face from the light. Bit points the torch down at his boots.',
    ),
    choose(
      'Pip put down his noisy horn. He began to hum softly instead. The caller peeped out. A bat flew by and a drop fell.',
      'What suggests a softer sound helped the caller feel safe?',
      ['It peeped out', 'A bat flew by', 'A drop fell'],
      'Find the change in sound. Which bit tells us how the hidden creature reacted?',
      'The caller came out a little when Pip hummed. He keeps humming, even when he forgets the tune.',
    ),
  ],
  69: [
    choose(
      'Pip thinks the caller can speak only when it is dark. Bit checks the light and listens for the voice.',
      'Which clue would prove Pip’s idea wrong?',
      ['It speaks in sunlight', 'It speaks in the dark', 'It hides in sunlight'],
      'Imagine Pip is right. When would we never hear the voice? Look for speech at that time.',
      'A voice in sunlight shows the caller can speak in the light too. Pip changes his idea.',
    ),
    choose(
      'The cave can echo any part of what you say. Pip asks, “Shall I hum a tune?” Something speaks back.',
      'Which reply could only come from a caller, not this echo?',
      ['Sing a song', 'Hum a tune', 'A tune'],
      'An echo can repeat sounds. Listen for new words Pip never said.',
      '“Sing” and “song” are new words. Somebody is asking Pip for music. He takes a deep breath.',
    ),
  ],
  70: [
    choose(
      'Bit sets the radio voice to sound kind and calm. He needs the label for a soft, caring voice.',
      'Which spelling belongs on the dial?',
      ['gentle', 'jentle', 'gentel'],
      'Think of “giant”. A g can sound like j. The last two letters here match the end of “little”.',
      '“Gentle” starts with g and ends in le. The radio tries a gentle hello. One ear pokes out.',
    ),
    choose(
      'The dial tells Pip how to sing to the caller. The missing word means “in a soft voice”.',
      'Pick the right spelling for “Sing ___.”',
      ['softly', 'softley', 'sofley'],
      'Keep all of “soft”. Add the same ending that turns “slow” into “slowly”.',
      '“Soft” keeps its t and gains ly to make “softly”. A second voice joins Pip’s song.',
    ),
  ],
  71: [
    build(
      'The caller has spent the night alone. Pip wants to offer to stay, but leaves the choice to the caller.',
      'Ask if the caller would like someone nearby.',
      ['Would', 'you', 'like', 'company?'],
      'Start as you might ask “Would you like tea?” Change the thing being offered.',
      '“Would you like” offers a choice. Company means someone to be with. A tiny wing waves us over.',
    ),
    build(
      'Bit finds a smooth rock a little way from the caller. He wants to ask before he sits down.',
      'Build Bit’s question about his chosen spot.',
      ['Shall', 'I', 'sit', 'here?'],
      'Use “Shall I” to offer an idea. Next say the action. End with the place word.',
      '“Shall I” asks about Bit’s own plan. He sits down and a tiny dragon climbs onto his knee.',
    ),
  ],

  // Frostfall Station • a search, a reply and a landing
  72: [
    choose(
      '“I’m Flick!” says the little dragon. “On our family badge a crown sits above a cloud. A bow hangs below it.”',
      'Which shape goes at the top of the badge?',
      ['A crown', 'A cloud', 'A bow'],
      'Picture the cloud in the middle. Mark the word that tells you what goes higher up.',
      '“Above” puts the crown higher than the cloud. Bit adds it. Flick tries on a real one.',
    ),
    choose(
      'Flick opens a family album. “See the triangles by our eyes? Our feet have rings and our ears have tiny dots.”',
      'Where should Pip draw the triangles?',
      ['By the eyes', 'On the feet', 'On the ears'],
      'Find the shape with three sides in Flick’s words. Read on to find its place.',
      'Flick pairs triangles with eyes. Pip draws the marks and Flick gives a glittery wink.',
    ),
  ],
  73: [
    choose(
      'Flick’s home address is on a card. “The ink ran in the rain. Now my card is unreadable.”',
      'What does “unreadable” tell us about the card?',
      ['Impossible to read', 'Easy to read', 'Ready to post'],
      'A readable card is clear enough to read. Try adding “un” to turn that meaning round.',
      '“Unreadable” means you can’t make out the words. Bit holds up a lamp behind the card.',
    ),
    choose(
      'Flick’s note says, “The radio mast feels unsteady.” Pip watches the tip sway from side to side.',
      'What is the mast doing?',
      ['It wobbles', 'It stays still', 'It grows taller'],
      'Think about a steady hand. What does putting “un” in front of “steady” change?',
      'Steady means firm. Unsteady means shaky. Pip ties the mast in place with his scarf.',
    ),
  ],
  74: [
    build(
      'Flick lost sight of the family in a race. Pip wants to know the last place Flick saw them.',
      'Ask about that place. Put “last” just before “see”.',
      ['Where', 'did', 'you', 'last', 'see', 'them?'],
      'Start with a place word. Use “did” for the past. Speak to Flick as “you”.',
      '“Where” asks for a place. “Them” means Flick’s family. Flick points to a blue moon.',
    ),
    build(
      'The family may have flown home. Bit wants a place to send the call. Flick remembers several nests.',
      'Ask about the location of the family’s nests.',
      ['Where', 'are', 'their', 'nests?'],
      'Start with the word for a place question. There is more than one nest. Keep “their” with “nests”.',
      '“Where are” asks about several places here. Flick draws the nests on the map. The call goes out.',
    ),
  ],
  75: [
    choose(
      'One copy of the message goes to each station. Pip needs three ___ to reach the whole valley.',
      'How should Pip spell the plural of “copy”?',
      ['copies', 'copys', 'copyes'],
      'Spot the p before y. With a consonant before y, use the same change as in “puppy”, “puppies”.',
      'The y after p changes to ies. Three copies fly out of the printer. One lands on Bit.',
    ),
    choose(
      'One city answers. Two more reply. Flick adds a line to the log. “Three ___ have called us back.”',
      'Which spelling of the plural fits Flick’s log?',
      ['cities', 'citys', 'city’s'],
      'Look at the t before y in “city”. Follow “party” to “parties”. Do we need an ownership mark?',
      'After t, the y changes to ies. Three cities have answered. One reply starts with a sneeze.',
    ),
  ],
  76: [
    choose(
      'Flick curls up in a big empty seat. “I miss piling in with my sisters. There’s nobody to share my blanket.”',
      'Which feeling fits Flick best?',
      ['Lonely', 'Cross', 'Glad to be alone'],
      'Which words tell you what Flick misses? Imagine the seat when the sisters were there.',
      'Flick misses having company. That can feel lonely. Pip shares the blanket and waits too.',
    ),
    choose(
      '“I sent that all by myself!” Flick stands tall and pins a copy of the message beside a shiny medal.',
      'How does Flick seem to feel about sending the call?',
      ['Proud', 'Ashamed', 'Bored'],
      'Why put the copy by a medal? Think about the words “all by myself”.',
      'Flick wants to show off a success. That points to pride. Bit pins a little star beside it.',
    ),
  ],
  77: [
    choose(
      'One reply starts with a familiar tune. Bit wants Flick to listen. He will say the name last.',
      'Which call separates the name with a comma?',
      ['Listen up, Flick!', 'Listen, up Flick!', 'Listen up Flick!'],
      'Keep “Listen up” together. Put a pause between the instruction and the name.',
      'The comma before Flick separates the name from “Listen up”. Two ears spring up.',
    ),
    choose(
      'A light blinks inside the radio room. Pip sees Flick outside and calls the little dragon in.',
      'Which line uses the comma to call Flick by name?',
      ['Flick, come in!', 'Flick come, in!', 'Flick come in!'],
      'Say the name on its own first. Keep both words of the invitation together after the pause.',
      'The comma follows the name. “Come in” stays together. Flick slides into the room on a rug.',
    ),
  ],
  78: [
    choose(
      'The family asks where to land. Bit points to a pad across the ice. “Over ___, beside the red pole!”',
      'Which word points to a place?',
      ['there', 'their', 'they’re'],
      'Try putting “here” in the gap. Which word for a place further away has “here” inside?',
      '“There” points across the ice. Bit shines a spot of light on the landing pad.',
    ),
    choose(
      'Three dragon families send photos. Each family has a flag. “Look at ___ flags,” says Pip.',
      'Which spelling shows who owns the flags?',
      ['their', 'they’re', 'there'],
      'Imagine the flags belong to us. We could say “our flags”. Which word means belonging to them?',
      '“Their” shows ownership here. The flags belong to the families. Flick studies each one.',
    ),
  ],
  79: [
    choose(
      '“My family’s flag has a red star,” says Flick. “The sky behind it is the colour of the sea on a clear day. Blue!”',
      'Which flag matches both parts of Flick’s code?',
      ['A red star on blue', 'A blue star on red', 'A red star on gold'],
      'Check which colour belongs to the star first. Then look at the colour behind it.',
      'The star is red and the sky is blue. Swapping the colours changes the code. Flick waves to the ship.',
    ),
    choose(
      'Flick checks the weather pictures on three replies. “Our secret sign starts with the sun. Snow comes just after rain.”',
      'Which reply follows the family’s two rules?',
      ['Sun, rain, snow', 'Sun, snow, rain', 'Rain, snow, sun'],
      'Find the replies with the right first picture. In which one does rain come before snow?',
      'Sun goes first. Snow comes after rain, so rain sits in the middle. Flick sends a sunny smile back.',
    ),
  ],
  80: [
    build(
      'The family ship is above Frostfall Station. We have lit a row of lamps to lead it down.',
      'Politely ask the pilot to use our lights as a guide.',
      ['Please', 'follow', 'our', 'lights.'],
      'Start politely. Next say the action. Use “our” to show which lights we mean.',
      '“Please follow” makes a polite request. Our lights lead the family into Flick’s waiting wings.',
    ),
    build(
      'Flick clears a space next to the crew on the landing pad. The family asks where to put the ship.',
      'Ask the pilot a polite question about landing.',
      ['Could', 'you', 'land', 'beside', 'us?'],
      'Start like “Could you help?” Change the action, then say where to do it.',
      '“Could you” asks politely. “Beside us” means next to us. The doors open and Flick races in for a hug.',
    ),
  ],
}
