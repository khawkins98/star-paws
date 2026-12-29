# Star Paws question bank · version 1

Use the questions and their offline voice recordings in another game, or choose a small practice set to work through together. This edition contains **3,587 playable variations of 162 story stations**, including 3,219 maths and 368 English variations. Variations can share the same stem, especially where distractors change. The Clubhouse games, drawings, runtime widgets and player history are separate. British English and the story characters remain in the text.

## Try three questions

Extract the ZIP and keep `bank.json`, `practice.mjs`, this guide and the `audio` folder together. Or run `npm run game:data` in the Star Paws source repository and open `releases/questions`. A different engine can use JSON and MP3 directly. For a first check with Node.js 24.2 or newer, run the following from the extracted directory.

```sh
node --input-type=module <<'JS'
import { readFileSync, statSync } from 'node:fs'
import { draw, present, accepts, recordings } from './practice.mjs'
const bank = JSON.parse(readFileSync('bank.json', 'utf8'))
const turn = draw(bank, { topic: 'fractions', level: 'practise', kind: 'choice', count: 3 })
for (const q of turn) {
  const card = present(q)
  console.log(card.text, card.ask, card.options, card.visual ?? '')
  for (const {file} of recordings(bank, q)) {
    console.log(file, statSync(file).size, 'bytes')
  }
  // Simulate one tap. A real game supplies the label from the tapped button.
  const selectedLabel = card.options[0]
  const solved = accepts(q, selectedLabel)
  console.log(solved ? q.support.explanation : q.support.hint)
  console.log(recordings(bank, q, solved ? 'why' : 'hint').map(c => c.file))
  // After a miss, keep this card and this option order for a retry.
}
JS
```

To practise spelling, change the topic to `spelling`. Pass `subject` as `maths` or `english` to mix several topics. Omit a filter for all values. Pass `exclude: lastTurn.map(q => q.id)` to avoid those prompts in the same selection. For a repeatable draw pass a seeded function returning a number in [0, 1) as the last argument to both `draw` and `present`. Save the IDs locally if needed. No player name or telemetry is required.

## Playing the recordings

For a complete browser example with play, stop, retry and answer feedback, use [the playback guide](PLAYBACK.md) and [playback.mjs](playback.mjs). Both are in the ZIP.

The host can ask for `recordings(bank, q, role)` using the original question returned by `draw`. This gives an ordered array of objects with a `file` relative to the extracted folder. Shared clips also include `text`. Play one file at a time in order, cancelling the previous queue if the child moves on, requests another recording or turns off sound. The helper works offline. An absent optional role or an older bank without audio returns an empty list.

| When | Role | What it plays |
| --- | --- | --- |
| Before an attempt | `read` | Full prompt and instruction. A missing word is “blank”. Keep the diagram and options visible. |
| Before an attempt | `ask` | Brief task instruction. Listening alone costs no credit. |
| After a miss or on request | `help`, `hint` | A short coaching strategy or the printed hint. |
| On request | `example` | A worked example. Some English cards also have a more specific written `support.transfer` example. |
| In spelling support | `blend`, `contrast` | A sound demonstration, or a specific reminder for see and sea. The contrast can reveal the correct choice. |
| After a correct response | `why`, `completed` | The printed explanation or an optional completed spelling sentence in `support.completed`. |

For engines without JavaScript, each role in `q.audio` is an ordered array of clip IDs. For each ID in `q.audio.read`, play `bank.narration.clips[id].file` relative to the bank directory. Treat IDs as opaque. An absent role means there is no clip for this step. Keep solution keys and completed readings out of the initial render.

For a word builder, show `support.frame` with its blank before using `support.completed`. A `blend` recording is shared by words with the same sound. Its transcript may end with “pair” when the right word in this sentence is “pear”. Play the sound and let the learner compare written forms. Do not display that transcript as the target spelling. Keep `contrast` for help or review.

Use `bank.narration.words.see` and `bank.narration.words.sea` for spoken spellings in context. Each `starts` array marks the beginning of each letter name in seconds, including the apostrophe in `they’re`. The two words share a spoken sound but have different letter recordings. For a guided fraction model, the `fold-` clips prompt counts and describe joins. Play `fold-half` only after a learner has matched four eighths, two quarters and one half. `bank.narration.steps` maps place-value moves such as `-2-ten` to a clip key.

The question readings use Kokoro-82M by hexgrad. The coaching, sound demonstrations and spoken spellings use OpenAI Sound. No speech engine or network access is needed during play.

## Using the data

The root holds `schemaVersion`, `contentVersion`, `locale`, `levels`, `topics`, `stations` and `narration`. Reject unsupported schema versions. Cache the JSON and its MP3s together under `contentVersion`. Replacing a recording or changing the support text creates a different version. The original v1 bank had no audio or content version. The helpers also support those questions.

A topic has a stable `slug`, a display `name`, a `subject` and a discussion prompt in `discuss`. A station has its own numeric `id`, a topic slug, subject, level, title, skill description, optional suggested maths `tool` and `questions`. Use `q.stationId` to find the station by ID. Each question has a revision-specific `id`, the original zero-based `variant` index, a `prompt` with text, ask and optional visual, a `response`, and `support` with hint, explanation and optional evidence phrases. The revision changes if the prompt, answer or choices change. It survives reordering variations within a station and editing a hint. Preserve station IDs when updating a game.

Give the renderer only the object returned by `present(q)`. Keep `response.answer` and support with the host. A local file with answers is appropriate for practice. Anyone with the file can inspect the key. `draw` selects across stations before reusing one. It skips repeated prompts when only the wrong options change. A different set of tiles counts as a new task. This edition yields up to 3,554 distinct tasks in one unfiltered draw. Handle a short or empty result without silently raising the level.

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

In the source repo, edit `question-bank/progression.mjs` to move a station between the three columns of its own topic. Each topic must have at least one station in every column. The compiler checks the mapping against `game-tools/topics.mjs` for both outputs. Edit the generators called in `game-tools/content.mjs` to change content. Add examples at the end where possible. Follow `docs/maintenance.md` to update recordings, evidence and tests. Generated JSON will be overwritten.

Run `npm run game:data`, `npm run bank:check`, `npm run game:maths`, `npm run game:english` and `npm run game:check -- --full questions family` after edits. Re-export the game when ready. For the teaching rationale and playtest notes, see `docs/visual-learning.md` and `docs/teaching-english.md` in the source repository.
