export const zones = ['Skygrove', 'Ember Canyon', 'Frostfall']
export const stars = ['Sunny', 'Peach', 'Mint']
export const paints = [
  { name: 'Solar orange', color: '#ff741b', cost: 0 },
  { name: 'Tidal teal', color: '#18e7cf', cost: 5 },
  { name: 'Nebula purple', color: '#af71ff', cost: 15 },
  { name: 'Comet pink', color: '#ff5d9f', cost: 30 },
  { name: 'Captain gold', color: '#ffcf27', cost: 50 },
]

export type Task = { title: string; groups: number; each: number; build: boolean }
export const missions: Task[] = [
  { title: 'Start the engine', groups: 3, each: 2, build: false },
  { title: 'Power the radar', groups: 4, each: 2, build: false },
  { title: 'Switch on the rescue beam', groups: 5, each: 2, build: true },
  { title: 'Cool the engine', groups: 4, each: 5, build: false },
  { title: 'Refill the cooler', groups: 3, each: 5, build: true },
  { title: 'Switch on the rescue beam', groups: 5, each: 5, build: false },
  { title: 'Heat the engine', groups: 4, each: 10, build: false },
  { title: 'Thaw the radar', groups: 4, each: 5, build: true },
  { title: 'Switch on the rescue beam', groups: 5, each: 10, build: false },
]

export function options({ groups, each }: Task, random = Math.random) {
  const total = groups * each
  const add = groups + each
  const choices = [total, total + each, add === total ? total - each : add]
  for (let i = 2; i >= 1; i--) {
    const j = Math.floor(random() * (i + 1))
    ;[choices[i], choices[j]] = [choices[j], choices[i]]
  }
  return choices
}
export function practice(last: Task, repeat = false): Task {
  const other = [2, 5, 10].filter((x) => x !== last.each)
  const each = repeat ? last.each : other[Math.floor(Math.random() * 2)]
  const counts = [2, 3, 4, 5].filter((n) => n !== last.groups)
  return {
    title: 'Charge the ship',
    each,
    groups: counts[Math.floor(Math.random() * counts.length)],
    build: repeat ? last.build : !last.build,
  }
}

export const dialogue = [
  '',
  'Hey, pilot! I’m Pip, and this is Bit. We were taking three baby stars home when a comet… sneezed!',
  'Now they’re scattered across the sky! Take the controls. Let’s follow those golden sparks and bring the stars home!',
  'Steer into the sparks. Fly through blue rings for a turbo boost!',
  'Our engine needs light! See those pods? Two cells in each. I count by twos. Two, four. That’s four cells altogether!',
  'Your turn! How many cells altogether? Tap the pods to count along.',
  'How many pods do we need? Add one pod at a time until the cells match the target.',
  'It’s Sunny! Look at that little face. One star safe, two to go. Next stop, Ember Canyon!',
  'The canyon’s hot! These cooling pods take five cells each. Count by fives. Five, ten, fifteen!',
  'We found Peach! And… is that a tiny sneeze? Oh, it’s Bit! He’s picking up a signal from Frostfall.',
  'Brrr! Let’s warm up. Our heaters take ten cells each. Ten, twenty, thirty!',
  'There’s the last star, tucked inside the ice! Let’s power up the rescue beam.',
  'All three stars are home! Look, they’re making a paw print in the sky! Welcome to the crew, Captain.',
  'Let’s try it together. Tap a pod to see how many cells light up.',
  'Power on! Let’s fly!',
  'How many cells altogether?',
  'That’s it! The rescue beam is ready.',
  'We’ve got company! Follow that sparkle trail!',
  'All systems go!',
]
dialogue.push(
  'Pilot, the Moon Market opens tonight! Our cargo’s all mixed up, and the delivery bots have gone on a tea break. Let’s sort it out!',
  'The docks are clear! The stalls have their supplies. Wait… do you smell something delicious?',
  'Welcome to Comet Café! We’ve got hungry visitors from three planets. Let’s share out the snacks so everyone gets a bite.',
  'Every plate is full! Even Bit’s got a biscuit. Hang on… how does he eat?',
  'The Festival Express is waiting! Let’s get the passengers to the Moon Market in time for the fireworks.',
  'Look at those colours! Everyone made it. You lit up the whole sky, Captain!',
  'The old forest radio just woke up. They call it the Ghost Signal. But ghosts don’t leave sparkly footprints… do they?',
  'A message! Someone’s trying to reach us from the Echo Caves. Come on, detective!',
  'Hear that echo? Let’s follow the clues and find out who’s hiding in these caves.',
  'A tiny space dragon! You’re the one sending the signal! Let’s find your family, little buddy.',
  'Frostfall Station can send a message across the galaxy. Help our little dragon call home!',
  'They’re here! The whole dragon family! And that mysterious signal? It was a tiny voice asking for help.',
  'Tap the pieces in order. You can always take one back.',
  'Let’s look for a clue together.',
)
