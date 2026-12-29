import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { evidence } from './index.mjs'

const atlas = new URL('../../godot/data/atlas.json', import.meta.url)
const { items, topics } = JSON.parse(readFileSync(atlas, 'utf8'))
const cards = items.flatMap(({ variants }, id) =>
  variants.map((q, seed) => ({ id, seed, q, spans: evidence(id, seed, q) })),
)
const guided = cards.filter(({ spans }) => spans.length)

test('every passage with useful evidence has a clue, including the transfer cards', () => {
  const shelves = [
    'Finding details',
    'Meaning and vocabulary',
    'Evidence and inference',
    'Grammar',
    'Sequencing',
  ]
  const soundAlikes = [58, 78, 111, 148]
  const supported = new Set([
    ...topics.filter((t) => shelves.includes(t.name)).flatMap((t) => t.ids),
    ...soundAlikes,
  ])
  assert.equal(supported.size, 43)
  for (const { id, seed, spans } of cards) {
    assert.equal(spans.length > 0, supported.has(id), `station ${id}, variant ${seed}`)
  }
  assert.equal(guided.length, 245)
  assert.equal(guided.flatMap(({ spans }) => spans).length, 428)
})

test('marks are short, unique, in reading order and aligned with Godot’s tappable words', () => {
  for (const { id, seed, q, spans } of guided) {
    const note = `station ${id}, variant ${seed}`
    assert.ok(spans.length <= 2, note)
    const total = spans.join(' ').split(' ').length
    assert.ok(total <= 7 && total < q.text.split(' ').length / 2, note)
    let end = 0
    for (const span of spans) {
      const start = q.text.indexOf(span)
      assert.ok(span.length && span.trim() === span && !span.includes('___'), note)
      assert.ok(span.split(' ').length <= 5, note)
      assert.ok(start >= end && start === q.text.lastIndexOf(span), note)
      end = start + span.length
      assert.ok(start === 0 || q.text[start - 1] === ' ', note)
      assert.ok(end === q.text.length || q.text[end] === ' ', note)
    }
  }
})

test('marks never spell out a whole choice, even with punctuation and case differences', () => {
  const words = (s) => ' ' + s.toLowerCase().replace(/\p{P}/gu, '') + ' '
  for (const { id, seed, q, spans } of guided) {
    const marked = words(spans.join(' '))
    for (const option of q.choices) {
      assert.ok(!marked.includes(words(option)), `station ${id}, variant ${seed}: ${option}`)
    }
  }
})

test('marks are independent of shuffled choices and prior attempts', () => {
  const { text } = items[55].variants[0]
  const first = evidence(55, 0, { text })
  first.pop()
  assert.deepEqual(evidence(55, 0, { text }), ['glisten', 'wet jewels.'])
  assert.deepEqual(evidence(55, 2, items[55].variants[2]), ['five neat toes,', 'one messy streak'])
  for (const { id, seed, q, spans } of guided) {
    assert.deepEqual(evidence(id, seed, { ...q, choices: [...q.choices].reverse() }), spans)
  }
  for (const id of [-1, 162, '55', null, undefined]) assert.deepEqual(evidence(id, 0, { text }), [])
  assert.throws(() => evidence(55, 0, { text: 'A new passage.' }), /station 55, variant 0/)
})

test('compiled evidence matches every authored clue', () => {
  for (const { id, seed, q, spans } of cards) {
    assert.deepEqual(q.evidence ?? [], spans, `recompile station ${id}, variant ${seed}`)
  }
})
