export type Chapter = {
  open: string
  close: string
  legs: string[]
  goals: string[]
}

// Pip's transmissions bracket each island. A goal rides with each flight,
// so the captain knows why the next three jobs matter before touching down.
const chapters: Chapter[][] = [
  [
    {
      open: 'Captain, Flick always counts the stars in that paw print before bed. Wait. Where did the stars go? Let’s wake the tide machines and find out!',
      close:
        'The sea is ticking again! Bit, get off that wheel! Oh, he’s spotted something shiny out on Gear Reef.',
      legs: ['A sinking jetty', 'Up on the ropes', 'The shell channel'],
      goals: [
        'Fit the floats so we can land beside the tide machines.',
        'Fix the rope lift. Our toolbox is still bobbing about down there!',
        'Help the shell boats clear a path to the reef.',
      ],
    },
    {
      open: 'There! A flash of silver between the coral and the cogs. Can we turn that enormous wheel and get a closer look?',
      close:
        'It’s a scrap of silver paper! See those little folds? Something made of paper just sailed towards Storm Spire.',
      legs: ['The great wheel', 'A bubble bath', 'Silver in the gears'],
      goals: [
        'Build the big wheel from small working parts.',
        'Open the water valve so the crew can see through the bubbles.',
        'Set the gears to lift that shiny scrap clear of the coral.',
      ],
    },
    {
      open: 'Storm Spire! A lighthouse that runs on seawater. Let’s get a beam across those waves before our mystery sails away.',
      close:
        'A silver paper boat! And a leaf stamped on the sail. I know that seal, Captain. Someone at the Living Library sent this!',
      legs: ['A line to the top', 'Sweep the waves', 'Catch the boat'],
      goals: [
        'Rig a line to the top of the lighthouse.',
        'Set the lighthouse clock so we can search between the waves.',
        'Ready the landing net. There’s a tiny sail out there!',
      ],
    },
  ],
  [
    {
      open: 'Captain, the silver boat led us to a library in the treetops. The books have wings! Maybe one of them knows why our stars went out.',
      close:
        'Those flapping books were trying to warn us. Their pages fell into the Ink River! Bit, bring the biggest net we’ve got.',
      legs: ['The leafy drawbridge', 'A book in a tree', 'The missing pages'],
      goals: [
        'Read the signs and lower the drawbridge.',
        'Help a nervous little book fly down from the tallest branch.',
        'Find out where its pages went.',
      ],
    },
    {
      open: 'Look at all that purple ink! If we rescue those pages, we can piece together what happened on the night the sky went dark.',
      close:
        'The pages all mention Wick, the keeper of the lanterns. And now the doors of the Starlight Archive are opening. Hello? Wick?',
      legs: ['Cast the net', 'The soggy logbook', 'Two witnesses'],
      goals: [
        'Follow the river signs to catch the pages without getting soaked.',
        'Dry the logbook and mend the words that washed away.',
        'Check both stories before we ask to see the keeper.',
      ],
    },
    {
      open: 'The whole sky fits inside this room! Someone’s curled up under the star map. I can see a copper foot and a little leaf poking out.',
      close:
        'Wick wanted the baby moon moths to see their way home! With all those lights, they kept getting lost. Let’s build them one gentle lantern.',
      legs: ['Under the map', 'A trail of wings', 'The keeper’s secret'],
      goals: [
        'Find the keeper and ask what happened to the lights.',
        'Check the pictures and the keeper’s notes for clues.',
        'Work out why the lights went out and how to help.',
      ],
    },
  ],
  [
    {
      open: 'Captain, the moon moths need one soft light to follow home. Wick has a plan. We’re building a lantern in the heart of a tiny sun!',
      close:
        'We did it! A little drop of sunshine in a jar. Now, how do we get that glow round a mountain? Bit, are those mirrors?',
      legs: ['A cradle for light', 'Wick’s workshop', 'A drop of sunshine'],
      goals: [
        'Choose a safe place for the lamp and build its base.',
        'Fit the frame and share the fuel between its burners.',
        'Turn a bright flare into a gentle glow for the moths.',
      ],
    },
    {
      open: 'Mirror Vale! A hundred copies of my tail and every single one needs a brush. Let’s bounce our light round the mountain to the Aurora Gate.',
      close:
        'Look, our beam made it all the way to the gate! Flick’s family can see it too. They’re coming to help!',
      legs: ['Signs in the snow', 'Round the bend', 'A flash in the mist'],
      goals: [
        'Find the path and rig the first mirror.',
        'Aim one beam round the bend without splitting it.',
        'Check when to turn the last mirror through the mist.',
      ],
    },
    {
      open: 'I can hear tiny wings, Captain! Let’s guide every last moth through the Aurora Gate. Then Wick can turn the sky back on.',
      close:
        'Every wing is home! The moths are tracing that paw print in the stars. Flick’s counting again. One, two… Fast asleep. Goodnight, Captain Lucian.',
      legs: ['The welcome party', 'One last flutter', 'Goodnight, Captain'],
      goals: [
        'Help Flick and the dragons make a path of soft light.',
        'Check both flocks. Is anyone still outside the gate?',
        'Guide the last arrivals inside and send Wick the all-clear.',
      ],
    },
  ],
]

export function chapter(episode: number, zone: number): Chapter {
  const part = chapters[episode - 3]?.[zone]
  if (!Number.isInteger(episode) || !Number.isInteger(zone) || !part) throw new RangeError('Unknown island')
  return { ...part, legs: [...part.legs], goals: [...part.goals] }
}
