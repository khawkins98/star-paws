# Try with Pip

For the current activities, see [the illustrated teaching guide](../../../docs/visual-learning.md) and [homophone guidance](../../../docs/teaching-english.md). Quick play can open the model first. The ordinary station can also offer one during a puzzle.

Lucian can count, but a missed tap, a clock crossing the hour or a second operation may make it hard to keep going. Let him rebuild the current job with Pip, see one thing change at a time and decide when to try the question again. The aim is to explain what each number means. A correct tap alone tells us little about understanding.

## Teaching brief

The station opens with the original story and a choice. On supported maths jobs Lucian can try a solution, open a model or request a text hint. A missed choice keeps the model available beside a first clue. Pip shows the same quantities the crew needs. The child can make and undo moves, discuss an intermediate result and return to the original choices at any time. The station still asks for the decision, explains the check and plays the story consequence. A new example in Quick play lets the learner try the approach again with different numbers.

| Job | Likely mix-up | What to try | What a grown-up can ask |
| --- | --- | --- | --- |
| Route the market stock | Treating a bundle like one item, losing a carried ten | Build hundreds, tens and ones. Trade a full tray, then finish the delivery. | What stayed the same in that swap? |
| Read a clock | Choosing the nearer hour when the short hand has almost reached it | Start on the hour. Advance a second clock to match, then watch the short hand reach the next hour. | At 3:45, how far does the short hand still have to go to reach 4? |
| Run the express or turn the lamp | Counting time in hundreds or stopping after the ride | Move both hands five minutes at a time. Stop at the hour or the next leg. | Which part of the trip is left? |
| Return the ticket change | Giving back the ticket price | Add coins to the price until the sum reaches a pound. | Can two different purses give back the same amount? |
| Fit the last piece | Giving the target instead of the gap | Join known pieces, then jump on from that mark. | Which jumps make the missing piece? |
| Supply the crew | Adding the factors, counting an extra per group, confusing group size with number of groups | Fill equal trays or deal one to every tray. Keep loose parts separate. | What does one tray stand for? What changes just once? |
| Read a valve or shade | Counting bright panels when the question asks about dark ones, counting only new lights in the half | Tap each equal part to find the whole. Mark just the requested parts, or turn the lights on and off until half are lit. Choose Compare to line up both sets. | Why do both rows count for the bottom number? How can you tell the two sets are equal? |

## Design review before building

* **Learning design.** Use the question numbers and units. Keep the halfway result visible when a second move is still needed. Check each final calculation against every printed choice key.
* **Pedagogy.** Manipulation can turn into repeated tapping. Show what a tap does in a drawing and a running calculation. Allow the learner to finish the reasoning away from Pip.
* **Story.** The player remains captain. Keep the original question visible, and let only the station change the story.
* **Art.** Reuse the workshop’s clock, coins and blocks to make recognition easier. Match the size and colour of an item throughout a task. Keep decorative art out of counted groups.
* **Careful builder prediction.** Undo, familiar controls and a way to leave mid-task may make a second try easier. Preserve working on return.
* **Fast detective prediction.** A direct route to a finished diagram could encourage copying. Begin with the known quantities, show the model only by choice and keep a fresh example available later.

The priorities are a voluntary, reversible step with a visible effect and a clear route back to the puzzle. A child who already sees a solution can leave immediately. These are design predictions, with no observations of Lucian.

## What changed during review

A simulated teacher wanted to start by modelling a payment. The button now appears from the start. Only opening it records a guided attempt. A simulated clock reader could count the minutes but chose 4:45 when the short hand was close to four. The two clocks keep 3:45 and 4:00 in view together. The strip marks five minutes per step and the final quarter hour is visible. The question stays open throughout.

The fraction guide uses the same four, six or eight equal windows as the question. On the half-valve job, Bit has already lit one section. Turning on too many is safe. The live fraction shows how much is lit now and the two counts show which group is bigger. Every swipe, including lighting several sections together, can be undone in one move. On the shade job the dark panels are the parts that matter. Try asking Lucian to predict what would change if the question asked about the lit panels instead.

## Checking the models

The numeric guides cover 49 jobs and 2,273 variants. The [comparison board](ordering.gd) covers 12 more jobs and 532 ordered maths variants. The [spelling guide](spelling.gd) covers 31 variants across six English jobs. These are voluntary models. The station owns the reward. The underlying [question bank](../../../question-bank/README.md) keeps the answer, interaction and support separate.

Use `npm run game:check -- guidance regroup shares ordering spelling words` for the whole family. The wording of a maths problem can be part of its model. When extending a template, test that the quantities, units and operation are still interpreted correctly. Check that the story, player answer, review and adult guide all agree.

Run `node game-tools/check.mjs guidance` from the repository root. To capture the running stations, run `godot --script res://puzzles/test/pip.gd -- /path/to/existing/directory` from the Godot directory on a display. Append `--clock` for the clock comparison, `--fractions` for valves and shades, or `--edges` for larger quantities and unusual times.
