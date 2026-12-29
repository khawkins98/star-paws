// From the repo root, run node --test game-tools/audit/maths.test.mjs.
// Read the compiled game bank directly, even when the generators have changed.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { verify } from './verify.mjs'

const file = new URL('../../godot/data/atlas.json', import.meta.url)
const { books, items, topics, dialogue } = JSON.parse(readFileSync(file, 'utf8'))
const stations = items.flatMap((item, id) => (item.reading ? [] : [{ ...item, id }]))
const cards = stations.flatMap(({ variants }) => variants)
const mathIds = topics.filter((t) => !t.reading).flatMap((t) => t.ids)

test('The compiled maths shelves cover every station once', () => {
  assert.equal(stations.length, 96)
  assert.deepEqual(
    mathIds.toSorted((a, b) => a - b),
    stations.map((s) => s.id),
  )
  assert.ok(cards.length >= 3219, 'Unexpected reduction in the compiled maths bank')
  for (const { id, index, episode, variants } of stations) {
    assert.equal(id, episode * 27 + index)
    assert.ok(variants.length >= 3)
  }
})

for (const episode of [0, 1, 3, 5]) {
  const part = stations.filter((v) => v.episode === episode)
  const size = part.reduce((n, t) => n + t.variants.length, 0)
  test(
    books[episode].title + ' • keys, options, diagrams and worked steps for ' + size + ' maths variants',
    () => {
      for (const { id, title, variants } of part) {
        for (const [seed, q] of variants.entries()) {
          try {
            verify(id, q)
          } catch (error) {
            error.message = 'Station ' + id + ', variant ' + seed + ' (' + title + '). ' + error.message
            throw error
          }
        }
      }
    },
  )
}

test('Only matching pod models carry the worked voice cues', () => {
  const models = [
    [0, 4, 2, 2, 'Two, four.'],
    [9, 8, 3, 5, 'Five, ten, fifteen!'],
    [18, 10, 3, 10, 'Ten, twenty, thirty!'],
  ]
  for (const [id, cue, count, each, spoken] of models) {
    assert.ok(dialogue[cue].includes(spoken))
    const [opening] = items[id].variants
    assert.deepEqual(opening.visual, { kind: 'pods', mode: 'model', count, each })
    assert.equal(opening.cue, cue)
    assert.deepEqual(
      cards.filter((q) => q.cue === cue),
      [opening],
    )
  }
})

test('Consecutive cards vary the numerical inputs, including wraparound', () => {
  for (const { id, variants } of stations) {
    const inputs = variants.map((q) => [q.text.match(/\d+/g), q.visual, q.order ? q.choices : undefined])
    for (const [i, current] of inputs.entries()) {
      assert.notDeepEqual(current, inputs[(i + 1) % inputs.length], 'Station ' + id + ', variant ' + i)
    }
  }
})

test('The mirror flash shown on the clock agrees with the next story card in each set', () => {
  const dials = items[151].variants
  const turns = items[152].variants
  assert.equal(dials.length, turns.length)
  for (const [i, dial] of dials.entries()) {
    assert.equal(turns[i].text.match(/\d+:\d+/)[0], dial.choices[0])
  }
})

test('Deliberate mistakes in copies of the release cards are rejected', () => {
  const mutations = [
    [0, (q) => (q.visual.each = 5), 'wrong count per pod'],
    [2, (q) => (q.choices[0] = '3'), 'wrong number of pods to build'],
    [3, (q) => (q.visual.fault = q.visual.count), 'a faulty pod that cannot be tapped'],
    [5, (q) => (q.choices[3] = '10'), 'an increasing sequence with a missing step'],
    [8, (q) => (q.choices[1] = '2 + 2'), 'another expression that also makes four'],
    [31, (q) => (q.why = q.why.replace(' + ', ' − ')), 'wrong sign on the check'],
    [32, (q) => (q.hint = q.hint.replace('240', '250')), 'wrong intermediate quantity'],
    [
      36,
      (q) => ([q.visual.count, q.visual.each] = [q.visual.each, q.visual.count]),
      'correct total with reversed grouping',
    ],
    [37, (q) => (q.choices[1] = '5 × 3'), 'identical products on different labels'],
    [45, (q) => (q.why = q.why.replace('quarter to', 'quarter past')), 'wrong clock description'],
    [46, (q) => q.choices.reverse(), 'reversed departures'],
    [49, (q) => (q.choices[1] = '100 cm'), 'tied distances in different units'],
    [50, (q) => (q.text = q.text.replace('£1', '1p')), 'missing pound unit'],
    [51, (q) => (q.choices[2] = '30 min'), 'wrong units on a distractor'],
    [53, (q) => (q.choices[1] = '7:65'), 'impossible time'],
    [85, (q) => (q.text = q.text.replace('15', '18')), 'inconsistent jump after the missing number'],
    [93, (q) => (q.choices[1] = '6/8'), 'second correct fraction'],
    [95, (q) => (q.choices[0] = '1/4'), 'using the initial share instead of the target'],
    [97, (q) => (q.choices[1] = '2 × 4 + 3'), 'sorting without the loose cogs'],
    [141, (q) => (q.ask = q.ask.replace('dark', 'lit')), 'asking for the opposite fraction'],
    [158, (q) => (q.text = q.text.replace('35', '36')), 'changed target leaves a stale answer'],
  ]
  for (const [id, change, name] of mutations) {
    const card = structuredClone(items[id].variants[0])
    change(card)
    assert.throws(() => verify(id, card), assert.AssertionError, name)
  }
})
