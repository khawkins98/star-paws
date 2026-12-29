# Moon Market · learning brief

Lucian has just turned nine. Familiar routines include counting, equal groups, and the 2, 5 and 10 tables. Treat recall, reading stamina and confidence as variable. The aim is to make good decisions with numbers in a story, moving from a single visible change to two linked actions. Play is untimed. Help, reading a problem again and a second attempt carry no penalty.

## Story contract

The crew is setting up a Moon Market festival. Supplies have to reach the right dock, every visitor needs a share of the café treats, and the express has to arrive in time for the sky show. The captain's choices determine the labels, quantities, payments and times that make the trip work. The last choice triggers the promised display. The immediate feed of short missions lets a learner stop at a natural boundary.

## Teaching contract

Read the question first. Name the unit of the answer. Follow what changes, doing one job at a time. If quantities combine, add. If something leaves, take it away. If the same amount repeats, count in equal groups. If sharing equally, use the number of shares. Check the answer against the original load, number of guests, price or clock. An adult can ask “What did you work out first?” once a job is done.

Provide gentle hints with an actionable example or first step. Include the check after success. Vary both quantities and button order on later trips. Replaying a task should let the child use the same strategy with fresh numbers. Evidence of progress is a child explaining what changed and checking a choice, including after help. A quick correct guess alone tells us little.

## Checks before production

- **Learning design.** Use explicit units. Begin each location with a comfortable job. Practise parts before mixing them. No ambiguous unequal shares, negative stock or unexplained conversions.
- **Pedagogy.** Keep rates and amounts distinct. Common errors include adding factors, mistaking the intermediate total for the result, counting time in hundreds, and confusing a cost with change. Use plausible distractors and model a repair.
- **Story.** Every choice affects a delivery or the show. End with a resolved festival, not a score.
- **Art.** Location art establishes a place. Keep all quantities in the game data, independent of decorative objects in the scene.
- **Simulated careful builder.** A compact prompt and a first step nearby are useful when recall fails. Keep “each” and “altogether” explicit.
- **Simulated fast detective.** Change the answer position and include halfway results to challenge guessing. Give the check an in-world payoff.
- **Decision.** Prioritise legibility and a useful strategy over extra plot. Let the same recipe support immediate repair and later practice. These design predictions have not been tested with Lucian.

## Mission spine

Three jobs after each flight. Quantities in one job are local to that shipment. The player chooses one action or puts three instructions in order. Only the marked equal groups, portion diagrams and clocks convey quantities visually.

| Flight | What the captain changes | How a learner can work and check |
| --- | --- | --- |
| 1 | Find the delivery bay, add a bundle, route a trolley up the ramp | Build hundreds, tens and ones. Compare the first differing digits. |
| 2 | Pool supplies, dispatch a batch, merge another shipment | Work in tens then ones. Bridge to the next ten. |
| 3 | Fill a gap, update stock after two moves, pack the last order | Count up to a target. Keep the halfway total and reverse the final move to check. |
| 4 | Plate pairs, prioritise stalls, share among tables | See equal groups. Skip count by 2, 5 and 10. Check shares with a product. |
| 5 | Fill triples and fours, split a batch | Count rows of three. Double pairs to make fours. Rebuild the total to check a share. |
| 6 | Halve a batch, take a quarter, account for a whole order after serving | Use equal sections. Halve twice. Count all the trays before taking out a share. |
| 7 | Read a station clock, order departures, set an arrival alarm | Match long hand to minutes. Compare hours first. Split a journey at the hour. |
| 8 | Cut lengths, order banners, give ticket change | Convert to one unit before comparing or taking away. Check the two parts make the whole. |
| 9 | Pay for a group, work out a journey, start the fireworks | Carry the first result into the second step. Count forward and check arrival against the launch time. |

### Continuity

The delivery bots have gone on a tea break, leaving Pip, Bit and the captain a mixed-up load. Once the stalls have supplies the smell of food leads to Comet Café. The crew serves hungry visitors from three planets and even saves Bit a biscuit. The Festival Express carries everyone to the Moon Market. The final choice starts the fireworks once the last passengers are in place. The illustrated ending shows the fireworks with a caption from Pip.

### Check plan

Generate the complete first trip and sample repeated seeds. Derive an independent answer key from the numbers on the labels, including time arithmetic in minutes, and verify units, choice uniqueness, countable diagrams and copy length. Keep the method steady between two trips while changing the story detail and values. No score threshold or speed limit. Separate screen and audio checks happen in the full game.

## For the grown-up

On the first trip, try “Let’s picture the job. Are things coming in, going out or being put into equal groups?” If reading gets in the way, read the prompt aloud and leave the decision to Lucian. For a quantity he cannot recall, go back to groups or sketch two jumps. A useful model is “We start with 36 flags. Another 8 arrive. I jump 4 to reach 40 and 4 more to reach 44. Taking the 8 back off gets me 36.”

Watch whether he can name the unit, use both clues and explain what his intermediate result means. A first choice might be a guess. A correction after counting can show understanding. Try a fresh job later and note whether he chose a method, used a hint or needed someone to model the first move. Save reflection for after the fireworks.

### First trip answer key

Jobs run from left to right after each flight. An arrow marks a sequence of taps. Later trips use different quantities. Each puzzle supplies its own check when solved.

| Flight | First job | Second job | Third job |
| --- | --- | --- | --- |
| Docks 1 | Bay 236 | 224 | 226 → 262 → 302 |
| Docks 2 | 245 | 246 | 252 |
| Docks 3 | 15 more | 143 left | 94 more |
| Café 1 | 6 | 3 × 5 → 8 × 2 → 3 × 10 | 2 per table |
| Café 2 | 6 | 12 | 3 each |
| Café 3 | 4 | 3 | 10 left |
| Express 1 | 3:45 | 5:35 → 6:00 → 6:25 | 7:05 |
| Express 2 | 75 cm | 1 m → 106 cm → 116 cm | 69p |
| Express 3 | 25p | 29 min | 8:10 |

Run `node --test tests/maths.test.mjs` to check the first trip and 840 consecutive seeds. The checks use the visible problem quantities, distinct answers, diagram values and changes from one seed to the next. Seeds can return to earlier problems over time. The checks do not establish that a child has learned the material.
