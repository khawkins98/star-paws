import { build, choose } from './cards.mjs'

export const lantern = {
  // Sunforge • choose a site, give an order and set up a light test
  135: [
    choose(
      'Pip checks three benches. By the sink, cool and full of tools. By the fan, cool and bare. By the door, hot and bare.',
      'We need a cool, empty bench. Which fits?',
      ['The bench by the fan', 'The bench by the sink', 'The bench by the door'],
      'Check the heat first. Then look for a word meaning there is nothing on the bench.',
      'Two benches are cool. Of those, only the one by the fan is bare. Pip brings the base over.',
    ),
    choose(
      'Build on stone, under cover. Rain falls on the stone steps. A roof keeps a stone slab and a wooden box dry.',
      'Where will both parts of the plan work?',
      ['The stone slab', 'The stone steps', 'The wooden box'],
      'Find the two things under the roof. Which one is made of the right material?',
      'The slab is stone and the roof keeps it dry. Wick draws a circle there for the lamp.',
    ),
  ],
  137: [
    build(
      'A red light means the base is still hot. Pip can move it once the light changes to green.',
      'Start with an action. Tell Pip what to wait for.',
      ['Wait', 'for', 'the', 'green', 'light.'],
      'Put “for” after the action. Name the signal, with its colour just before the thing it describes.',
      '“Wait for” tells Pip to pause. The green light will say when to move. Pip sits on his paws.',
    ),
    build(
      'The first side of the base needs time to dry. Bit can turn it over once the crew have eaten lunch.',
      'Tell Bit when to turn it. Start with the action.',
      ['Turn', 'it', 'after', 'lunch.'],
      '“It” stands for the base. Keep that next to the action. Use the meal to say when.',
      '“After lunch” puts the turn later than the meal. Bit sets an alarm shaped like a sandwich.',
    ),
  ],
  138: [
    choose(
      'The wire for the lamp handle is straight. Wick needs it to curve into an arch and stay in one piece.',
      'Which action should Bit give the machine?',
      ['Bend', 'Cut', 'Flatten'],
      'Picture the shape before and after. Which action could make a curve without breaking the wire?',
      'Bending makes a curve. Cutting would split the wire. The handle fits neatly over the frame.',
    ),
    choose(
      'The fuel is liquid sunshine. The machine needs to tip a jug so the sunshine flows into the lamp.',
      'Which verb describes that job exactly?',
      ['Pour', 'Stir', 'Scoop'],
      'Watch the jug in your mind. The liquid flows over the lip and into the lamp.',
      'To pour is to let liquid flow out by tipping the jug. A stream of sunshine fills the lamp.',
    ),
  ],
  142: [
    build(
      'Wick can read the dial only after the jar lights up. Shut the blinds before lighting the jar.',
      'Run the test in order, from first to last.',
      ['Shut blinds', 'Light jar', 'Read dial'],
      'Find the job in both sentences. What must come before it? What has to wait until afterwards?',
      'Blinds first, then light the jar. Now the dial can give a reading. Its needle points to “gentle”.',
    ),
    build(
      'The bell tells Pip to check the glow. Ring it as soon as the shade is in place.',
      'Choose the three jobs in the order they happen.',
      ['Fit shade', 'Ring bell', 'Check glow'],
      'What has to be in place before the bell rings? What does the sound tell Pip to do?',
      'The shade goes on before the bell rings. Pip checks after the bell. The light is soft enough.',
    ),
  ],

  // Mirror Vale • the trail up the mountain and a message in the mist
  144: [
    choose(
      'The sign says, “Pass the snowman. Cross the stream on a little bridge. Then climb the steps to the mirror.”',
      'We have just passed the snowman. What comes next?',
      ['Cross the stream', 'Climb the steps', 'Pass the snowman'],
      'Mark the job we have finished. Read just the next sentence for our new job.',
      'The stream comes between the snowman and the steps. A mirror glints across the water.',
    ),
    choose(
      'Slide past the hut on the way up. Touch the first mirror. On the way down, stop at the hut to collect a rope.',
      'We just touched the mirror. What is our next job?',
      ['Stop at the hut', 'Slide past the hut', 'Touch the mirror'],
      'We visit the hut twice. Read the part about the return trip.',
      'We stop on the way down. Pip picks up the rope and Bit ties the mirror in place.',
    ),
  ],
  148: [
    choose(
      'The beam can pass through a small opening in the rock. Bit writes, “Aim for the ___ in the rock.”',
      'Which spelling means an opening?',
      ['hole', 'whole', 'hold'],
      'One spelling means complete, as in a full cake. The rock has a gap, so we need the other meaning.',
      'A hole is an opening. “Whole” means complete. One beam shines through the hole.',
    ),
    choose(
      'The mirror shakes when Pip plays his drums. Wick asks, “Can we have some ___ and quiet while I aim?”',
      'Which word means calm here?',
      ['peace', 'piece', 'peas'],
      'A slice is one part of something. Wick wants the noise to stop. Which spelling goes with quiet?',
      '“Peace” means calm. A piece is one part. Pip swaps his sticks for feathers and the mirror holds still.',
    ),
  ],
  150: [
    choose(
      'Pip says, “The mirror turned before the snow fell.” Wick adds, “As soon as the snow fell, the beam flashed.”',
      'Which event happened first?',
      ['The mirror turned', 'The snow fell', 'The beam flashed'],
      'Find the snow in both reports. One other event happened before it. What does Pip say?',
      'The mirror turned before the snow. The beam flashed as the snow fell. Bit marks the first turn.',
    ),
    choose(
      '“Bit waved after the flag went up,” says Pip. “The mirror flashed before the flag went up,” says Wick.',
      'Which event was in the middle?',
      ['The flag went up', 'Bit waved', 'The mirror flashed'],
      'Find the event both mention. Put one action before it and the other after it.',
      'Flash first, flag next, wave last. The flag links the two reports. Wick copies the timing.',
    ),
  ],

  // Aurora Gate • a welcome, a roll call and the last signal
  153: [
    choose(
      'Flick curls up by the path. Pip dashes across it with a flag. Bit strolls along behind him.',
      'Who runs quickly to the other side?',
      ['Pip', 'Flick', 'Bit'],
      'Picture each action. Which word means to run in a hurry? A stroll is a slow walk.',
      '“Dashes” means runs quickly. Pip reaches the other side and waves the dragons over.',
    ),
    choose(
      'A dragon brings a damp scarf, a silky sheet and a cosy blanket. Flick wants to tuck the baby moths in.',
      'Which item is described as warm and snug?',
      ['A blanket', 'A scarf', 'A sheet'],
      'Find the describing word for each object. Which word would you use for a warm, comfy bed?',
      '“Cosy” means warm and snug. The blanket makes a soft landing place for little wings.',
    ),
  ],
  155: [
    build(
      'Flick leads the dragons in a line with flags. The baby moths watch from the path. Invite them to take part.',
      'Welcome the moths to the parade.',
      ['Join', 'our', 'little', 'parade.'],
      'Start with the action for taking part. Say whose parade it is. Keep the size with “parade”.',
      '“Join” invites the moths in. “Our” includes the crew. Tiny wings line up behind Flick.',
    ),
    build(
      'A shy moth has paused near the path. Pip points the way with his tail and offers a gentle invitation.',
      'Start politely. Invite the moth to come towards Pip.',
      ['Please', 'come', 'this', 'way.'],
      'Use the polite word first, then the action. Put the pointing word just before “way”.',
      '“Please come” is a kind invitation. “This way” shows the path. The moth follows Pip’s tail.',
    ),
  ],
  157: [
    choose(
      'The scouts and the twins reach the gate. The scouts go in with the guide. The twins turn back to fetch a hat.',
      'Who is still outside?',
      ['The twins', 'The scouts', 'The guide'],
      'Arriving at a gate and going through it are different. Mark who went in. Who turned back?',
      'The scouts and guide are in. The twins still need a guide back. Pip holds up their hat.',
    ),
    choose(
      'All the moths in the band are inside except the drummer. The singer and the dancer wave from the window.',
      'Which band member still needs to come through the gate?',
      ['The drummer', 'The singer', 'The dancer'],
      '“Except” leaves someone out of the group. Which name comes straight after that word?',
      'The drummer is the exception. Flick gives a soft tap on the gate and hears two taps back.',
    ),
  ],
  160: [
    choose(
      'Wick must wait for every moth to come in and for the guides to lower the ropes. Bit checks the final reports.',
      'Which report clears Wick to light the sky?',
      ['All in, ropes down', 'All in, ropes up', 'One out, ropes down'],
      'Find the reports with every moth home. Then check what lowering the ropes would look like.',
      '“All in” accounts for every moth. “Ropes down” means the guides have lowered them. Wick is ready.',
    ),
    choose(
      'Every space on the roll call must have a tick. The bell must stop ringing. Wick needs both checks before the stars can shine.',
      'Which message gives the all-clear?',
      ['No gaps, bell silent', 'One gap, bell silent', 'No gaps, bell ringing'],
      'A missing tick would leave a gap. Now check which reports say the bell has stopped.',
      'No gaps means every space is ticked. Silent means the bell has stopped. Flick gives Wick a nod.',
    ),
  ],
  161: [
    build(
      'The last little wings are folded. Wick’s switch can make the whole sky glow. Give the order, Captain Lucian!',
      'Give Wick the command to make the sky shine.',
      ['Set', 'the', 'sky', 'aglow!'],
      'Start with the action. Say what will change. Finish with the word for shining.',
      '“Set the sky aglow” means make it shine. A paw print sparkles overhead. Flick starts to count the stars.',
    ),
    build(
      'All the moths are inside. Behind Wick’s curtain the stars are asleep. It is time to let them out.',
      'Order Wick to let the stars shine again.',
      ['Release', 'our', 'sleeping', 'stars!'],
      'Start with the word for letting something out. Keep “sleeping” with the things that are asleep.',
      '“Release” means let out. Our stars burst into a paw print. Pip whispers, “Goodnight, Captain.”',
    ),
  ],
}
