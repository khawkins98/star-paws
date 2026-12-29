// Use final atlas variant positions (including the two transfer cards).
// Mark the noun to reread, the link between ideas or an observed change.
// Keep punctuation on each word, just as Passage.show_text does.
const clues = {
  // The radio trail
  54: [['footprint.'], ['footprint'], ['gold print'], ['heel']],
  55: [
    ['glisten', 'wet jewels.'],
    ['faint.', 'crouch and squint'],
    ['five neat toes,', 'one messy streak'],
    ['Left', 'right to a bush,'],
  ],
  // Sound-alikes need a meaning clue. Pure spelling, punctuation and
  // sentence building use their own hints without marks on the passage.
  58: [['his ear'], ['where we are.'], ['a spot', 'on the star.'], ['silent.', 'a tiny sneeze']],
  60: [
    ['Two bulbs glow.', '“Three lights'],
    ['One light blinks.', '“One arrow'],
    ['“The lamp'],
    ['little lights'],
  ],
  61: [['“E… C…”.'], ['“…ho …ves”.'], ['“Echo”', '“ves”.'], ['“cho”', '“Cav”']],
  63: [['blue star,”'], ['two bells.”'], ['water trickles', 'stairs.”'], ['bird', 'both eyes shut.”']],
  64: [
    ['turns sideways', 'squeeze through.'],
    ['A few drops', 'small wet patch'],
    ['slides forward', 'skating.'],
    ['barely brushes', 'snaps off.'],
  ],
  67: [
    ['“Today I see', 'Yesterday I saw'],
    ['a moth flies.', 'a moth flew.'],
    ['last night.', 'called out,'],
    ['yesterday’s noises.'],
  ],
  68: [
    ['horn honks.', 'A little paw'],
    ['Each time Pip shouts,'],
    ['torch shone', 'both paws.'],
    ['hum softly instead.', 'The caller'],
  ],
  69: [
    ['echo repeats', 'something new.'],
    ['old recording only says'],
    ['only when it is dark.'],
    ['echo any part', 'Pip asks,'],
  ],
  72: [['wings'], ['tails.”'], ['above', 'below'], ['triangles']],
  73: [
    ['opposite of kind,”', 'unsure'],
    ['opposite of fair.”', 'unfamiliar.”'],
    ['ink ran', 'unreadable.”'],
    ['unsteady.”', 'sway'],
  ],
  76: [
    ['“Phew.', 'was worried'],
    ['bounces', 'How about now?”'],
    ['“I miss', 'nobody to share'],
    ['all by myself!”', 'a shiny medal.'],
  ],
  78: [
    ['belongs to us.', 'three families.'],
    ['“we are”', '“They are'],
    ['where to land.', 'points'],
    ['Each family has a flag.'],
  ],
  79: [
    ['two hums', 'a pop,”'],
    ['a moon', 'followed by two dots.'],
    ['red star,”', 'the colour of the sea'],
    ['starts with the sun.', 'just after rain.”'],
  ],

  // The book at the bridge
  108: [['hangs from'], ['latch'], ['leaf'], ['cord.'], ['crown.'], ['lock'], ['carved'], ['bridge key.']],
  109: [
    ['beneath his paw', 'swings'],
    ['sleeping snake', 'ring.'],
    ['hidden', 'pushes them apart'],
    ['no longer flap.', 'hang'],
    ['tiny gap', 'one bright stripe'],
    ['from side to side,', 'a baby’s cradle.'],
    ['loose loop is gone.', 'guitar string.'],
  ],
  111: [
    ['look at it.'],
    ['juicy', 'fruit bowl.'],
    ['when it gets dark.'],
    ['a soft scarf.', 'the shivering book.'],
    ['pointing', 'beside him.'],
    ['“as well”.'],
    ['hardly lift'],
    ['a pencil.', 'your answer'],
  ],
  112: [
    ['can’t get out', 'unbutton'],
    ['is tied', 'untie'],
    ['stretch its wings.', 'unfold'],
    ['is wrapped', 'unwrap'],
    ['cover shut.', 'a key.'],
    ['caught on a hook.', 'unhook'],
  ],
  114: [
    ['Two birds sing.”', '“Three books'],
    ['“One bird sings.', '“One tiny book'],
    ['Two birds sing.”', '“Two bookmarks'],
    ['“One bird sings.', '“The leaf'],
    ['Two birds sing.”', '“Both wings'],
    ['“The book'],
    ['“The letters'],
  ],
  115: [
    ['tucked them'],
    ['They flapped'],
    ['spread it'],
    ['read it aloud.'],
    ['They flew', 'their nests.'],
    ['Bit calls', '“Pip and I'],
    ['them roll'],
  ],
  116: [
    ['Wet ink', 'boats tie up'],
    ['Bits of page', 'walk across'],
    ['below,', 'scraps of page'],
    ['dots of ink', 'underside'],
    ['front is clean.', 'round the back'],
    ['wet pages', 'between'],
  ],
  117: [
    ['Only striped boats', 'boats with hooks'],
    ['boats with fans', 'Only red boats'],
    ['Only round boats', 'boats with ropes'],
    ['Only green boats', 'boats with clips'],
    ['a low boat', 'a roof'],
    ['a slim boat', 'a long pole'],
  ],
  118: [
    ['net sank'],
    ['pages stayed dry'],
    ['could see the ink'],
    ['cloth blew away'],
    ['took off his boots'],
    ['big hole', 'bottom of the net,'],
    ['was tied', 'a loose end'],
  ],
  // Mark the time words even where the passage gives the last step first.
  119: [
    ['before', 'once'],
    ['First', 'before'],
    ['before', 'Only then'],
    ['after you', 'after loading.'],
    ['before', 'when'],
    ['after scooping', 'Before you scoop,'],
    ['after', 'before'],
  ],
  121: [
    ['“Yesterday Bit', '“hold”.'],
    ['“Yesterday Pip', '“find”.'],
    ['“Yesterday the book', '“fly”.'],
    ['“Yesterday a page', '“fall”.'],
    ['“Yesterday a crab', '“take”.'],
    ['“Yesterday Pip', '“write”.'],
    ['Last night’s log', 'corner off'],
    ['A sketch', '“Yesterday I'],
  ],

  // Witness accounts and Wick’s log
  123: [
    ['a red boat', '“That red boat'],
    ['at six.”', '“At six,'],
    ['a keeper with', '“A keeper in'],
    ['heard a bell', '“A bell'],
    ['saw silver wings', '“Those silver wings'],
    ['“A pair of books', '“Two books'],
    ['go out', 'go dark'],
  ],
  124: [
    ['in wet ink.', 'feather landed'],
    ['At dusk', 'rang twice'],
    ['silver boat', 'a torn wing.'],
    ['blink twice.', 'splash'],
    ['by the boat.', 'A mouse finds it'],
    ['a bang', 'flew'],
  ],
  126: [
    ['Wick has metal feet', 'leaf on top.'],
    ['Wick has metal feet', 'leaf on top.'],
    ['Wick has metal feet', 'leaf on top.'],
    ['Wick has metal feet', 'leaf on top.'],
    ['find a leaf', 'metal feet.'],
    ['“A leaf grows', 'the copper bell.”'],
  ],
  129: [
    ['barely see', 'in front of his nose.”'],
    ['shade his eyes', 'both paws.”'],
    ['only a faint dot'],
    ['bright, then dim,', 'bright again.”'],
    ['like a magnet.', 'flew towards it.”'],
    ['north,', 'south,'],
    ['wings beat fast,', 'same spot above'],
  ],
  130: [
    ['each new lamp', 'changed course.'],
    ['all but one lamp,', 'same way.'],
    ['moths hide.', 'brought them out'],
    ['its own light.', 'round in circles.'],
    ['moved a lamp', 'sideways too.'],
    ['A second lamp', 'half the flock'],
  ],
  131: [
    ['The moths', 'stopped turning'],
    ['The moths', 'straight'],
    ['three times', 'the same rock.'],
    ['Each time', 'the moths'],
    ['baby moths', 'for a long time.'],
    ['The moths', 'until it moved again.'],
  ],
  132: [
    ['Wick’s log', 'It worked.'],
    ['Wick wrote,', '“No wind tonight.'],
    ['“Full tanks.', 'I pulled'],
    ['“Power steady.', 'I used'],
    ['sliding a cover', 'still shines'],
    ['“At dusk,', 'checking the time'],
  ],
  133: [
    ['a different way.', 'by their door,”'],
    ['away from their nest.', 'their parents’ glow.”'],
    ['were tired', 'chasing every lamp.'],
    ['“Only the home lamp', 'they can follow.”'],
    ['kept missing', 'above their door.'],
    ['flew apart.', 'calling for one another.'],
  ],

  // Building the lantern and guiding the last moths home
  135: [
    ['flat bench', 'out of the wind.”'],
    ['dry shelf', 'in the shade.”'],
    ['wide table', 'near the door.”'],
    ['low stand', 'away from sparks.”'],
    ['level floor', 'without cracks.”'],
    ['cool and full', 'cool and bare.'],
    ['on stone,', 'under cover.'],
  ],
  138: [
    ['hold', 'firmly in place.'],
    ['rub', 'until it shines.'],
    ['fasten', 'together.'],
    ['less bright.'],
    ['turn', 'round on its centre.'],
    ['curve into an arch', 'in one piece.'],
    ['tip a jug', 'sunshine flows'],
  ],
  142: [
    ['before', 'only once'],
    ['after the test.', 'after Bit'],
    ['after', 'only when'],
    ['before', 'after'],
    ['only after', 'before'],
    ['bell tells Pip', 'as soon as'],
  ],
  144: [
    ['after the arch,'],
    ['first two', 'very next'],
    ['Leave the valley', 'between'],
    ['until the ice ends.', 'Then'],
    ['blue sign', 'only after'],
    ['snowman.'],
    ['the first mirror.', 'On the way down,'],
  ],
  148: [
    ['with his eyes.'],
    ['went left.', 'the other way.'],
    ['a single beam'],
    ['a fresh panel.'],
    ['get past', 'the gap.”'],
    ['a small opening'],
    ['plays his drums.', 'and quiet'],
  ],
  150: [
    ['after'],
    ['before'],
    ['as the lamp', 'at once.”'],
    ['“Before the blue one,'],
    ['before the snow', '“As soon as'],
    ['after the flag', 'before the flag'],
  ],
  153: [['Flick carries'], ['Flick waits'], ['a torch.'], ['hovers above'], ['dashes across'], ['cosy']],
  157: [
    ['inside too.', 'outside the gate.'],
    ['paused on the far hill.', 'passed through'],
    ['in their beds.', 'still coming'],
    ['came in.', 'waited outside'],
    ['go in', 'turn back'],
    ['inside except'],
  ],
  160: [
    ['all moths inside.', 'gate clear.'],
    ['every moth home.', 'lamp off.'],
    ['last moth in.', 'Flick back.'],
    ['nests full.', 'path empty.'],
    ['every moth', 'lower the ropes.'],
    ['must have a tick.', 'must stop ringing.'],
  ],
}

export function evidence(id, seed, q) {
  if (!Number.isInteger(id) || !Number.isInteger(seed)) return []
  const spans = clues[id]?.[seed] ?? []
  for (const span of spans) {
    const start = q.text.indexOf(span)
    if (start < 0 || q.text.lastIndexOf(span) !== start) {
      throw new Error(`Check the evidence for station ${id}, variant ${seed}: ${span}`)
    }
  }
  return [...spans]
}
