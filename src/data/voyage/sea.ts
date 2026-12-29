import type { Challenge } from '../quest'
import { clock, dial, fraction, groups, lengths, numbers, sayTime } from './helpers.ts'

// Clockwork Sea. The mechanic's rule is to name what one bundle means.
// A dial, a section of a valve and a pair of floats each have their own units.
export function sea(index: number, seed: number): Challenge {
  const step = (size: number, shift = 0) => ((seed % size) + shift) % size
  const part = (...parts: string[]) => parts[step(parts.length, index)]
  const colour = part('blue', 'red', 'gold', 'pink', 'green', 'silver', 'purple')
  const kit = part('hooks', 'clips', 'pins', 'bolts', 'rings', 'cogs', 'springs')
  switch (index) {
    // Tidepool Wharf
    case 0: {
      const n = 2 + step(4, 1)
      return {
        title: 'Float the jetty',
        skill: 'Count pairs',
        text: `The jetty is sinking! Clip a pair of floats to each of the ${n} ${colour} boards. “I count two for every board,” says Pip.`,
        ask: 'How many floats will hold up these boards?',
        choices: numbers(n * 2, n, n * 2 + 2),
        visual: groups(n, 2),
        hint: 'Count two dots in each pair. The first pair makes 2. Add 2 for each new pair.',
        why: `${n} pairs make ${n * 2} floats. Count them in twos. The boards lift Pip’s wet paws out of the water!`,
      }
    }
    case 1: {
      const gap = 3 + step(8)
      const fitted = 8 + step(13, 1)
      const total = gap + fitted
      return {
        title: 'Fill the gaps',
        skill: 'Find a missing amount',
        text: `The last board needs ${total} ${kit}. Bit has fitted ${fitted} of them. His tool belt has sprung a leak!`,
        ask: `How many more ${kit} should we fetch?`,
        choices: numbers(gap, gap + 1, total + fitted),
        hint: `Count on from ${fitted} to ${total}. Keep track of how many steps you take. Check by adding those steps to ${fitted}.`,
        why: `${fitted} + ${gap} = ${total}. The last gap closes. A crab hands Bit his empty tool belt.`,
      }
    }
    case 2: {
      const start = 10 * (1 + step(6, 1)) + 2 + step(8, 3)
      const values = [start, start + 2, start + 5, start + 8]
      return {
        title: 'Set the landing lights',
        skill: 'Order numbers across a ten',
        text: `The ${colour} floats have number tags. Light them up in order so the ship can land. The lowest number comes first.`,
        ask: 'Tap all four tags from lowest to highest.',
        choices: numbers(...values),
        order: true,
        hint: 'Compare tens first. If two tags have the same tens, read the ones. For instance, 18 comes before 21.',
        why: `${values.join(' → ')}. Each number is greater than the last. We’ve got a landing strip!`,
      }
    }
    case 3: {
      const n = 2 + step(4)
      return {
        title: 'Hook up the lift',
        skill: 'Count groups of three',
        text: `Our toolbox is in the sea! The lift has ${n} ${colour} ropes. Clip 3 hooks to each rope. Pip counts, “Three on the first, then three more…”`,
        ask: 'How many hooks go on the ropes altogether?',
        choices: numbers(n * 3, n + 3, n * 3 + 3),
        visual: groups(n, 3),
        hint: 'Look at each group of dots and count on by three. You can also count the dots one at a time.',
        why: `${n} × 3 = ${3 * n}. The ropes catch the handle. Bit reels in a sock as well.`,
      }
    }
    case 4: {
      const start = 3 * (1 + step(6))
      const next = start + 9
      return {
        title: 'Climb the rope',
        skill: 'Notice jumps of three',
        text: `The ${colour} rope has knots at equal gaps. Bit reads their marks from the bottom. “${start}, ${start + 3}, ${start + 6}, smudge, ${start + 12}.”`,
        ask: 'Which number did the spray wash away?',
        choices: numbers(next, start + 7, start + 10),
        hint: `Try the jump from ${start} to ${start + 3}. Use the same jump after ${start + 6} and check the last mark still fits.`,
        why: `Add 3 each time. ${start + 6} + 3 = ${next}, then ${next} + 3 = ${start + 12}. Up comes the toolbox!`,
      }
    }
    case 5: {
      const n = 3 + step(6)
      return {
        title: 'Stow the ropes',
        skill: 'Count how many threes',
        text: `Pip hangs ${n * 3} ${colour} ropes on a rack. Each hook takes exactly 3 ropes. “How many groups of three can I make?”`,
        ask: 'How many full hooks will we use?',
        choices: numbers(n, n + 1, n * 3 + 3),
        hint: `Start at 3 and count in threes up to ${n * 3}. Hold up one finger for each group of three.`,
        why: `${n} hooks × 3 ropes = ${n * 3} ropes. A perfect fit! The path to the shell boats is clear.`,
      }
    }
    case 6: {
      const n = 2 + step(4)
      return {
        title: 'Double the shells',
        skill: 'Build fours by doubling pairs',
        text: `${n} boats carry 2 ${colour} shells each. That’s ${n * 2} shells. The tide brings each boat another pair. Now each boat has 4.`,
        ask: 'How many shells do the boats carry now?',
        choices: numbers(n * 4, n * 2, n * 4 + 2),
        visual: groups(n, 4),
        hint: `The boats have twice as many shells now. Double ${n * 2} by adding ${n * 2} again. Check by counting the dots.`,
        why: `${n * 2} + ${n * 2} = ${n * 4}. That’s ${n} groups of four. All the boats are ready to move!`,
      }
    }
    case 7: {
      const loads = [
        [5, 4, 2],
        [4, 5, 3],
        [8, 3, 5],
        [7, 6, 3],
        [4, 2, 3],
        [8, 5, 3],
        [5, 3, 4],
        [6, 3, 2],
      ][step(8)]
      const sorted = loads
        .map((count, i) => ({ label: count + ' × ' + (2 + i), total: count * (2 + i) }))
        .sort((a, b) => a.total - b.total)
      return {
        title: 'Guide the boats',
        skill: 'Compare groups of 2, 3 and 4',
        text: `The boat with the fewest shells goes through the ${colour} lock first. Each tag shows trays × shells per tray. So 2 × 4 means two trays of four shells.`,
        ask: 'Tap the loads from fewest shells to most.',
        choices: sorted.map((load) => load.label),
        order: true,
        hint: 'Find each total before comparing. For fours, count in twos and double that result. Check all three totals.',
        why: `${sorted.map((load) => load.total).join(' → ')} shells. The number of trays alone can fool us! The lock lifts the boats.`,
      }
    }
    case 8: {
      const n = 3 + step(7)
      return {
        title: 'Balance the ferry',
        skill: 'Share between four',
        text: `Share ${n * 4} ${colour} shells equally between 4 baskets. The ferry tips if one basket has more shells than the others.`,
        ask: 'How many shells go in each basket?',
        choices: numbers(n, n * 2, n + 1),
        hint: 'Draw four baskets. Deal out one shell to each in turn. Or split the total in half, then halve each share.',
        why: `4 baskets × ${n} shells = ${n * 4}. The steady ferry sails out and the channel opens. Hear that ticking?`,
      }
    }
    // Gear Reef
    case 9: {
      const n = 2 + step(4, 1)
      return {
        title: 'Fit the small cogs',
        skill: 'Use the four times table',
        text: `The wheel is stuck! Its ${n} ${colour} cogs need 4 teeth each. A tooth is one little bump round the edge of a cog.`,
        ask: 'How many teeth should Bit make in all?',
        choices: numbers(n * 4, n + 4, n * 4 + 4),
        visual: groups(n, 4),
        hint: 'Think of two pairs on each cog. Count in fours, or count every dot to check.',
        why: `${n} × 4 = ${n * 4}. One group of four for each cog. The wheel begins to twitch.`,
      }
    }
    case 10: {
      const n = 2 + step(4, 1)
      return {
        title: 'Build the big cogs',
        skill: 'Double fours to make eights',
        text: `${n} small cogs have ${n * 4} teeth in all. Each of the ${n} big ${colour} cogs has twice as many teeth as a small cog. That’s 8 each!`,
        ask: 'How many teeth do the big cogs have in all?',
        choices: numbers(n * 8, n * 4, n * 8 - 4),
        visual: groups(n, 8),
        hint: `There are still ${n} cogs. Double the total for fours. Add ${n * 4} to itself and count the groups of eight to check.`,
        why: `${n * 4} + ${n * 4} = ${n * 8}. That’s ${n} eights. Bit tries to brush all those teeth with a toothbrush!`,
      }
    }
    case 11: {
      const n = 2 + step(7)
      return {
        title: 'Turn the great wheel',
        skill: 'Group in eights',
        text: `The wheel has room for ${n * 8} ${kit}. The machine fits 8 on every turn. Stop when every space is full.`,
        ask: 'How many turns will that take?',
        choices: numbers(n, n * 2, n + 1),
        hint: `Start at 8 and add 8 each turn. Stop when you reach ${n * 8}. How many turns did you count?`,
        why: `${n} turns × 8 = ${n * 8}. The wheel rolls round and a curtain of bubbles shoots up!`,
      }
    }
    case 12: {
      const [total, lit] = [
        [4, 3],
        [6, 2],
        [8, 1],
        [4, 1],
        [6, 4],
        [8, 3],
        [6, 1],
        [8, 5],
      ][step(8)]
      return {
        title: 'Read the bubble valve',
        skill: 'Name a fraction of a whole',
        text: `Pip finds a valve by the ${colour} coral. “I count all the equal parts for the bottom number and the lit parts for the top.”`,
        ask: 'What fraction of the valve is lit?',
        choices: [`${lit}/${total}`, `${total - lit}/${total}`, `${lit}/${total + 1}`],
        visual: fraction(total, lit),
        hint: 'For example, 1 lit part out of 4 equal parts gives 1/4. Count the lit parts here, then count all the parts.',
        why: `Of the ${total} equal parts, ${lit} ${lit === 1 ? 'is' : 'are'} lit. That’s ${lit}/${total}. The valve clicks and a bubble pops on Bit’s nose.`,
      }
    }
    case 13: {
      const n = 2 + step(8)
      return {
        title: 'Send a quarter to the pump',
        skill: 'Find a quarter of a set',
        text: `The tank has ${n * 4} ${colour} pearls. The pump needs one quarter. Divide the pearls into four equal shares and send one share.`,
        ask: 'How many pearls go to the pump?',
        choices: numbers(n, n * 2, 3 * n),
        visual: fraction(4, 1),
        hint: `Half of ${4 * n} is ${2 * n}. Halve that again for one quarter. Check that four of your shares fill the tank.`,
        why: `${n * 4} ÷ 4 = ${n}. Each equal part holds ${n} pearls, so one part is enough. The pump purrs.`,
      }
    }
    case 14: {
      const half = 2 + step(3)
      return {
        title: 'Open the valve halfway',
        skill: 'Recognise equivalent halves',
        text: `The valve by the ${colour} coral needs half its sections lit. It has ${half * 2} equal sections in a row. Bit has lit the first one so far.`,
        ask: 'What fraction should be lit when he finishes?',
        choices: [`${half}/${half * 2}`, `1/${half * 2}`, `${half + 1}/${half * 2}`],
        visual: fraction(half * 2, 1),
        hint: 'Split all the sections into two equal sets. How many in one set? That goes above the total number of sections.',
        why: `${half} lit and ${half} dark make two equal shares. ${half}/${half * 2} is half. The bubbles clear!`,
      }
    }
    case 15: {
      const n = 3 + step(7)
      return {
        title: 'Check Bit’s order',
        skill: 'Choose a multiplication method',
        text: `We need ${n} strips of ${kit}, with 8 on each strip. Bit adds ${n} and 8. “Is that how I find the total, Captain?”`,
        ask: `Which calculation gives the total number of ${kit}?`,
        choices: [`${n} × 8`, `${n} + 8`, `${n} × 4`],
        hint: `Try two strips. Would you use 2 + 8 or 8 + 8? Here you need 8 repeated ${n} times.`,
        why: `For ${n} groups of 8, multiply. ${n} × 8 = ${n * 8}. Bit orders the full set and gives you a little bow.`,
      }
    }
    case 16: {
      const [a, b, c] = [
        [2, 2, 2],
        [3, 2, 3],
        [4, 2, 2],
        [5, 5, 3],
        [3, 4, 4],
        [5, 3, 4],
        [4, 5, 3],
        [6, 4, 2],
      ][step(8)]
      const weights = [
        { label: `${a} × 3 + 1`, total: 3 * a + 1 },
        { label: `${b} × 4`, total: 4 * b },
        { label: `${c} × 4 + 2`, total: 4 * c + 2 },
      ].sort((x, y) => x.total - y.total)
      return {
        title: 'Start the sorting belt',
        skill: 'Compare products with extras',
        text: `The ${colour} belt sorts boxes by weight. Each tag counts cogs. For 2 × 3 + 1, count two groups of three then add one loose cog.`,
        ask: 'Tap the tags from fewest cogs to most. Every cog weighs the same.',
        choices: weights.map((w) => w.label),
        order: true,
        hint: 'Count the groups first, then add any loose cogs. You can sketch the three boxes and count each one.',
        why: `${weights.map((w) => w.total).join(' → ')} cogs. The belt slides the lightest box under a glint of silver.`,
      }
    }
    case 17: {
      const n = 3 + step(6)
      const bent = 2 + step(5, 1)
      const all = n * 8
      return {
        title: 'Free the silver scrap',
        skill: 'Multiply then subtract',
        text: `The crane needs ${kit}. We have ${n} trays with 8 ${kit} on each. Bit finds ${bent} bent ones in all and puts them aside.`,
        ask: `How many good ${kit} are left for the crane?`,
        choices: numbers(all - bent, all, all + bent),
        hint: `Count ${n} eights for the full trays. Try doubling ${n} fours. Now take away the bent ones just once.`,
        why: `${n} × 8 = ${all}. Take away ${bent} to leave ${all - bent}. The crane lifts a scrap of paper out of the coral!`,
      }
    }
    // Storm Spire
    case 18: {
      const extra = 5 + step(28) * 3
      return {
        title: 'Measure the tower line',
        skill: 'Read metres and centimetres',
        text: `The ladder needs a ${colour} rope. Bit measures 1 metre and another ${extra} centimetres. Pip knows 1 metre is 100 centimetres.`,
        ask: 'How long is the rope in centimetres?',
        choices: lengths(100 + extra, 10 + extra, 100 - extra),
        hint: 'A whole metre gives 100 cm. Then add the extra length. For example, 1 m and 20 cm make 120 cm.',
        why: `100 cm + ${extra} cm = ${100 + extra} cm. Pip ties the rope to the ladder.`,
      }
    }
    case 19: {
      const n = 1 + step(3),
        a = 4 + step(33),
        b = 3 + step(24)
      return {
        title: 'Arrange the ladder ropes',
        skill: 'Order lengths in mixed units',
        text: `Hang the ${colour} ropes from shortest to longest. The labels use metres and centimetres. Check them all in centimetres first.`,
        ask: 'Tap the lengths from shortest to longest.',
        choices: [`${n * 100 - a} cm`, `${n} m`, `${n * 100 + b} cm`],
        order: true,
        hint: 'For each metre count 100 centimetres. Compare that number with each of the two centimetre labels.',
        why: `${n} m is ${100 * n} cm. That’s between ${n * 100 - a} cm and ${n * 100 + b} cm. The ladder unfolds!`,
      }
    }
    case 20: {
      const m = 1 + step(3)
      const cut = 22 + step(49)
      return {
        title: 'Reach the lamp',
        skill: 'Subtract a length in cm',
        text: `A ${colour} line is ${m} m long. Pip cuts off ${cut} cm to tie the ladder. The rest goes up to the lamp.`,
        ask: 'How many centimetres of line reach the lamp?',
        choices: lengths(m * 100 - cut, m * 100, m * 100 + cut),
        hint: `${m} m is ${m * 100} cm. Count up from ${cut} cm to ${m * 100} cm. The gap is the length we kept.`,
        why: `${m * 100} − ${cut} = ${m * 100 - cut} cm. Put the cut piece back to check. The lamp swings into place.`,
      }
    }
    case 21: {
      const h = 1 + step(10, 4)
      const mins = 5 * step(11, 4) + 5
      const t = h * 60 + mins
      return {
        title: 'Read the tower clock',
        skill: 'Tell time to five minutes',
        text:
          seed === 0
            ? `The ${colour} light comes on. Bit needs the time for his log. “I start with the hour the short hand has passed,” says Pip.`
            : `The ${colour} light comes on. Bit needs the time for his log.`,
        ask: 'What time is on the tower clock?',
        choices: [clock(t), clock(t + 60), clock(h * 60 + mins / 5)],
        visual: dial(h, mins),
        hint: 'The long hand counts minutes. Count in fives from 12 to its tip. A long hand at 2 means 10 minutes past.',
        why: `The short hand has passed ${h}. The long hand at ${mins / 5} marks ${mins} minutes. It’s ${sayTime(h, mins)}. Bit writes ${clock(t)}.`,
      }
    }
    case 22: {
      const h = 2 + step(8)
      const from = 5 + 5 * step(4, 1)
      const gap = 10 + 5 * step(5)
      const to = from + gap
      return {
        title: 'Time the beam',
        skill: 'Find elapsed minutes',
        text: `The beam touches a ${colour} flag at ${clock(h * 60 + from)}. It reaches the far wall at ${clock(h * 60 + to)} in the same hour.`,
        ask: 'How many minutes pass between the flag and the wall?',
        choices: [gap + ' min', to + ' min', gap - 5 + ' min'],
        hint: 'The hour stays the same. Count forward in five-minute jumps. Count only the minutes after the beam hits the flag.',
        why: `${to} − ${from} = ${gap} minutes. Check by adding ${gap} to ${from}. Now Bit can steer the lamp!`,
      }
    }
    case 23: {
      const h = 2 + step(8),
        until = 5 + 5 * step(4),
        after = 5 + 5 * step(7, 2)
      const start = h * 60 + 60 - until
      const end = (h + 1) * 60 + after
      return {
        title: 'Search beyond the rocks',
        skill: 'Add minutes across an hour',
        text: `The ${colour} beam points at the rocks at ${clock(start)}. The lamp takes ${end - start} minutes to turn towards the open sea.`,
        ask: 'At what time will the beam reach a sail out at sea?',
        choices: [clock(end), clock(end + until), clock(end - 60)],
        hint: `Count ${until} minutes to ${clock((h + 1) * 60)}. Take those ${until} away from the ${end - start} minutes and count on the rest.`,
        why: `${until} minutes to the hour and ${after} more make ${end - start}. At ${clock(end)} a tiny sail glows in the beam!`,
      }
    }
    case 24: {
      const n = 2 + step(7)
      return {
        title: 'Weave the net',
        skill: 'Select the relevant group size',
        text: `Pip’s ${colour} net has ${n} rows of 3 loops. Bit’s net has the same number of rows with 8 loops in each.`,
        ask: 'How many loops does Bit’s net have?',
        choices: numbers(n * 8, n * 3, n * 4),
        hint: `Keep the same ${n} rows. Count eight for each of those rows. Double your total for fours to check.`,
        why: `Bit needs ${n} groups of eight. ${n} × 8 = ${n * 8} loops. Both nets are ready!`,
      }
    }
    case 25: {
      const n = 3 + step(7)
      const extra = 1 + step(5)
      const answer = 3 * n + extra
      return {
        title: 'Tie the anchor knots',
        skill: 'Multiply then add',
        text: `Each of ${n} ${colour} lines needs 3 knots. Pip ties ${extra} more ${extra === 1 ? 'knot' : 'knots'} on the anchor itself.`,
        ask: 'How many knots are there altogether?',
        choices: numbers(answer, 3 * n, 3 * (n + extra)),
        hint: 'Make three knots for each line. Then add the number on the anchor just once.',
        why: `${n} × 3 = ${3 * n}. Add ${extra} for the anchor to make ${answer}. Even the biggest wave can’t shift this net!`,
      }
    }
    case 26: {
      const n = 2 + step(7)
      const spare = 2 + step(5)
      const target = n * 8 + spare
      const partName = part('clips', 'loops', 'rings', 'hooks', 'pins')
      return {
        title: 'Catch the silver boat',
        skill: 'Work backwards from a total',
        text: `The net needs ${target} ${partName} in all. We have ${spare} loose ones and sealed bags of 8. Pip wants exactly enough.`,
        ask: 'How many whole bags should we open?',
        choices: numbers(n, n + 1, n * 2),
        hint: `Set the ${spare} loose ones aside. How many ${partName} must come from bags? Count that many in eights.`,
        why: `${n} bags × 8 = ${n * 8}. Add the ${spare} loose ones to make ${target}. Up comes a silver boat no bigger than Pip’s paw!`,
      }
    }
    default:
      throw new RangeError('Unknown Clockwork Sea task')
  }
}
