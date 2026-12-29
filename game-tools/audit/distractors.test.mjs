// Integration checks for the optional replay pass. Source imports are used
// here only to check preservation. maths.test.mjs solves the shipped cards
// independently of all generators.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { rescue } from '../rescue.mjs'
import { maths } from '../../src/data/maths.ts'
import { voyage } from '../../src/data/voyage/index.ts'
import { varyDistractors } from './distractors.mjs'

const file = new URL('../../godot/data/atlas.json', import.meta.url)
const { items } = JSON.parse(readFileSync(file, 'utf8'))
const stations = items.flatMap((item, id) => (item.reading ? [] : [{ ...item, id }]))

// Look up the old labels by the problem the learner sees. For ordering
// puzzles all the labels are part of the task.
function signature(q) {
  return JSON.stringify([q.text, q.ask, q.visual, q.order ? q.choices : q.choices[0]])
}

function originals({ episode, index, variants }) {
  const generate = episode === 0 ? rescue : episode === 1 ? maths : (i, s) => voyage(episode, i, s)
  const choices = new Map()
  for (let seed = 0; seed < 64; seed++) {
    const q = generate(index, seed)
    if (!choices.has(signature(q))) choices.set(signature(q), q.choices)
  }
  return variants.map((card) => {
    const before = choices.get(signature(card))
    assert.ok(before, 'Missing original prompt, diagram or key for ' + card.text)
    return { ...card, choices: before }
  })
}

test('Replay options preserve the opening, prompts, keys, models, ordered tiles and a familiar mistake', () => {
  for (const station of stations) {
    const { id, variants } = station
    const raw = originals(station)
    const snapshot = structuredClone(raw)
    const result = varyDistractors(id, raw)
    assert.deepEqual(raw, snapshot, 'Mutated source card at ' + id)
    assert.deepEqual(result, variants, 'Recompile the Godot bank at ' + id)
    assert.deepEqual(varyDistractors(id, result), result)
    for (const [i, card] of raw.entries()) {
      const changed = result[i]
      if (!i || card.order || card.choices.length !== 3) {
        assert.deepEqual(changed, card)
        continue
      }
      assert.deepEqual({ ...changed, choices: card.choices }, card)
      assert.equal(changed.choices[0], card.choices[0])
      assert.ok(card.choices.slice(1).some((label) => changed.choices.includes(label)))
    }
  }
})

test('Reading a dial requires the hour as well as counting in fives', () => {
  for (const id of [45, 102, 151]) {
    for (const { choices, visual } of items[id].variants) {
      const { hour, minute } = visual
      assert.ok(choices.includes(hour + 1 + ':' + String(minute).padStart(2, '0')), String(id))
      assert.ok(choices.slice(1).some((time) => parseInt(time) === hour), String(id))
    }
  }
  const tower = items[102].variants
  assert.ok(tower[0].text.includes('short hand'))
  assert.ok(tower.slice(1).every((q) => !q.text.includes('short hand')))
})

// Godot randomises button position. A separate clue can be the relative
// size of the correct quantity, e.g. always picking the middle number.
function quantity(label) {
  const [a, b] = label.match(/\d+/g).map(Number)
  if (label.includes('×')) return a * b
  if (label.includes('+')) return a + b
  if (label.includes('/')) return a / b
  if (label.includes(':')) return a * 60 + b
  return label.endsWith(' m') ? a * 100 : a
}
test('No three-choice maths station can be cleared repeatedly by always picking the same numerical rank', () => {
  let checked = 0
  for (const { id, title, variants } of stations) {
    if (variants[0].order || variants[0].choices.length !== 3) continue
    const ranks = variants.map((q) => {
      const [answer, ...others] = q.choices.map(quantity)
      return others.filter((value) => value < answer).length
    })
    assert.ok(new Set(ranks).size > 1, 'Same size clue at ' + id + ' • ' + title)
    checked++
  }
  assert.equal(checked, 75)
})
