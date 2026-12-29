import type { Challenge } from './quest'

// A seed identifies one trip, including after saving mid-job. Each job has
// a rotating story detail and independently varying quantities. A new trip
// keeps the same strategy available without repeating the same prompt.
function trip(index: number, seed: number) {
  const turn = Math.abs(Math.trunc(seed))
  const cycle = (size: number, shift = 0) => (turn + shift) % size
  const pick = <T>(...items: T[]) => items[cycle(items.length, index)]
  const supplies = pick('lanterns', 'flags', 'badges', 'cups', 'lights', 'ribbons', 'bells')
  const snack = pick('moon buns', 'star pies', 'puffs', 'ice pops', 'biscuits', 'fruit bars', 'cherries')
  const stop = pick('Star Bay', 'Mars Gate', 'Ring Park', 'Cloud Pier', 'Luna Lake')
  return { cycle, pick, supplies, snack, stop }
}
const numbers = (...values: number[]) => values.map(String)
const clock = (minutes: number) => Math.floor(minutes / 60) + ':' + String(minutes % 60).padStart(2, '0')
const pence = (n: number) => n + 'p'

export function maths(index: number, seed: number): Challenge {
  const { cycle, pick, supplies, snack, stop } = trip(index, seed)
  switch (index) {
    // Cargo docks. Read the label, move one bundle and plan a route.
    case 0: {
      const h = 2 + cycle(7),
        t = 2 + cycle(7, 1),
        u = 2 + cycle(7, 4)
      const bay = h * 100 + t * 10 + u
      return {
        title: 'Find the right bay',
        skill: 'Place value',
        text: `“I read hundreds first,” says Pip. The bay label for the ${supplies} says, “${h} hundreds, ${t} tens and ${u} ones”.`,
        ask: 'Which bay should Bit open?',
        choices: numbers(bay, h * 100 + u * 10 + t, t * 100 + h * 10 + u),
        hint: `Read left to right. ${h} hundreds make ${h * 100}. Add ${t} packs of ten, then the loose ones.`,
        why: `${h * 100} + ${t * 10} + ${u} = ${bay}. The bay slides open!`,
      }
    }
    case 1: {
      const start = 214 + cycle(6) * 100 + cycle(5) * 10 + cycle(4)
      return {
        title: 'Count the extra bundle',
        skill: 'Add a ten',
        text: `We have ${start} ${supplies}. Pip finds a bundle of 10 more under a bot’s seat.`,
        ask: 'What total goes on the new label?',
        choices: numbers(start + 10, start + 1, start + 100),
        hint: 'One bundle adds one ten. For example, 243 becomes 253. The ones stay put.',
        why: `${start} + 10 = ${start + 10}. One new bundle, one more ten. Label printed!`,
      }
    }
    case 2: {
      const h = (2 + cycle(6)) * 100
      const t = 2 + cycle(3),
        u = 6 + cycle(4)
      const values = [h + t * 10 + u, h + u * 10 + t, h + 100 + t]
      return {
        title: 'Route the trolley',
        skill: 'Order three-digit numbers',
        order: true,
        text: `Bay numbers go up along the ramp. Collect the ${supplies} on one trip, starting at the lowest number.`,
        ask: 'Tap the bays from smallest to largest.',
        choices: numbers(...values),
        hint: 'Look at the hundreds first. If two match, compare their tens before the ones.',
        why: `${values.join(' → ')}. Same hundreds in the first two, so compare the tens. ${t} comes before ${u}.`,
      }
    }
    // Combine and dispatch stock, first in whole tens, then over a ten.
    case 3: {
      const a = 222 + cycle(6) * 100 + cycle(3) * 10 + cycle(4)
      const tens = 20 + cycle(3) * 10,
        ones = 2 + cycle(3, 1)
      const b = tens + ones
      return {
        title: 'Merge the deliveries',
        skill: 'Add tens and ones',
        text: `The silver ship brings ${a} ${supplies}. The red ship brings ${b}. One cart will carry them all.`,
        ask: 'How many go on the cart?',
        choices: numbers(a + b, a + tens, a + ones),
        hint: `Split ${b} into ${tens} and ${ones}. Add the tens to ${a} first. Then add the ones.`,
        why: `${a} + ${tens} = ${a + tens}. Another ${ones} makes ${a + b} ${supplies}. The wheels squeak!`,
      }
    }
    case 4: {
      const a = 268 + cycle(6) * 100 + cycle(3) * 10 + cycle(2)
      const tens = 20 + cycle(4) * 10,
        ones = 2 + cycle(5)
      const b = tens + ones
      return {
        title: 'Send a batch upstairs',
        skill: 'Subtract tens and ones',
        text: `There are ${a} ${supplies} on the dock. A lift takes ${b} up to the roof stalls.`,
        ask: 'How many stay on the dock?',
        choices: numbers(a - b, a - tens, a + b),
        hint: `The lift takes things away. Start at ${a}, take away ${tens}, then take away ${ones}.`,
        why: `${a - b} stay. To check, add back the lift load. ${a - b} + ${b} = ${a}.`,
      }
    }
    case 5: {
      const a = 237 + cycle(6) * 100 + cycle(3) * 10 + cycle(3)
      const b = 15 + cycle(4),
        jump = 10 - (a % 10)
      return {
        title: 'Top up the sorter',
        skill: 'Bridge a ten',
        text: `Bit has scanned ${a} ${supplies}. A hatch pops open and ${b} more drop in. He scans those too.`,
        ask: 'What should the scanner show now?',
        choices: numbers(a + b, a + b - 10, a + 10),
        hint: `Reach the next ten. ${a} + ${jump} = ${a + jump}. How much of the extra ${b} is left to add?`,
        why: `${b} splits into ${jump} and ${b - jump}. From ${a + jump}, add ${b - jump} to reach ${a + b}. Sorter full!`,
      }
    }
    // Three jobs requiring the pilot to decide which quantity is missing.
    case 6: {
      const a = 146 + cycle(7) * 100 + cycle(3) * 10 + cycle(4)
      const jump = 10 - (a % 10)
      const b = a + 15 + cycle(7)
      return {
        title: 'Fill the empty slots',
        skill: 'Count on to find a difference',
        text: `A display needs ${b} ${supplies}. Pip has fitted ${a}. He can see a few empty slots.`,
        ask: 'How many more does Pip need?',
        choices: numbers(b - a, b - a - jump, b - a + 10),
        hint: `Count up from ${a}. First jump ${jump} to ${a + jump}. Then jump to ${b}. Add the jumps.`,
        why: `${jump} + ${b - a - jump} = ${b - a}. Check the display. ${a} + ${b - a} = ${b}. Every slot is full!`,
      }
    }
    case 7: {
      const a = 134 + cycle(5) * 100 + cycle(4) * 10
      const b = 21 + cycle(4),
        c = 12 + cycle(3)
      return {
        title: 'Update the stock list',
        skill: 'Add then subtract',
        text: `We start with ${a} ${supplies}. A shuttle drops off ${b} more. Bit then delivers ${c} to a shop.`,
        ask: 'How many do we have left?',
        choices: numbers(a + b - c, a + b, a + b + c),
        hint: `Add the new delivery first. ${a} + ${b} = ${a + b}. Which part of that total goes to the shop?`,
        why: `${a} + ${b} = ${a + b} before Bit leaves. ${a + b} − ${c} = ${a + b - c} left on the list.`,
      }
    }
    case 8: {
      const a = 62 + cycle(4),
        b = 52 + cycle(3)
      const packed = 20 + cycle(4) * 10
      return {
        title: 'Pack the last order',
        skill: 'Combine orders and find a gap',
        text: `One stall needs ${a} ${supplies}. Another needs ${b}. Bit has packed ${packed} of these so far.`,
        ask: 'How many more must we pack for both stalls?',
        choices: numbers(a + b - packed, a + b, a - packed),
        hint: `Combine both orders. ${a} + ${b} = ${a + b}. Take off the ones Bit has packed.`,
        why: `${a + b} − ${packed} = ${a + b - packed}. The last crate shuts. All stalls supplied!`,
      }
    }
    // Comet Café. Reconnect familiar facts to groups on plates.
    case 9: {
      const count = 3 + cycle(3)
      return {
        title: 'Plate the pairs',
        skill: 'Groups of two',
        text: `Pip puts 2 ${snack} on each of ${count} plates. A hungry crew is waiting!`,
        ask: 'How many treats should leave the kitchen?',
        choices: numbers(count * 2, count + 2, (count + 1) * 2),
        visual: { kind: 'groups', count, each: 2 },
        hint: 'One plate has two treats. Count the groups in twos. Two plates would be 2 + 2 = 4.',
        why: `${count} × 2 = ${count * 2}. Every plate has a pair. Lunch is served!`,
      }
    }
    case 10: {
      const packs = pick([3, 3, 1], [6, 2, 2], [4, 5, 2], [7, 4, 1], [8, 3, 3], [9, 5, 2])
      const orders = packs
        .map((n, i) => ({ label: `${n} × ${[2, 5, 10][i]}`, total: n * [2, 5, 10][i] }))
        .sort((a, b) => a.total - b.total)
      return {
        title: 'Sort the snack orders',
        skill: 'Compare products',
        order: true,
        text: `Three stalls ordered ${snack}. Each ticket shows packs × treats in each pack. Serve the smallest order first.`,
        ask: 'Tap the tickets from fewest treats to most.',
        choices: orders.map((o) => o.label),
        hint: 'Work out each total before you sort. For 2 × 5, count two fives to get 10.',
        why: orders.map((o) => o.label + ' = ' + o.total).join('. ') + '. Three orders ready!',
      }
    }
    case 11: {
      const each = 2 + cycle(4),
        total = 5 * each
      return {
        title: 'Share the picnic box',
        skill: 'Divide by five',
        text: `Split ${total} ${snack} equally between 5 tables. Use the whole box.`,
        ask: 'How many does each table get?',
        choices: numbers(each, each + 1, total - 5),
        hint: `Give each table one treat. That uses 5. Count in fives to ${total}. How many rounds can you deal out?`,
        why: `${total} ÷ 5 = ${each} per table. Check by counting 5 groups of ${each}. That makes ${total}.`,
      }
    }
    // Extend equal groups to three and four per plate, then reverse.
    case 12: {
      const count = 2 + cycle(4)
      return {
        title: 'Make triple stacks',
        skill: 'Groups of three',
        text: `A chef stacks 3 ${snack} on each plate. The crew wants ${count} plates.`,
        ask: 'How many treats go into the stacks?',
        choices: numbers(count * 3, count + 3, (count + 1) * 3),
        visual: { kind: 'groups', count, each: 3 },
        hint: 'One group is one stack. Count three in it. Each extra group adds three more.',
        why: `${Array(count).fill('3').join(' + ')} = ${count * 3}. That’s ${count} stacks of three. Pip’s stack does a wobble!`,
      }
    }
    case 13: {
      const count = 3 + cycle(3)
      return {
        title: 'Pack the boxes',
        skill: 'Groups of four',
        text: `Pack 4 ${snack} in each box. The next ship orders ${count} full boxes.`,
        ask: 'How many treats should we pack?',
        choices: numbers(count * 4, count * 2, count === 4 ? count * 3 : count + 4),
        visual: { kind: 'groups', count, each: 4 },
        hint: `Four is two pairs. With 2 per box you’d need ${count * 2}. Double that for 4 per box.`,
        why: `${count * 2} + ${count * 2} = ${count * 4}. That’s ${count} × 4. Boxes ready for take-off!`,
      }
    }
    case 14: {
      const count = 3 + cycle(2),
        each = 3 + cycle(5),
        total = count * each
      return {
        title: 'Share the treats',
        skill: 'Share between three or four',
        text: `${count} visitors want to share ${total} ${snack} equally. Nothing should go spare.`,
        ask: 'How many treats does each visitor get?',
        choices: numbers(each, each - 1, each + 1),
        hint: `Give each visitor one at a time. Each round uses ${count}. How many rounds use exactly ${total}?`,
        why: `${total} ÷ ${count} = ${each}. ${count} visitors with ${each} each use all ${total} treats!`,
      }
    }
    // Fraction pictures represent equal portions of one batch.
    case 15: {
      const total = 8 + cycle(7) * 2
      return {
        title: 'Save half for the band',
        skill: 'Half of a quantity',
        text: `A box holds ${total} ${snack}. Half the treats are for the band. The café keeps the rest.`,
        ask: 'How many treats should we save?',
        choices: numbers(total / 2, total - 2, total / 2 + 1),
        visual: { kind: 'fraction', total: 2, lit: 1 },
        hint: `One half is one of two equal shares. Which number added to itself gives ${total}?`,
        why: `${total / 2} + ${total / 2} = ${total}. The band gets ${total / 2} and the café keeps the other half.`,
      }
    }
    case 16: {
      const total = 12 + cycle(5) * 4
      return {
        title: 'Pack a quarter to go',
        skill: 'Quarter of a quantity',
        text: `A tray holds ${total} ${snack}. Take one quarter of the treats for the train crew.`,
        ask: 'How many treats go to the train?',
        choices: numbers(total / 4, total / 2, total === 12 ? 4 : total - 4),
        visual: { kind: 'fraction', total: 4, lit: 1 },
        hint: `One quarter is one of four equal shares. Halve ${total} to get ${total / 2}. Then halve that again.`,
        why: `${total} ÷ 4 = ${total / 4}. Four shares of ${total / 4} make the whole tray. Train snacks packed!`,
      }
    }
    case 17: {
      const count = 3 + cycle(4),
        crew = 2 + cycle(3)
      return {
        title: 'Serve the last guests',
        skill: 'Multiply then subtract',
        text: `Bit has ${count} trays with 4 ${snack} on each. The last guests take ${crew} treats in total.`,
        ask: 'How many treats are left on the trays?',
        choices: numbers(count * 4 - crew, count * 4, count * 4 + crew),
        hint: `First count the whole trays. ${count} × 4 = ${count * 4}. What leaves the trays when the guests take their treats?`,
        why: `${count * 4} − ${crew} = ${count * 4 - crew}. Every guest has a snack. Save one for Bit!`,
      }
    }
    // Festival Express. All times are on the same evening.
    case 18: {
      const hour = 3 + cycle(5)
      const minute = pick(15, 30, 45, 0)
      const at = hour * 60 + minute
      const mark = minute ? minute / 5 : 12
      const spoken =
        minute === 0
          ? `${hour} o’clock`
          : minute === 15
            ? `quarter past ${hour}`
            : minute === 30
              ? `half past ${hour}`
              : `quarter to ${hour + 1}`
      return {
        title: 'Read the station clock',
        skill: 'Tell the time',
        text: `The first passengers reach ${stop}. Bit needs the time on the station clock for their tickets.`,
        ask: 'Which time should he print?',
        choices: [clock(at), clock(at + 60), clock(at + (minute < 30 ? 30 : -30))],
        visual: { kind: 'clock', hour, minute },
        hint: 'Use the hour the short hand points to or just passed. Count in fives from 12 to the long hand.',
        why: `The long hand points to ${mark}. That’s ${spoken}. Bit prints ${clock(at)}.`,
      }
    }
    case 19: {
      const hour = (5 + cycle(2)) * 60
      const values = [hour + 35 + 5 * cycle(5), hour + 60 + 5 * cycle(4), hour + 85 + 5 * cycle(6)]
      return {
        title: 'Call the trains',
        skill: 'Order departure times',
        order: true,
        text: `Three evening trains leave ${stop}. Pip needs to call passengers for the earliest train first.`,
        ask: 'Tap the times from earliest to latest.',
        choices: values.map(clock),
        hint: 'Check the hour before the minutes. For example, 4:55 comes before 5:05.',
        why: `${values.map(clock).join(' → ')}. The last two share an hour, so their minutes decide the order.`,
      }
    }
    case 20: {
      const untilHour = 10 + 5 * cycle(3),
        after = 5 + 5 * cycle(4)
      const hour = 7 * 60
      const start = hour - untilHour
      return {
        title: 'Set the arrival alarm',
        skill: 'Add minutes across an hour',
        text: `A train leaves at ${clock(start)}. It takes ${untilHour + after} minutes to reach ${stop}. Ring the bell when it arrives.`,
        ask: 'What time should the bell ring?',
        choices: [clock(hour + after), clock(hour), clock(hour + untilHour + after)],
        hint: `An hour has 60 minutes. From ${clock(start)} it takes ${untilHour} minutes to reach ${clock(hour)}. How many minutes are left?`,
        why: `${untilHour} minutes to ${clock(hour)}, then ${after} more to ${clock(hour + after)}. Ding! Everyone off at ${stop}.`,
      }
    }
    // Turn every length or payment into the same unit before acting.
    case 21: {
      const used = 25 + cycle(10) * 5
      const material = pick('gold ribbon', 'silver tape', 'star bunting', 'blue cord')
      return {
        title: 'Trim the carriage',
        skill: 'Metres and centimetres',
        text: `Pip has 1 metre of ${material}. He uses ${used} cm around the window. Save the rest for the door.`,
        ask: 'How much is left for the door?',
        choices: numbers(100 - used, 100 - used + 10, 100 + used).map((n) => n + ' cm'),
        hint: `One metre is 100 centimetres. Start at ${used} cm and count up to 100 cm to find what’s left.`,
        why: `${used} cm + ${100 - used} cm = 100 cm. The door gets ${100 - used} cm. Pip ties a bow!`,
      }
    }
    case 22: {
      const m = 1 + cycle(2)
      const cm = m * 100
      const low = cm - 5 - 5 * cycle(5)
      const high = cm + 6 + 4 * cycle(7)
      const lengths = pick([low, cm, high], [cm, high, high + 10], [low - 10, low, cm])
      return {
        title: 'Hang the banners',
        skill: 'Compare mixed lengths',
        order: true,
        text: `The banners at ${stop} must go up like steps. Some labels are in metres (m), others in centimetres (cm).`,
        ask: 'Tap the lengths from shortest to longest.',
        choices: lengths.map((n) => (n === cm ? m + ' m' : n + ' cm')),
        hint: 'Put every length in centimetres. Each metre is 100 cm. Compare the three numbers in the same unit.',
        why: `${m} m = ${cm} cm. In centimetres the order is ${lengths.join(' → ')}. The banners fly!`,
      }
    }
    case 23: {
      const cost = 31 + cycle(8) * 5
      return {
        title: 'Give the right change',
        skill: 'Change from one pound',
        text: `A ticket to ${stop} costs ${cost}p. A visitor pays with a £1 coin.`,
        ask: 'How much change should Bit give back?',
        choices: [100 - cost, cost, 100 - cost - 10].map(pence),
        hint: `£1 is 100p. From ${cost}p count up to ${cost + 4}p, then on to 100p. Add the jumps.`,
        why: `${pence(cost)} + ${pence(100 - cost)} = 100p. The visitor pockets ${pence(100 - cost)} and boards.`,
      }
    }
    // Use the same models independently for the last passengers and sky show.
    case 24: {
      const count = 2 + cycle(3),
        fare = pick(10, 5)
      const extra = 5 + cycle(4) * 2
      const total = count * fare + extra
      return {
        title: 'Sell a group ticket',
        skill: 'Multiply fares and add a fee',
        text: `${count} friends get on at ${stop}. Each ticket costs ${fare}p. They pay one extra fee of ${extra}p for a bike.`,
        ask: 'How much should Bit charge in total?',
        choices: [total, count * fare, count * (fare + extra)].map(pence),
        hint: `Count ${count} lots of ${fare}p first. The bike travels once. Add its fee just once too.`,
        why: `${count} × ${fare}p = ${count * fare}p. Add ${extra}p for the bike to make ${total}p. All aboard!`,
      }
    }
    case 25: {
      const wait = 5 + cycle(3) * 5,
        ride = 20 + cycle(5) * 5,
        walk = 4 + cycle(4)
      const all = wait + ride + walk
      return {
        title: 'Plan the trip',
        skill: 'Combine three durations',
        text: `At ${stop}, we wait ${wait} minutes, ride for ${ride} minutes, then walk for ${walk} minutes to the market.`,
        ask: 'How many minutes does the whole trip take?',
        choices: numbers(all, wait + ride, wait + walk).map((n) => n + ' min'),
        hint: 'Draw three jumps for the wait, the ride and the walk. Add the first two times, then add the last one.',
        why: `${wait} + ${ride} = ${wait + ride}. Add ${walk} to make ${all} minutes. The first passengers reach the square!`,
      }
    }
    case 26: {
      const hour = (8 + cycle(2)) * 60
      const ride = 15 + cycle(4) * 5
      const walk = 5 + cycle(3) * 5
      const depart = hour - ride + 5 + cycle(2) * 5
      return {
        title: 'Start the sky show',
        skill: 'Two-step clock problem',
        text: `The last train leaves ${stop} at ${clock(depart)}. After a ${ride}-minute ride, everyone walks ${walk} minutes to the square.`,
        ask: 'Start the fireworks as they arrive. What time is that?',
        choices: [clock(depart + ride + walk), clock(depart + ride), clock(depart + ride + walk * 2)],
        hint: 'Count up to the next hour. Add the rest of the ride, then the walk.',
        why: `The train arrives at ${clock(depart + ride)}. Walk ${walk} minutes to reach the square at ${clock(depart + ride + walk)}. Light up the sky!`,
      }
    }
    default:
      throw new RangeError('Moon Market jobs run from 0 to 26')
  }
}
