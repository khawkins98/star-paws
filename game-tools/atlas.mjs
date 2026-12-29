import { outcomes } from './debrief.mjs'
import { chapter } from '../src/data/voyage/index.ts'
import { dialogue } from '../src/data/missions.ts'
export const settings = [
  [
    'Star Rescue',
    'Count in equal groups',
    'Rescue three baby stars after a comet sneezes.',
    'Star Captain',
    'eef187',
    'intro',
  ],
  [
    'Moon Market',
    'Maths in real life',
    'Get the crew and cargo to the sky show.',
    'Festival Hero',
    'ffb977',
    'market',
  ],
  [
    'The Ghost Signal',
    'Words and clues',
    'Who keeps calling the forest radio?',
    'Star Detective',
    'a2f6d2',
    'signal',
  ],
  [
    'Clockwork Sea',
    'Maths at sea',
    'Follow a glint of silver across the waves.',
    'Tide Tamer',
    '69ebff',
    'wharf',
  ],
  [
    'The Living Library',
    'Reading and writing',
    'Catch a flying book and find out why the sky went dark.',
    'Page Keeper',
    'e1b4ff',
    'canopy',
  ],
  [
    'Last Lantern',
    'Maths and English',
    'Guide a flock of tiny moths through the Aurora Gate.',
    'Light Keeper',
    'ffdc95',
    'aurora',
  ],
]
const locations = [
  ['Skygrove', 'Ember Canyon', 'Frostfall'],
  ['Cargo Docks', 'Comet Café', 'Festival Express'],
  ['Forest Radio', 'Echo Caves', 'Frostfall Station'],
  ['Tidepool Wharf', 'Gear Reef', 'Storm Spire'],
  ['Canopy Bridge', 'Ink River', 'Starlight Archive'],
  ['Sunforge', 'Mirror Vale', 'Aurora Gate'],
]
const focus = [
  ['Pairs', 'Groups of 5', 'Groups of 10'],
  ['Hundreds, tens and ones', 'Sharing and fractions', 'Time, money and length'],
  ['Words and sentences', 'Meaning and evidence', 'Grammar and spelling'],
  ['Pairs, threes and sharing', 'Fours, eights and fractions', 'Length, time and totals'],
  ['Instructions and clues', 'Causes and evidence', 'Feelings and dialogue'],
  ['Parts and quantities', 'Directions and timing', 'Checks and messages'],
]
const art = [
  [
    ['intro', 'zone0'],
    ['zone1', 'zone1'],
    ['zone2', 'end'],
  ],
  [
    ['docks', 'docks'],
    ['market', 'market'],
    ['express', 'festival'],
  ],
  [
    ['signal', 'signal'],
    ['caves', 'flick'],
    ['zone2', 'family'],
  ],
  [
    ['wharf', 'wharf'],
    ['reef', 'reef'],
    ['spire', 'spire'],
  ],
  [
    ['canopy', 'canopy'],
    ['ink', 'ink'],
    ['archive', 'archive'],
  ],
  [
    ['forge', 'forge'],
    ['mirror', 'mirror'],
    ['aurora', 'goodnight'],
  ],
]
const routes = [
  [
    ['First flight', 'Follow the beeps', 'A star in a tree'],
    ['A hot landing', 'Riding the lift', 'Out of the canyon'],
    ['A frozen lake', 'A trail in the ice', 'The last star'],
  ],
  [
    ['Lost labels', 'The cargo ramp', 'One last crate'],
    ['The lunch rush', 'Hot trays', 'One for Bit'],
    ['Catch the train', 'Tickets, please!', 'The sky show'],
  ],
  [
    ['The golden print', 'Who’s calling?', 'A broken message'],
    ['Into the dark', 'Bit’s logbook', 'A tiny voice'],
    ['Call for help', 'Reply from space', 'Home at last'],
  ],
]
const goals = [
  [
    [
      'Light the first bridge and bring the launch pads online.',
      'Wake up the radar to find the first baby star.',
      'Build a beam to lift Sunny out of the treetops.',
    ],
    [
      'Keep our ship cool in the heat of Ember Canyon.',
      'Give the lift enough power to carry our rescue kit.',
      'Light a path so Peach can see us coming.',
    ],
    [
      'Melt the ice blocking our way into Frostfall.',
      'Restore the scanner to pick up a very faint signal.',
      'Help Mint join the others, then take them all home.',
    ],
  ],
  [
    [
      'Match each package to the right cargo bay.',
      'Combine the deliveries and load the trolleys.',
      'Pack the supplies the market is still waiting for.',
    ],
    [
      'Help the hungry visitors get an equal share.',
      'Count the trays and share the treats.',
      'Finish serving the guests. Save something for Bit!',
    ],
    [
      'Find our departure and arrival times.',
      'Make banners and give the passengers their change.',
      'Check the last tickets and start the fireworks.',
    ],
  ],
  [
    [
      'Find out where the strange footprints lead.',
      'Send a question that will wake the old radio.',
      'Rebuild the broken call and find our next stop.',
    ],
    [
      'Use the clues to choose a tunnel.',
      'Work out why our mysterious caller is hiding.',
      'Help the shy caller come out of the shadows.',
    ],
    [
      'Send a message to help Flick find the other dragons.',
      'Help Flick understand the replies.',
      'Choose the right family and guide them in to land.',
    ],
  ],
]
const lines = [
  [
    [1, 7],
    [8, 9],
    [10, 12],
  ],
  [
    [19, 20],
    [21, 22],
    [23, 24],
  ],
  [
    [25, 26],
    [27, 28],
    [29, 30],
  ],
]
export function atlas() {
  return settings.map(([title, topic, hook, badge, tint, cover], e) => ({
    title,
    topic,
    hook,
    badge,
    tint,
    cover,
    zones: locations[e].map((name, z) => {
      const story =
        e >= 3
          ? chapter(e, z)
          : {
              legs: routes[e][z],
              goals: goals[e][z],
              open: dialogue[lines[e][z][0]],
              close: dialogue[lines[e][z][1]],
            }
      const voices =
        e >= 3 ? [33 + 6 * (e - 3) + 2 * z, 34 + 6 * (e - 3) + 2 * z] : e === 1 ? [0, 0] : lines[e][z]
      if (e === 0 && z > 0)
        story.open =
          z === 1
            ? 'Peach is hiding in Ember Canyon! It’s hot here. Count by fives to keep us cool.'
            : 'Our last star is in Frostfall. Let’s count by tens to get the heaters going.'
      if (e === 0 && z > 0) voices[0] = 0
      return { ...story, outcomes: outcomes[e * 3 + z], name, topic: focus[e][z], voices, art: art[e][z] }
    }),
  }))
}
