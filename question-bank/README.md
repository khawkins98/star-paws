# Star Paws question bank · version 1

Use the questions in another game, or choose a small practice set to work through together. This edition contains **3,587 playable variations of 162 story stations**, including 3,219 maths and 368 English variations. Variations can share the same stem, especially where distractors change. The six Clubhouse games, drawings, recordings, runtime widgets and player history are separate. British English and the story characters remain in the text.

## Try three questions

The portable package contains `bank.json`, `practice.mjs` and this guide. A different engine only needs a JSON reader. The JavaScript helper has no dependencies. In the Star Paws source repository, run `npm run game:data` with Node 24 or later, then open `releases/questions`. From that directory run the following in a terminal.

```sh
node --input-type=module <<'JS'
import { readFileSync } from 'node:fs'
import { draw, present, accepts } from './practice.mjs'
const bank = JSON.parse(readFileSync('bank.json', 'utf8'))
const turn = draw(bank, { topic: 'fractions', level: 'practise', kind: 'choice', count: 3 })
for (const q of turn) {
  const card = present(q)
  console.log(card.text, card.ask, card.options, card.visual)
  // When the player selects a label, call accepts(q, selectedLabel).
}
JS
```

To practise spelling, change the topic to `spelling`. Pass `subject` as `maths` or `english` to mix several topics. Omit a filter for all values. Pass `exclude: lastTurn.map(q => q.id)` to avoid those prompts in the same selection. For a repeatable draw pass a seeded function returning a number in [0, 1) as the last argument to both `draw` and `present`. Save the IDs locally if needed. No player name or telemetry is required.

## Using the data

The root holds `schemaVersion`, `locale`, `levels`, `topics` and `stations`. Reject unsupported major versions. A topic has a stable `slug`, a display `name`, a `subject` and a discussion prompt in `discuss`. A station has its own numeric `id`, a topic slug, subject, level, title, skill description, optional suggested maths `tool` and `questions`. Each question has a revision-specific `id`, the original zero-based `variant` index, a `prompt` with text, ask and optional visual, a `response`, and `support` with hint, explanation and optional evidence phrases. The revision changes if the prompt, answer or choices change. It survives reordering variations within a station and editing a hint. Preserve station IDs when updating a game.

Give the renderer only the object returned by `present(q)`. Keep `response.answer` and support with the host. A local file with answers is appropriate for practice. Anyone with the file can inspect the key. `draw` selects across stations before reusing one, skips repeated prompt objects and may return fewer than requested. Handle an empty result without silently raising the level.

| Kind | Variations | What the player does | Value passed to `accepts` |
| --- | ---: | --- | --- |
| choice | 2,893 | Select one shuffled label | Exact string, including units or punctuation |
| sentence | 89 | Arrange shuffled tiles to read as a sentence | Array of original tile strings in order |
| order | 545 | Sequence numbers, times, lengths or instructions | Array in order, preserving each tile |
| fill | 20 | Fill an initially empty row up to `visual.capacity` pods | Integer number of filled pods |
| repair | 40 | Compare `visual.cells` to the required number in `each` | One-based integer position of the incomplete pod |

Keep the printed text and the visual together. A visual of kind `groups` or ordinary `pods` uses `count` groups of `each`. For `pods`, mode `count` supports tapping, `model` shows an example and `check` asks for a calculation. A `clock` gives hour and minute. When using the linked time stories 151 and 152 together, pair their variant indices. Keep the two examples in their original order.

A `fraction` provides `total` equal parts, `lit` filled parts and a `task`. For `share`, show `collectionSize` ungrouped objects first. Then invite the child to make equal groups. For `make-half`, start from the one lit part and let the player light more. For `count-dark` and `count-lit`, keep the pattern fixed and ask for the specified fraction. Always mark against the supplied response. A diagram alone cannot determine what was asked.

## Choosing the next challenge

**Start** offers a direct example or a smaller step within a topic. **Practise** changes what needs to be found or how it is shown. **Stretch** usually asks for a comparison, a reversal, an extra step or closer reading. These are editorial groupings relative to each topic. They have no measured ages, pass scores or common difficulty scale. Every variation in a station shares its level. The order of variations does not indicate increasing difficulty.

| Topic slug | Start | Practise | Stretch |
| --- | --- | --- | --- |
| fractions | Point to the whole. Name lit parts. | Share 12, then 20, into quarters. | Make the same half with different numbers of parts. |
| spelling | Connect the sound to a meaning. | Fix a missing part or a plural. | Use the sentence to distinguish another set of spellings. |
| time | Read a clock. | Count across an hour. | Combine two durations with a start time. |
| inference | Point to a clue. | Link a cause to an effect. | Reconcile two accounts. |

Other slugs are `pairs`, `fives`, `place`, `arithmetic`, `products`, `measures`, `steps`, `details`, `vocabulary`, `sentences`, `grammar`, `punctuation` and `sequencing`.

Watch how the child solves a different example later, and ask which detail helped. If they can explain the idea independently, offer a harder turn. If they needed a model, keep that option and change only one feature next time. Leave the choice to the adult and learner. Speed, sparks and repeated taps can all be misleading.

## Editing the source

In the source repo, edit `question-bank/progression.mjs` to move a station between the three columns of its own topic. Each topic must have at least one station in every column. The compiler checks the mapping against `game-tools/topics.mjs` and uses it for both the Godot level filter and the portable JSON. Edit the generators called in `game-tools/compile.mjs` to change content. Add new examples at the end where possible. Update the independent maths checks, English keys, evidence and teaching examples as relevant. Recheck old save references when a station or variant changes. Generated JSON will be overwritten.

Run `npm run game:data`, `npm run bank:check`, `npm run game:maths`, `npm run game:english` and `npm run game:check -- --full questions family` after edits. Re-export the game when ready. For the teaching rationale and playtest notes, see `docs/visual-learning.md` and `docs/teaching-english.md` in the source repository.
