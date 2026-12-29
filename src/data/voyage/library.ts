import type { Challenge } from '../quest'
import { ordered, question } from './helpers.ts'

// Each alternate reading contains its own evidence, including when a job is
// reached on its own in practice. Templates share the skill and the outcome.
export function library(index: number, seed: number): Challenge {
  const pick = <T>(...items: T[]) => items[seed % items.length]
  switch (index) {
    // Canopy Bridge
    case 0: {
      const [text, object, answer, other, last] = pick(
        [
          'A red flag hangs from a blue bell. A green feather tickles the bell.',
          'bell',
          'blue',
          'green',
          'red',
        ],
        [
          'A gold latch shines beside a red key. A black feather sticks out of the keyhole.',
          'latch',
          'gold',
          'red',
          'black',
        ],
        ['A blue snail slides over a pink leaf and sits on a gold button.', 'leaf', 'pink', 'blue', 'gold'],
        ['A green frog pulls a silver cord. A yellow door pops open.', 'cord', 'silver', 'green', 'yellow'],
        [
          'A black beetle wears a white scarf and a purple crown. It guards the gate.',
          'crown',
          'purple',
          'white',
          'black',
        ],
        [
          'A pink moth flutters past a grey lock and lands on an orange seal.',
          'lock',
          'grey',
          'orange',
          'pink',
        ],
      )
      return question(
        'Find the bridge code',
        'Locate a detail',
        `“I find the exact thing I need, then its colour,” says Pip. ${text}`,
        `What colour is the ${object}?`,
        [answer, other, last],
        `Look for the word “${object}”. In “a tall tree”, tall tells you about the tree. Which word describes the ${object}?`,
        `The words “${answer} ${object}” go together. Bit taps the ${answer} button. A vine unrolls above the gate!`,
      )
    }
    case 1: {
      const [text, word, right, other, last, clue] = pick(
        [
          'Pip tugs the vine. The loose end dangles beneath his paw and swings in the breeze.',
          'dangles',
          'hangs down',
          'shoots up',
          'snaps off',
          'The end is still attached and swings below his paw.',
        ],
        [
          'A long vine coils round the post like a sleeping snake curled into a ring.',
          'coils',
          'winds',
          'breaks',
          'jumps',
          'The snake curled into a ring gives us the shape.',
        ],
        [
          'The sign is hidden by a tangle of leaves. Bit pushes them apart and uncovers it.',
          'uncovers',
          'shows',
          'hides',
          'writes',
          'Pushing the leaves apart lets us see the sign.',
        ],
        [
          'The wind drops. The flags no longer flap. They hang limp against the post.',
          'limp',
          'loose and floppy',
          'bright and shiny',
          'tight and stiff',
          'The wind has stopped holding the flags out.',
        ],
        [
          'The gate is ajar. A tiny gap lets in one bright stripe of sunlight.',
          'ajar',
          'slightly open',
          'fully open',
          'tightly shut',
          'Light comes through a tiny gap, so the gate is open a little.',
        ],
      )
      return question(
        'Read the vine sign',
        'Use a comparison or context',
        text,
        `What does “${word}” mean here?`,
        [right, other, last],
        'Picture what is happening. Try each meaning in the scene. Look for a word that tells you how it looks.',
        `${clue} The sign wakes up and asks for a command.`,
      )
    }
    case 2: {
      const [problem, line] = pick(
        ['A knot holds the bridge up.', 'Untie the knot.'],
        ['One loop has slipped off hook six.', 'Lift this loop onto hook six.'],
        ['Bit has to tug a silver cord.', 'Pull the silver cord.'],
        ['The bridge switch is under a leaf.', 'Press the hidden switch.'],
        ['A tiny latch holds the chain.', 'Open the little latch.'],
      )
      return ordered(
        'Lower the bridge',
        'Build a command',
        `${problem} “To give an order, I start with an action,” says Pip. “For example, shut the door.”`,
        'Put the command for Bit in order.',
        line.split(' '),
        'Start with the action. Which thing does Bit need to move? Keep the full stop for the end.',
        `“${line}” Bit follows your order. The bridge drops onto a cushion of leaves.`,
      )
    }
    case 3: {
      const [text, right, similar, third, why] = pick(
        [
          'A flying book lands beside Pip. “Can I ___ your wing?” he asks. He wants to look at it.',
          'see',
          'sea',
          'seem',
          'To see, s-e-e, use your two eyes. The sea, s-e-a, is salt water.',
        ],
        [
          'The book sticks out a tiny tongue. Bit offers it a juicy ___ from the fruit bowl.',
          'pear',
          'pair',
          'pare',
          'A pear is a fruit. A pair means two. To pare is to trim.',
        ],
        [
          'The book likes stories when it gets dark. “Read to me at ___,” it squeaks.',
          'night',
          'knight',
          'knit',
          'A knight might wear armour. Night is when it gets dark.',
        ],
        [
          'Pip holds out a soft scarf. “I brought this ___ you,” he says to the shivering book.',
          'for',
          'four',
          'fur',
          '“For you” tells us who gets the scarf. Four is a number.',
        ],
        [
          '“Come down! There’s room for you ___,” calls Pip, pointing at the bench beside him.',
          'here',
          'hear',
          'her',
          'Here tells us where. Hear means to pick up a sound.',
        ],
        [
          'The book wants a hat just like Pip’s. “Can I have one ___?” it asks. It means “as well”.',
          'too',
          'to',
          'two',
          '“Too” can mean “as well”. Two is a number.',
        ],
      )
      return question(
        'Talk to the little book',
        'Choose a sound-alike by meaning',
        text,
        'Which word fills the gap with the right meaning?',
        [right, similar, third],
        'Say the whole line aloud with each word. Two might sound the same. Think what the speaker means.',
        `${why} The little book hops down one branch.`,
      )
    }
    case 4: {
      const [text, word, answer, b, c] = pick(
        [
          'The book can’t get out of its coat. Pip must unbutton it.',
          'unbutton',
          'undo the buttons',
          'add more buttons',
          'count the buttons',
        ],
        [
          'A ribbon is tied round one wing. Bit must untie it.',
          'untie',
          'undo the knot',
          'tie another knot',
          'colour the knot',
        ],
        [
          'The book wants to stretch its wings. It starts to unfold them.',
          'unfold',
          'open them out',
          'fold them smaller',
          'cover them up',
        ],
        [
          'A scarf is wrapped round the book. Pip will unwrap it.',
          'unwrap',
          'take the scarf off',
          'tie the scarf on',
          'swap the scarf',
        ],
      )
      return question(
        'Help a wing open',
        'Reverse an action with un-',
        `“I zip a bag, then unzip it to undo that,” says Pip. ${text}`,
        `What does “${word}” mean?`,
        [answer, b, c],
        `Cover “un” with your finger. What does “${word.slice(2)}” mean? Now think of undoing that action.`,
        `Here “un” tells us to reverse the action. We need to ${answer}. One wing gives a brave little flap!`,
      )
    }
    case 5: {
      const [place, line, near] = pick(
        ['a cushion', 'Land on the soft cushion.', 'where to land'],
        ['a hammock', 'Glide into the hammock.', 'where to glide'],
        ['a tree trunk', 'Fly round the trunk.', 'what to fly round'],
        ['a branch', 'Hop along the branch.', 'what to hop along'],
      )
      return ordered(
        'Guide the book down',
        'Give directions with a preposition',
        `Bit spots ${place} on the way down. The little book wants to know ${near}. Give it one clear direction.`,
        'Start with the action. Build the whole direction.',
        line.split(' '),
        'Find the doing word, then the short word that tells you which way to go. Finish with the place.',
        `“${line}” The book tumbles into Pip’s paws. It’s terribly light. Where are all its pages?`,
      )
    }
    case 6: {
      const [subject, ending, right, other, third, rule] = pick(
        [
          'Three books',
          'over the bridge',
          'hover',
          'hovers',
          'hovering',
          'There are three books, so use “hover”.',
        ],
        [
          'One tiny book',
          'its empty cover',
          'shakes',
          'shake',
          'shaking',
          'One book does the shaking. Use “shakes” for one.',
        ],
        [
          'Two bookmarks',
          'out of a pocket',
          'fall',
          'falls',
          'falling',
          'Two bookmarks do the falling, so use “fall”.',
        ],
        [
          'The leaf',
          'towards the water',
          'points',
          'point',
          'pointing',
          'One leaf does the pointing, so use “points”.',
        ],
        [
          'Both wings',
          'in the breeze',
          'flutter',
          'flutters',
          'fluttering',
          'Both means two. Two wings flutter.',
        ],
      )
      return question(
        'Tune the talking sign',
        'Match a verb to its subject',
        `Bit tests the sign. “One bird sings. Two birds sing.” Now it reads, “${subject} ___ ${ending}.”`,
        'Which word makes a complete sentence in the present tense?',
        [right, other, third],
        'Find who or what is doing it. Is there one or more than one? Use the bird example and read your line aloud.',
        `${rule} The sign hums and a trail of ink appears.`,
      )
    }
    case 7: {
      const [text, pronoun, answer, b, c, reason] = pick(
        [
          'Pip took two ink pens from Bit. He tucked them in his pocket.',
          'them',
          'The pens',
          'Pip',
          'The pocket',
          'There are two pens. They fit inside a pocket.',
        ],
        [
          'Under a branch, a feather caught on the books. They flapped until the feather fell.',
          'They',
          'The books',
          'The feather',
          'The branch',
          'The feather is one thing. The books can flap together.',
        ],
        [
          'The books found one map under the leaves. They spread it across the bridge.',
          'it',
          'The map',
          'The leaves',
          'The books',
          'There is one map to spread out. The books and leaves are groups.',
        ],
        [
          'Pip found one letter in a box of stamps. He read it aloud.',
          'it',
          'The letter',
          'The stamps',
          'Pip',
          'A letter can be read aloud. The stamps would be “them”.',
        ],
        [
          'The birds gave Bit a message to pass on. They flew back to their nests.',
          'They',
          'The birds',
          'The message',
          'Bit',
          'The birds are a group and have nests.',
        ],
      )
      return question(
        'Follow the ink trail',
        'Track a pronoun',
        text,
        `Who or what does “${pronoun}” stand for?`,
        [answer, b, c],
        'Replace the short word with each choice. Does the action still make sense? Is it one thing or a group?',
        `${reason} Bit spots an inky arrow pointing off the bridge.`,
      )
    }
    case 8: {
      const [text, answer, b, c, why] = pick(
        [
          'The pages went past the old mill. Wet ink marks the place where boats tie up at the end of the river.',
          'The jetty',
          'The treehouse',
          'The mill',
          '“Past” rules out the mill. Boats tie up at a jetty.',
        ],
        [
          'The river bends beside a tower. Bits of page stick to the low stones you can walk across in the water.',
          'The stepping stones',
          'The tower',
          'The sandbank',
          'You can cross on low stones. The tower only marks the bend.',
        ],
        [
          'A waterfall roars above the cave. In the pool below, scraps of page spin round and round.',
          'The pool',
          'The cave',
          'The waterfall',
          'The scraps are spinning below the waterfall.',
        ],
        [
          'A branch shades the river. Tiny dots of ink cover the underside of the bridge, just above the water.',
          'Under the bridge',
          'On the branch',
          'On top of the bridge',
          '“Underside” means the lower face, just above the water.',
        ],
      )
      return question(
        'Choose a search spot',
        'Use a location clue',
        text,
        'Where should we look for the pages first?',
        [answer, b, c],
        'Find the pages or the ink they left. Look next to those words for a clue about where to search.',
        `${why} A corner of a page sticks up. To the river!`,
      )
    }
    // Ink River
    case 9: {
      const [rule, good, one, two] = pick(
        [
          'Only striped boats can fly. Only boats with hooks can carry a net.',
          'Striped with hooks',
          'Striped with sails',
          'Plain with hooks',
        ],
        [
          'Only boats with fans can fly. Only red boats can carry a net.',
          'Red with a fan',
          'Blue with a fan',
          'Red with a paddle',
        ],
        [
          'Only round boats can fly. Only boats with ropes can carry a net.',
          'Round with ropes',
          'Round with wheels',
          'Square with ropes',
        ],
        [
          'Only green boats can fly. Only boats with clips can carry a net.',
          'Green with clips',
          'Green with oars',
          'Black with clips',
        ],
      )
      return question(
        'Pick the rescue boat',
        'Combine two conditions',
        `“I check each job,” says Pip. ${rule} We need both.`,
        'Which boat can fly and carry our net?',
        [good, one, two],
        'Keep the boats that can fly. Now take that smaller list and check the rule about the net.',
        `“${good}” fits both rules. The boat takes off with our net trailing behind it.`,
      )
    }
    case 10: {
      const [start, why, b, c, payoff] = pick(
        [
          'The net sank',
          'it held heavy stones',
          'it was painted blue',
          'a gull sang',
          'The weight of the stones pulls it down.',
        ],
        [
          'The pages stayed dry',
          'a lid kept out the rain',
          'the boat was red',
          'the river was loud',
          'The lid stops the rain reaching the pages.',
        ],
        [
          'Bit could see the ink',
          'Pip switched on a lamp',
          'the bell rang twice',
          'a rope snapped',
          'A lamp gives Bit the light he needs.',
        ],
        [
          'The cloth blew away',
          'a gust caught it',
          'Pip wore a scarf',
          'the river looked purple',
          'A gust is a sudden rush of wind.',
        ],
        [
          'Pip took off his boots',
          'they were full of ink',
          'Bit counted the clouds',
          'a spark lit the sky',
          'Emptying the ink would be a good reason to take them off.',
        ],
      )
      return question(
        'Explain a surprise',
        'Link a cause to an effect',
        `“I give a reason with the word ‘because’,” says Pip. “I ducked because a book flew past.” Bit writes, “${start} because ___.”`,
        'Which ending gives the clearest reason?',
        [why, b, c],
        'Read the first part. Ask why it happened. Try an ending that could make it happen.',
        `${payoff} The rescue crew puts your explanation in the log.`,
      )
    }
    case 11: {
      const [text, a, b, c] = pick(
        [
          'Open the bag before taking out the net. Cast the net once it is out.',
          'Open bag',
          'Take out net',
          'Cast net',
        ],
        [
          'First stretch the net. Catch the pages before you lift the net.',
          'Stretch net',
          'Catch pages',
          'Lift net',
        ],
        [
          'Spread the cloth before laying out the pages. Only then can Bit wrap them.',
          'Spread cloth',
          'Lay out pages',
          'Wrap pages',
        ],
        [
          'Load the pages onto the boat after you tie it up. Leave after loading.',
          'Tie up boat',
          'Load pages',
          'Leave',
        ],
        [
          'Clip the rope to the net before you pull it in. Unclip it when it’s in.',
          'Clip rope',
          'Pull in net',
          'Unclip rope',
        ],
      )
      return ordered(
        'Run the rescue',
        'Sequence instructions',
        text,
        'Tap the three jobs from first to last.',
        [a, b, c],
        'Find the job that has to happen first. Words like “after” can put an early job late in the sentence.',
        `${a} → ${b} → ${c}. The pages are aboard. Pip wrings out his tail.`,
      )
    }
    case 12: {
      const [owner, item] = pick(
        ['Pip', 'map'],
        ['Bit', 'net'],
        ['Flick', 'scarf'],
        ['Wick', 'logbook'],
        ['Captain Lucian', 'badge'],
      )
      return question(
        'Mend the label',
        'Show belonging with ’s',
        `“The crab’s claw belongs to one crab,” says Pip. A label on a wet page says the ${item} belongs to ${owner}.`,
        'Which label uses an apostrophe to show it belongs to one owner?',
        [`${owner}’s ${item}`, `${owner}s’ ${item}`, `${owner}s ${item}`],
        'Keep the full name first. Add the little mark before the s to show that one person owns the thing.',
        `For one owner we add ’s to the name. “${owner}’s ${item}” goes on the label. Bit blows the ink dry.`,
      )
    }
    case 13: {
      const [start, verb, past, wrong, now] = pick(
        ['Bit ___ the wet pages', 'hold', 'held', 'holded', 'holds'],
        ['Pip ___ a scrap of paper', 'find', 'found', 'finded', 'finds'],
        ['the book ___ over the river', 'fly', 'flew', 'flied', 'flies'],
        ['a page ___ into the river', 'fall', 'fell', 'falled', 'falls'],
        ['a crab ___ the page home', 'take', 'took', 'taked', 'takes'],
        ['Pip ___ in the logbook', 'write', 'wrote', 'writed', 'writes'],
      )
      return question(
        'Restore yesterday’s log',
        'Choose an irregular past tense',
        `Some words change shape. Today I go. Yesterday I went. The log reads, “Yesterday ${start}.” The missing word comes from “${verb}”.`,
        'Which form belongs in the log?',
        [past, wrong, now],
        'Say the whole line starting with “Yesterday”. This verb changes in the past. Adding “ed” won’t work here.',
        `“${verb}” becomes “${past}”. Yesterday ${start.replace('___', past)}. The date appears on the page.`,
      )
    }
    case 14: {
      const [topic, action, object] = pick(
        ['A feather', 'marked', 'the page.'],
        ['A crab', 'carried', 'the letter.'],
        ['A gust', 'scattered', 'the pages.'],
        ['A moth', 'crossed', 'the river.'],
        ['A book', 'spotted', 'the boat.'],
      )
      return ordered(
        'Put the report together',
        'Build a past-tense report',
        `${topic} appears in the log. Follow this pattern. “A wave rocked the boat.” First name who or what did something. Then say what happened.`,
        'Put the pieces of the report in order.',
        [topic, action, ...object.split(' ')],
        `Start with “${topic}”. Say what happened. Then find the two words that end the report.`,
        `“${topic} ${action} ${object}” The logbook flaps its covers. Two more voices want to tell us what they saw.`,
      )
    }
    case 15: {
      const [a, b, both, x, y] = pick(
        [
          'I saw a red boat by the reeds.',
          'That red boat went under a bridge.',
          'The boat was red',
          'It was by reeds',
          'It went under a bridge',
        ],
        [
          'The light went out at six.',
          'At six, I saw it go dark by the mill.',
          'It went dark at six',
          'It was at the mill',
          'It went dark at five',
        ],
        [
          'I saw a keeper with a blue hat.',
          'A keeper in blue boots ran past.',
          'A keeper was there',
          'The keeper wore a hat',
          'The keeper wore boots',
        ],
        [
          'I heard a bell and a whistle.',
          'A bell rang before I saw the boat.',
          'A bell rang',
          'A whistle sounded',
          'A boat came past',
        ],
        [
          'I saw silver wings over the gate.',
          'Those silver wings made a soft hum.',
          'The wings were silver',
          'They were over the gate',
          'They made a hum',
        ],
      )
      return question(
        'Compare two stories',
        'Find shared evidence',
        `The gull says, “${a}” The fish says, “${b}”`,
        'Which detail do both witnesses give?',
        [both, x, y],
        'Check each choice twice. Can you point to evidence in the gull’s line and also in the fish’s line?',
        `Both reports tell us “${both}”. The witnesses add their marks to the same page.`,
      )
    }
    case 16: {
      const [text, unknown, known1, known2, reason] = pick(
        [
          'A copper foot left a print in wet ink. A feather landed on it.',
          'The keeper was angry',
          'The print was in ink',
          'A feather landed',
          'A footprint tells us nothing about a mood.',
        ],
        [
          'At dusk a bell rang twice by the river. A frog leapt into the water.',
          'The frog rang the bell',
          'It was dusk',
          'A bell rang twice',
          'The frog jumped. We never saw who rang the bell.',
        ],
        [
          'A silver boat passed by. The book on board had a torn wing.',
          'A gull tore the wing',
          'The boat was silver',
          'A wing was torn',
          'We know the wing was torn. What tore it is a mystery.',
        ],
        [
          'Bit saw a light blink twice. Pip heard a splash close by.',
          'Bit fell in the water',
          'There was a splash',
          'A light blinked twice',
          'A splash can have many causes. Bit might still be dry.',
        ],
      )
      return question(
        'Spot a guess',
        'Separate fact from speculation',
        text,
        'Which claim is still a guess?',
        [unknown, known1, known2],
        'Point to the words that prove two of the claims. Which claim adds something the report never says?',
        `${reason} Pip draws a question mark beside the guess.`,
      )
    }
    case 17: {
      const [request, line] = pick(
        ['a look at the map', 'May we see the map?'],
        ['a chance to meet the keeper', 'Can we meet the keeper?'],
        ['the keeper’s name', 'What is the keeper’s name?'],
        ['permission to enter the archive', 'May we enter the archive?'],
      )
      return ordered(
        'Ask the archive',
        'Build a clear question',
        `The book points to the Starlight Archive. The door wants a question. Pip suggests asking for ${request}.`,
        'Put the words in order to ask the door.',
        line.split(' '),
        'Start with the capital. Make a question you could say aloud. Look for the question mark.',
        `“${line}” A lock inside the door snaps open. A copper voice whispers, “Come in!”`,
      )
    }
    // Starlight Archive
    case 18: {
      const [text, whom, why] = pick(
        [
          'The first robot has metal feet and a leaf on its head. The second robot has leaf ears and wooden feet.',
          'The first robot',
          'The first robot matches both clues.',
        ],
        [
          'The first robot has metal feet and a feather on its head. The second has a leaf on top and metal feet.',
          'The second robot',
          'Only the second has both a leaf and metal feet.',
        ],
        [
          'A green robot has wooden feet. A brown robot has a leaf on its head and metal feet.',
          'The brown robot',
          'Only the brown one has metal feet and a leaf on top.',
        ],
        [
          'The little robot has a leaf on top and copper feet. The tall one has a leaf and feet of clay.',
          'The little robot',
          'Copper is a metal. The tall one has clay feet.',
        ],
      )
      return question(
        'Find Wick',
        'Match identifying details',
        `Wick has metal feet and a leaf on top. ${text}`,
        'Which robot matches both clues?',
        [
          whom,
          pick('The second robot', 'The first robot', 'The green robot', 'The tall robot'),
          'Both robots',
        ],
        text.includes('copper')
          ? 'Check the feet first. Copper is a metal. Then look for the leaf on top of the same robot.'
          : 'Check for metal feet first. Then look for the leaf on top of the same robot.',
        `${why} “You found me!” squeaks Wick. The leaf is a tiny aerial.`,
      )
    }
    case 19: {
      const [topic, line] = pick(
        ['our mission', 'Who sent you?'],
        ['help', 'Can I help?'],
        ['a noise', 'What is it?'],
        ['the sky', 'Is it dark?'],
        ['a fox', 'Is that Pip?'],
      )
      return question(
        'Put Wick’s voice back',
        'Punctuate direct speech',
        `Wick wants to ask about ${topic}. Pip shows an example of speech marks. The door asks, “Are you lost?”`,
        'Which line puts Wick’s whole question inside speech marks?',
        [
          `“${line}”`,
          `“${line.slice(0, -1)}”?`,
          `${line.split(' ')[0]} “${line.split(' ').slice(1).join(' ')}”`,
        ],
        'Find a mark before the first spoken word and a closing one after the question mark.',
        `Wick asks, “${line}” The words and the question mark all belong to Wick’s voice. A bubble floats up.`,
      )
    }
    case 20: {
      const [detail, line] = pick(
        ['the time the sky went dark', 'When did it go dark?'],
        ['the reason the lights faded', 'Why did the lights fade?'],
        ['the person who sent the boat', 'Who sent the boat?'],
        ['the place where the lights went out', 'Where did they go out?'],
        ['the number of lanterns', 'How many lanterns are there?'],
      )
      return ordered(
        'Interview the keeper',
        'Ask for a specific detail',
        `Wick has time for one question before checking the sky. Pip wants to know ${detail}.`,
        'Build the question to ask Wick.',
        line.split(' '),
        'Start with the question word. Check that the question makes sense when you say it to the keeper.',
        `“${line}” Instead of speaking, Wick rolls out a picture book and taps a page full of wings.`,
      )
    }
    case 21: {
      const [text, word, right, b, c, detail] = pick(
        [
          'The room was pitch black. Pip could barely see his paw in front of his nose.',
          'pitch black',
          'very dark',
          'quite noisy',
          'full of ink',
          'Pip can hardly see his paw.',
        ],
        [
          'The light was dazzling. Pip had to shade his eyes with both paws.',
          'dazzling',
          'very bright',
          'very small',
          'very far away',
          'Pip needs to shield his eyes.',
        ],
        [
          'The glow dwindled until only a faint dot remained in the dark.',
          'dwindled',
          'grew weaker',
          'grew brighter',
          'changed direction',
          'Only a faint dot is left.',
        ],
        [
          'The lanterns flickered. First bright, then dim, then bright again.',
          'flickered',
          'kept changing brightness',
          'stayed dark',
          'flew upwards',
          'The light switches back and forth.',
        ],
        [
          'A bright lamp drew the moths like a magnet. They all flew towards it.',
          'drew',
          'attracted',
          'painted',
          'frightened',
          'The moths move closer to the light.',
        ],
      )
      return question(
        'Read the keeper’s notes',
        'Infer the meaning of a word',
        `Wick has written this under a picture. “${text}”`,
        `What does “${word}” mean here?`,
        [right, b, c],
        'Try each meaning. Does the rest of the note make sense? Look for an action or a change.',
        `${detail} Here “${word}” means “${right}”. A picture moves!`,
      )
    }
    case 22: {
      const [text, ask, result, b, c, clue] = pick(
        [
          'As each new lamp lit up, the moths changed course. Soon they were back where they started.',
          'What made their journey harder?',
          'Too many bright lights',
          'A locked door',
          'A torn wing',
          'Every new light drew them in a different direction.',
        ],
        [
          'When Wick covered all but one lamp, every moth turned the same way. Their wings stopped bumping.',
          'What helped the moths fly together?',
          'A single lamp',
          'A louder bell',
          'A faster breeze',
          'One lamp was left showing, so they all had one place to aim for.',
        ],
        [
          'Every bright flash made the little moths hide. A soft glow brought them out again.',
          'What sort of light would suit them?',
          'A gentle glow',
          'A sudden flash',
          'A fierce beam',
          'They hide from bright flashes but come out for a soft glow.',
        ],
        [
          'At a fork, the moths darted left, then right. Each path had its own light. They went round in circles.',
          'What would help the moths choose a path?',
          'Just one lit path',
          'More paths',
          'Lights on both sides',
          'Two lights pull the moths in different directions.',
        ],
      )
      return question(
        'Study the flight',
        'Infer a cause from behaviour',
        text,
        ask,
        [result, b, c],
        'Read what changed first and what the moths did next. Which answer explains both parts of the picture?',
        `${clue} Pip looks at the lantern switch.`,
      )
    }
    case 23: {
      const [text, claim, yes, no, other, reason] = pick(
        [
          'The gate was open. Wick dimmed the lamps. The moths stopped turning in circles.',
          'the moths found it easier',
          'They stopped circling',
          'The gate was open',
          'Wick dimmed the lamps',
          'Their flight changed once the lamps were dim.',
        ],
        [
          'Wick lowered the beam. The map folded up. The moths flew straight to the gate.',
          'the moths knew where to go',
          'They flew straight there',
          'The map folded',
          'Wick lowered the beam',
          'A straight flight to the gate shows they found the way.',
        ],
        [
          'Pip yawned. One moth came back three times to the same rock. The bell rang.',
          'the moth was lost',
          'It kept returning',
          'The bell rang',
          'Pip yawned',
          'It keeps arriving at the same spot instead of moving on.',
        ],
        [
          'A star rose. Each time the lamp went left, the moths followed. Bit blinked.',
          'the lamp guided the moths',
          'They followed each turn',
          'Bit blinked',
          'A star rose',
          'The moths move with the lamp each time.',
        ],
      )
      return question(
        'Prove it to Pip',
        'Select evidence for an inference',
        text,
        `Which clue best shows ${claim}?`,
        [yes, no, other],
        'All three things happen. Pick the part that tells you how the moths fly. Does it back up the idea?',
        `${reason} Wick opens a drawer marked “Night of the missing stars”.`,
      )
    }
    case 24: {
      const [text, evidence, b, c, why] = pick(
        [
          'Bit thinks the switch broke. Wick’s log says, “I tested the switch. It worked. I chose to turn off the lamps.”',
          'Wick switched them off',
          'The switch broke',
          'Bit switched them off',
          'Wick tells us the switch worked and shutting down was a choice.',
        ],
        [
          'Pip thinks the wind blew out the lamps. Wick wrote, “No wind tonight. I turned the lights off myself.”',
          'Wick did it',
          'The wind did it',
          'Pip did it',
          '“Myself” tells us Wick acted. The log rules out wind.',
        ],
        [
          'Bit thinks the lamps ran out of fuel. Wick wrote, “Full tanks. I pulled the stop lever for the moths.”',
          'Wick stopped the lamps',
          'The tanks ran dry',
          'Wick forgot the fuel',
          'Full tanks rule out a fuel shortage. Wick pulled the lever.',
        ],
        [
          'Pip blames a power cut. Wick wrote, “Power steady. I used the main switch to darken the sky.”',
          'Wick used the switch',
          'The power failed',
          'Wick lost the switch',
          'The power stayed steady. Wick describes using the switch.',
        ],
      )
      return question(
        'Test a theory',
        'Resolve conflicting accounts',
        text,
        'Which claim fits the evidence in the log?',
        [evidence, b, c],
        'Find the speaker inside the quotation marks. What does “I” tell you? Check what the log rules out.',
        `${why} “But why?” asks Bit.`,
      )
    }
    case 25: {
      const [text, right, b, c, why] = pick(
        [
          '“Every star pulled the moths a different way. They need one small glow by their door,” writes Wick.',
          'To guide them home',
          'To keep them away',
          'To hide the door',
          'A little light at their door gives one clear way home.',
        ],
        [
          '“The bright sky drew the babies away from their nest. I hid the stars so they could see their parents’ glow.”',
          'To reunite the family',
          'To light every path',
          'To chase off the parents',
          'Wick wants the babies to see their parents’ glow.',
        ],
        [
          '“The little wings were tired from chasing every lamp. I darkened the sky to let them rest.”',
          'To give them a break',
          'To start another race',
          'To catch the babies',
          'Wick has seen tired wings. Darkness gives them a rest.',
        ],
        [
          '“Only the home lamp should glow on their first flight. The moths need a path they can follow.”',
          'To make one clear path',
          'To build more rooms',
          'To light up the sky',
          'One light marks their way on a first flight.',
        ],
      )
      return question(
        'Read Wick’s last line',
        'Infer a character’s motive',
        text,
        'Why did Wick want the stars to go dark?',
        [right, b, c],
        'Imagine what it would be like to be a little moth. Which choice would solve the problem in Wick’s note?',
        `${why} “I was trying to help,” says Wick. “Will you help too?”`,
      )
    }
    case 26: {
      const [plan, line] = pick(
        ['offer to make a lamp', 'We can build one lantern.'],
        ['say where the light should go', 'Shine it towards home.'],
        ['invite Wick to come', 'Please fly with us.'],
        ['explain how bright the light should be', 'Keep the glow soft.'],
        ['promise the moths a guide', 'We will guide you home.'],
      )
      return ordered(
        'Send our plan',
        'Build a message for a purpose',
        `Time to ${plan}. The tiny moths listen from inside the picture book.`,
        'Put the message in order.',
        line.split(' '),
        'Start with the capital letter. Read the line aloud. Does it say what the crew wants?',
        `“${line}” Wick takes your paw. A tiny picture of a sun appears in the air. Let’s go!`,
      )
    }
    default:
      throw new RangeError('Unknown Living Library task')
  }
}
