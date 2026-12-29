import type { Challenge } from '../quest'
import { clock, dial, fraction, groups, lengths, numbers, ordered, question, sayTime } from './helpers.ts'

// Last Lantern alternates practical builds with reading the keeper's orders.
// Use this list for language tools. In particular, order puzzles may be words
// OR distances. The presence of ordered tiles alone cannot distinguish them.
export const readingJobs = [0, 2, 3, 7, 9, 13, 15, 18, 20, 22, 25, 26] as const

export function lantern(index: number, seed: number): Challenge {
  const step = (size: number, shift = 0) => ((seed % size) + shift) % size
  const pick = <T>(...items: T[]) => items[step(items.length)]
  const colour = pick('amber', 'silver', 'blue', 'pink', 'gold', 'purple', 'green')
  const pieces = pick('clips', 'pegs', 'cogs', 'hooks', 'rings', 'bolts', 'pins')
  switch (index) {
    // Sunforge
    case 0: {
      const [rule, safe, riskA, riskB] = pick(
        ['A flat bench out of the wind.', 'Flat and sheltered', 'Flat and windy', 'Sloping and sheltered'],
        ['A dry shelf in the shade.', 'Dry and shaded', 'Wet and shaded', 'Dry and sunny'],
        [
          'A wide table near the door.',
          'Wide by the door',
          'Narrow by the door',
          'Wide but far from the door',
        ],
        [
          'A low stand away from sparks.',
          'Low and clear of sparks',
          'Low beside sparks',
          'High and clear of sparks',
        ],
        ['A level floor without cracks.', 'Flat with no cracks', 'Sloping and smooth', 'Flat with a crack'],
      )
      return question(
        'Choose a work site',
        'Test a place against two clues',
        `Wick reads the plan for our baby moth lamp. “${rule}” Pip checks the first clue, then the second.`,
        'Where should we build the lantern?',
        [safe, riskA, riskB],
        'Cover the second half of the plan. Which two spots could work? Now check them against the other half.',
        `“${safe}” meets both parts of the plan. Bit jumps up and unpacks his tiny hammer!`,
      )
    }
    case 1: {
      const n = 2 + step(4, 1)
      return {
        title: 'Steady the base',
        skill: 'Count three corners per support',
        text: `The lamp stands on ${n} little ${colour} triangles. Each triangle has 3 corners. Wick wants one bolt at every corner.`,
        ask: 'How many bolts do we need altogether?',
        choices: numbers(n * 3, n + 3, n * 3 + 3),
        visual: groups(n, 3),
        hint: 'Each group of three dots stands for one triangle. Count threes or count the dots one at a time.',
        why: `${n} triangles × 3 corners = ${n * 3} bolts. Pip hops on the base. It holds!`,
      }
    }
    case 2: {
      const [text, line] = pick(
        [
          'The base is ready. Pip must wait for the bell before moving the lamp.',
          'Wait until the bell rings.',
        ],
        [
          'Bit is holding the base while the glue dries. He must stay still until sunset.',
          'Hold still until sunset.',
        ],
        ['Pip has two jobs. The lid must shut first and the test comes after.', 'Close it before testing.'],
        ['Wick can lift the base when it feels cool.', 'Lift it when cool.'],
        ['Our lantern will need its frame. Send Bit to fetch the frame right away.', 'Fetch the frame now.'],
      )
      return ordered(
        'Send a work order',
        'Order a command with a time clue',
        text,
        'Put the command in order. Start with an action.',
        line.split(' '),
        'What is the job? What tells you when? Say the whole instruction and check it fits the plan.',
        `“${line}” Your crew follows the plan. The base clicks onto the workbench.`,
      )
    }
    case 3: {
      const [job, right, b, c, detail] = pick(
        [
          'hold the lamp frame firmly in place',
          'Clamp',
          'Polish',
          'Shake',
          'A clamp grips something tightly.',
        ],
        [
          'rub the metal until it shines',
          'Polish',
          'Scrape',
          'Cover',
          'To polish is to rub something until it shines.',
        ],
        [
          'fasten two parts together',
          'Join',
          'Separate',
          'Hide',
          'To join two parts is to put them together.',
        ],
        ['make the light less bright', 'Dim', 'Heat', 'Dazzle', 'Dim means to lower the brightness.'],
        [
          'turn the lid round on its centre',
          'Spin',
          'Slide',
          'Lift',
          'A spinning lid turns round and round.',
        ],
      )
      return question(
        'Program the workbench',
        'Choose a precise verb',
        `Wick needs the machine to ${job}. There’s space for just one action word on the control.`,
        'Which word gives the right instruction?',
        [right, b, c],
        'Imagine the machine doing each action. Which movement or change would finish Wick’s job?',
        `${detail} The machine obeys, then whistles for a tea break.`,
      )
    }
    case 4: {
      const n = 3 + step(7)
      const burners = step(2) ? 4 : 8
      const total = n * burners
      return {
        title: 'Share the fuel',
        skill: 'Share between four or eight',
        text: `The frame holds ${burners} tiny burners. Wick shares ${total} ${colour} fuel beads equally between them. Every bead goes in a burner.`,
        ask: 'How many beads go in each burner?',
        choices: numbers(n, 2 * n, n + 1),
        hint: `For four burners, halve twice. For eight, halve once more. Or draw ${burners} dishes and share the beads.`,
        why: `${burners} × ${n} beads = ${total}. That uses every bead. Tiny flames flicker all round the rim.`,
      }
    }
    case 5: {
      const n = 3 + step(6, 1)
      const extra = 2 + step(4)
      return {
        title: 'Secure the frame',
        skill: 'Count repeated and loose parts',
        text: `Wick uses 4 ${pieces} on each of ${n} sides of the frame. The handle takes ${extra} more ${pieces} in all.`,
        ask: `How many ${pieces} does the whole lantern need?`,
        choices: numbers(n * 4 + extra, n * 4, (n + extra) * 4),
        hint: `First find the number on the sides. Count ${n} groups of four. Those on the handle are separate.`,
        why: `${n} × 4 = ${n * 4}. The handle adds ${extra}, making ${n * 4 + extra}. Bit gives it a good tug. Firm as a rock!`,
      }
    }
    case 6: {
      const [total, lit] = pick([4, 1], [8, 4], [6, 2], [8, 2], [6, 3], [8, 1])
      return {
        title: 'Fit the shade',
        skill: 'Find the unlit fraction',
        text: `At the ${colour} gate, the shade has equal panels. Light shines through the bright ones. The dark panels block it so the glow is gentle.`,
        ask: 'What fraction of the panels are dark?',
        choices: [`${total - lit}/${total}`, `${total - lit - 1}/${total}`, `${total - lit}/${total + 1}`],
        visual: fraction(total, lit),
        hint: 'This time count the dark panels for the top number. The bottom number counts all the equal panels.',
        why: `Count the dark panels. ${total} − ${lit} = ${total - lit}. So ${total - lit}/${total} of the shade blocks light. The glow softens.`,
      }
    }
    case 7: {
      const [text, one, two, three] = pick(
        [
          'Open the lid before lowering the shade. Lock the lid only once the shade is down.',
          'Open lid',
          'Lower shade',
          'Lock lid',
        ],
        [
          'Give the lamp to Wick after the test. The test comes after Bit fits the glass.',
          'Fit glass',
          'Test lamp',
          'Hand to Wick',
        ],
        [
          'Light the lamp after the handle clicks. Lift the lamp only when it is lit.',
          'Click handle',
          'Light lamp',
          'Lift lamp',
        ],
        [
          'Wake Bit before he checks the flame. Bring the lamp to Pip after the check.',
          'Wake Bit',
          'Check flame',
          'Bring lamp to Pip',
        ],
      )
      return ordered(
        'Set up the lamp test',
        'Sequence a procedure',
        text,
        'Tap the jobs in order, from first to last.',
        [one, two, three],
        'Read both sentences. Which job has to be done before anything else? What has to happen just before the end?',
        `${one} → ${two} → ${three}. A drop of light rolls round the glass.`,
      )
    }
    case 8: {
      const clicks = 23 + step(18)
      const target = 12 + step(8)
      const start = target + clicks
      return {
        title: 'Soften the glow',
        skill: 'Find a difference by counting up',
        text: `The ${colour} dial reads ${start}. Wick says a gentle glow needs an exact reading of ${target}. Each click back lowers it by 1.`,
        ask: 'How many clicks back will set the dial?',
        choices: numbers(clicks, target, start + target),
        hint: `Count up from ${target} to ${start} in jumps. Or take ${target} away from ${start}. Check by turning back that many clicks.`,
        why: `${start} − ${clicks} = ${target}. The lamp gives a gentle golden glow. Even the sun peeps in for a look.`,
      }
    }
    // Mirror Vale
    case 9: {
      const [text, where, right, b, c, reason] = pick(
        [
          'The path goes under an arch. Turn left after the arch, then right at the pine.',
          'just past the arch',
          'Turn left',
          'Turn right',
          'Turn back',
          'The right turn comes later, at the pine.',
        ],
        [
          'Pass the first two posts. Use the very next post to choose your path.',
          'after passing the first two',
          'Use the third post',
          'Use the second post',
          'Use the fourth post',
          'The next one after two is the third.',
        ],
        [
          'Leave the valley by the path between the pond and the wood. The far path goes to a cave.',
          'to leave the valley',
          'Go between pond and wood',
          'Take the far path',
          'Go through the wood',
          '“Between” puts the path in the gap separating the two places.',
        ],
        [
          'Take the lower trail until the ice ends. Then climb the high trail to the first mirror.',
          'when the ice ends',
          'Climb the high trail',
          'Keep going low',
          'Turn back on the ice',
          '“Then” tells you when to leave the lower trail.',
        ],
        [
          'At the blue sign go straight ahead. Turn right only after the red sign.',
          'at the blue sign',
          'Go straight on',
          'Turn right',
          'Turn left',
          'The red sign marks the turn. The blue one comes first.',
        ],
      )
      return question(
        'Read the trail sign',
        'Follow directions in order',
        text,
        `What should we do ${where}?`,
        [right, b, c],
        'Find the exact place in the question. Look for words that mean before, after or in the gap.',
        `${reason} A mirror winks at you through the snow.`,
      )
    }
    case 10: {
      const a = 35 + step(19)
      const b = 17 + step(13)
      return {
        title: 'Rig the first mirror',
        skill: 'Combine lengths and find a gap',
        text: `Our rail must be 1 metre long. Pip joins two strips end to end. The ${colour} strip is ${a} cm. The white one is ${b} cm. We need one more piece.`,
        ask: 'How long should the final piece be?',
        choices: lengths(100 - a - b, 100 - a, 100 - b),
        hint: 'One metre is 100 cm. Add the two lengths we have. Count on from there to 100. How much is missing?',
        why: `${a} + ${b} = ${a + b} cm. Another ${100 - a - b} cm makes 100 cm. The mirror glides onto the rail.`,
      }
    }
    case 11: {
      const m = 1 + step(3)
      const shorter = 6 + step(45)
      const longer = 8 + step(31)
      const longest = longer + 2 + step(5)
      return {
        title: 'Trace the mirror path',
        skill: 'Order four distances',
        text: `The ${colour} arrows show distances from camp. Visit them from nearest to furthest. Watch out for the one marked in metres!`,
        ask: 'Tap all the distances from shortest to longest.',
        choices: [`${m * 100 - shorter} cm`, `${m} m`, `${m * 100 + longer} cm`, `${m * 100 + longest} cm`],
        order: true,
        hint: 'Change metres to centimetres before sorting. Count a hundred for each metre. Look closely at the two longest.',
        why: `${m} m = ${m * 100} cm. The distances in cm are ${m * 100 - shorter}, ${m * 100}, ${m * 100 + longer}, ${m * 100 + longest}. The mirrors line up!`,
      }
    }
    case 12: {
      const n = 2 + step(4, 2)
      return {
        title: 'Join the mirrors',
        skill: 'Retrieve the eight times table',
        text: `There are ${n} ${colour} mirrors at this bend. Each mirror has 8 slots. Fit one ring in every slot to join the mirrors.`,
        ask: 'How many rings will fill all the slots?',
        choices: numbers(8 * n, 4 * n, 8 * n + 8),
        visual: groups(n, 8),
        hint: 'Count groups of eight. Or find the number of rings for four slots on each mirror and double it.',
        why: `${n} × 8 = ${8 * n}. Each mirror has a full set. Pip now has ${n} tails in the glass!`,
      }
    }
    case 13: {
      const [text, gap, right, b, c, reason] = pick(
        [
          'Waves crash below the cliff. Bit checks the lamp.',
          'Aim the light across the ___.',
          'sea',
          'see',
          'seen',
          'The waves are in the sea, spelt s-e-a. We see with our eyes, s-e-e.',
        ],
        [
          'The beam went left. Now it must turn the other way.',
          'Turn the mirror to the ___.',
          'right',
          'write',
          'rite',
          'Right is a direction. To write is to make words.',
        ],
        [
          'There is a single beam in the valley.',
          'How many beams? Just ___.',
          'one',
          'won',
          'own',
          'One tells us how many. Won means you came first.',
        ],
        [
          'The cracked mirror needs a fresh panel.',
          'Fit the ___ panel.',
          'new',
          'knew',
          'news',
          'New describes something fresh. Knew is the past of know.',
        ],
        [
          'The beam needs to get past the mountain.',
          'Guide the beam ___ the gap.',
          'through',
          'threw',
          'throw',
          'Through means in one side and out the other.',
        ],
      )
      return question(
        'Fix a mirrored message',
        'Choose a homophone by context',
        `${text} The message reads, “${gap}”`,
        'Which word fills the gap with the right spelling?',
        [right, b, c],
        'Say the whole message. Picture the instruction. Could you draw what your chosen word means?',
        `${reason} Bit reads the message and adjusts the beam.`,
      )
    }
    case 14: {
      const n = 3 + step(7)
      const loose = 1 + step(3)
      return {
        title: 'Aim round the bend',
        skill: 'Subtract, then group in fours',
        text: `We need ${4 * n + loose} ${pieces} for the final bend. Pip has ${loose} loose ${loose === 1 ? pieces.slice(0, -1) : pieces}. Each box holds 4. We need exactly enough.`,
        ask: 'How many full boxes do we need as well?',
        choices: numbers(n, n + 1, 4 * n),
        hint: `Take off the ${loose} Pip has. Count the rest in groups of four. Count how many groups you use.`,
        why: `${n} boxes × 4 = ${4 * n}. Add ${loose} to make ${4 * n + loose}. The beam bends round the mountain!`,
      }
    }
    case 15: {
      const [first, second, answer, other, last, why] = pick(
        [
          'I saw a flash at the gate.',
          'I heard a whistle after the flash.',
          'The flash came first',
          'The whistle came first',
          'They came together',
          '“After” puts the whistle later.',
        ],
        [
          'A bell rang before the mist rose.',
          'I saw the mist rise.',
          'The bell came first',
          'The mist came first',
          'They came together',
          '“Before” puts the bell earlier.',
        ],
        [
          'The fog lifted as the lamp lit.',
          'Both happened at once.',
          'They happened together',
          'The fog lifted first',
          'The lamp lit first',
          '“At once” confirms that neither came first.',
        ],
        [
          'I spotted a blue beam.',
          'Before the blue one, a gold one shone.',
          'Gold shone first',
          'Blue shone first',
          'Both started together',
          'The gold beam shone before the blue one.',
        ],
      )
      return question(
        'Compare the reports',
        'Sequence two accounts',
        `Pip says, “${first}” Wick adds, “${second}”`,
        'What do we know about the order of events?',
        [answer, other, last],
        'Read both reports. Something mentioned last could have happened first. Look for a word about time.',
        `${why} The last mirror pokes through the mist.`,
      )
    }
    case 16: {
      const h = 2 + 2 * step(4)
      const minutes = 5 * (1 + step(11, 7))
      const total = h * 60 + minutes
      return {
        title: 'Catch the flash',
        skill: 'Check which hour has passed',
        text: `The lamp flashes ${colour}. Pip looks directly at the clock, away from the mirrors. Bit needs the exact time of the flash.`,
        ask: 'What time goes in the log?',
        choices: [clock(total), clock(total + 60), clock(h * 60 + minutes / 5)],
        visual: dial(h, minutes),
        hint: 'Read the hour the short hand last passed. Then count five minutes from 12 to 1, five more to 2, and so on.',
        why: `The short hand has passed ${h}. The long hand at ${minutes / 5} marks ${minutes} minutes. It’s ${sayTime(h, minutes)}. Bit logs ${clock(total)}.`,
      }
    }
    case 17: {
      const h = 2 + 2 * step(4)
      const mins = 5 * (1 + step(11, 7))
      const delay = 5 * (1 + step(4))
      const turn = 5 * (1 + step(5, 2))
      const start = h * 60 + mins
      const finish = start + delay + turn
      return {
        title: 'Time the last turn',
        skill: 'Add two durations to a time',
        text: `The lamp flashes at ${clock(start)}. We wait ${delay} minutes for the mist to clear. The mirror then takes ${turn} minutes to turn.`,
        ask: 'When is the mirror ready?',
        choices: [clock(finish), clock(start + delay), clock(finish + 5)],
        hint: `Count on ${delay} minutes first. Then add ${turn} more. If you reach 60 minutes, start a new hour at 00.`,
        why: `${clock(start)} to ${clock(start + delay)} for the mist, then ${turn} minutes to ${clock(finish)}. A thin beam touches the distant gate!`,
      }
    }
    // Aurora Gate
    case 18: {
      const [text, ask, yes, b, c, clue] = pick(
        [
          'The big dragons carry nets. Flick carries a ribbon. Bit brings a bell.',
          'What does Flick carry?',
          'A ribbon',
          'A net',
          'A bell',
          'Flick is the baby dragon. The ribbon belongs with Flick.',
        ],
        [
          'Flick waits beside the gate. The big dragons rest by the arch. Bit sits under a tree.',
          'Where is Flick?',
          'By the gate',
          'By the arch',
          'Under a tree',
          'Beside means close to. The gate is where Flick waits.',
        ],
        [
          'Bit brings a net. Wick carries a torch. Flick drags a huge, stripy scarf.',
          'Who brings a light?',
          'Wick',
          'Flick',
          'Bit',
          'A torch gives light. Wick carries it.',
        ],
        [
          'A gold dragon waits by the gate. A silver one hovers above it. Flick is asleep in a basket.',
          'Which dragon is in the air?',
          'The silver one',
          'The gold one',
          'Flick',
          'Hovering means staying in one place in the air.',
        ],
      )
      return question(
        'Meet the team',
        'Read a detail and use a synonym',
        text,
        ask,
        [yes, b, c],
        'Read one sentence at a time. Does it tell you the person, the thing or the place you need?',
        `${clue} Wick calls the team together.`,
      )
    }
    case 19: {
      const n = 2 + step(4)
      return {
        title: 'Light a path',
        skill: 'Count groups in threes',
        text: `Each of ${n} dragons wears 3 ${colour} stars. Only the star on each tail reflects the beam.`,
        ask: 'How many stars do the dragons wear in all?',
        choices: numbers(n * 3, n + 3, n * 3 + 3),
        visual: groups(n, 3),
        hint: 'Count all the stars the dragons wear. The question asks how many they have, even if some are dark.',
        why: `${n} dragons × 3 stars = ${3 * n}. The soft trail reaches from the valley to the gate.`,
      }
    }
    case 20: {
      const [aim, line] = pick(
        ['invite the moths to follow the glow', 'Please follow the glow.'],
        ['show the way through the gate', 'Fly through this gate.'],
        ['invite the moths to come home', 'Come home with us.'],
        ['ask the moths to stay together', 'Please stay together.'],
        ['guide the moths over a bridge', 'Fly over this bridge.'],
      )
      return ordered(
        'Welcome the moths',
        'Build a friendly invitation',
        `The dragons form a line. Wick wants to ${aim}. Bit has jumbled the words again!`,
        'Make a clear invitation to the moths.',
        line.split(' '),
        'Find the capital letter. Try saying the words to the moths. What do you want them to do?',
        `“${line}” A little silver wing peeps over a rock. Here they come!`,
      )
    }
    case 21: {
      const per = pick(2, 3, 4, 5, 8)
      const flights = 2 + step(6)
      const first = flights * per
      return {
        title: 'Read the wing counter',
        skill: 'Extend an arithmetic pattern',
        text: `The ${colour} counter shows how many moths are inside. Equal groups arrive. The last three totals were ${first}, ${first + per}, ${first + 2 * per}.`,
        ask: 'What will the counter show after one more group?',
        choices: numbers(first + per * 3, first + per * 2 + 1, first + per * 4),
        hint: 'How much was added on the first jump? Check the second jump matches. Add the same amount once more.',
        why: `Each group adds ${per} moths. ${first + per * 2} + ${per} = ${first + per * 3}. The counter flips over with a happy click.`,
      }
    }
    case 22: {
      const [text, who, one, two, proof] = pick(
        [
          'The blue moths are inside. The gold moths are inside too. Silver wings still sparkle outside the gate.',
          'Silver moths',
          'Gold moths',
          'Blue moths',
          '“Outside the gate” tells us where the silver wings are.',
        ],
        [
          'Wick saw the big moths arrive. The small ones paused on the far hill. The middle ones passed through the gate.',
          'Small moths',
          'Big moths',
          'Middle moths',
          'The small ones paused on the far hill.',
        ],
        [
          'Spotted moths and striped moths are in their beds. The moths with plain wings are still coming down the path.',
          'Plain moths',
          'Spotted moths',
          'Striped moths',
          'The ones on the path have not reached their beds yet.',
        ],
        [
          'Bit ticked off the red wings and the white wings as they came in. The green wings waited outside for a friend.',
          'Green moths',
          'White moths',
          'Red moths',
          'The green wings stayed outside to wait.',
        ],
      )
      return question(
        'Check the roll call',
        'Notice an exception',
        text,
        'Which moths are still outside?',
        [who, one, two],
        'Find two groups that already made it inside. Which group is left? Look for a word that tells you where.',
        `${proof} Flick goes back to light their way.`,
      )
    }
    case 23: {
      const a = 21 + step(19)
      const b = 12 + step(6)
      const due = 2 + step(7)
      const total = a + b + due
      return {
        title: 'Count the two flocks',
        skill: 'Find what is still missing',
        text: `We expect ${total} moths in all. One flock of ${a} is inside. Another ${b} have just joined them. Flick counts the empty places.`,
        ask: 'How many more moths should Flick look for?',
        choices: numbers(due, total - a, total - b),
        hint: 'Add the two groups already inside. Count up from that total to the number we expect.',
        why: `${a} + ${b} = ${a + b} inside. Add ${due} to reach ${total}. Flick spots ${due} tiny faces peering round the gate!`,
      }
    }
    case 24: {
      const n = 3 + step(8)
      const set = pick(2, 4)
      const word = set === 2 ? 'half' : 'quarter'
      return {
        title: 'Make a cosy nest',
        skill: 'Find half or a quarter',
        text: `The nest has ${n * set} ${colour} cushions split equally between ${set} sections. The last arrivals get one ${word} of all the cushions.`,
        ask: 'How many cushions are in their section?',
        choices: numbers(n, n * set, n + 1),
        visual: fraction(set, 1),
        hint: `Share ${n * set} into ${set} equal groups. ${set === 4 ? 'Halve the whole set, then halve again.' : 'Make two matching piles.'} How many in just one group?`,
        why: `${set} equal groups of ${n} give ${set * n}. Their share is ${n} cushions. Soft enough for a moon moth’s toes!`,
      }
    }
    case 25: {
      const [first, second, yes, no, other, why] = pick(
        [
          'all moths inside',
          'gate clear',
          'All in, gate clear',
          'All in, gate crowded',
          'One out, gate clear',
          'All in means every moth is home. Nothing blocks the gate.',
        ],
        [
          'every moth home',
          'lamp off',
          'All home, lamp off',
          'All home, lamp on',
          'One lost, lamp off',
          'Every moth is home and the lamp is switched off.',
        ],
        [
          'last moth in',
          'Flick back',
          'Last in, Flick here',
          'Last out, Flick here',
          'Last in, Flick away',
          'The last moth came in and Flick has returned too.',
        ],
        [
          'nests full',
          'path empty',
          'All full, path clear',
          'All full, path busy',
          'One empty, path clear',
          'The nests are full. The path is clear of moths.',
        ],
      )
      return question(
        'Trust the all-clear',
        'Check a report against two rules',
        `Wick can light the sky once two checks are complete. First, ${first}. Second, ${second}. Three reports flash up.`,
        'Which report confirms both checks?',
        [yes, no, other],
        'Test the first part of each report. Keep the two that match. Now check the second part as well.',
        `${why} Wick puts a copper finger on the switch.`,
      )
    }
    case 26: {
      const [label, line] = pick(
        ['stars', 'Turn the stars back on!'],
        ['lanterns', 'Light the lanterns again!'],
        ['night sky', 'Wake the night sky!'],
        ['constellation', 'Bring back our constellation!'],
        ['paw print', 'Light our paw print!'],
      )
      return ordered(
        'Give the final signal',
        'Send a clear final command',
        `The moths are tucked up. Wick is waiting for your order to bring back the ${label}. One last job, Captain Lucian!`,
        'Put the words in order to light the sky.',
        line.split(' '),
        'Start with the command word. Read the message aloud. End with the exclamation mark for the big moment.',
        `“${line}” Click! One light, then another. Little wings glow through the glass.`,
      )
    }
    default:
      throw new RangeError('Unknown Last Lantern task')
  }
}
