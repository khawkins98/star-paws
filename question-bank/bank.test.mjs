import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { makeBank } from './compile.mjs'
import { accepts, draw, present } from './practice.mjs'

const read = (file) => JSON.parse(readFileSync(new URL(file, import.meta.url), 'utf8'))
const { items, topics } = read('../godot/data/atlas.json')
const bank = makeBank(items, topics)
const questions = bank.stations.flatMap((s) => s.questions)
const fixed = () => 0.99999

test('every station appears in exactly one topic and level in both editions', () => {
  assert.equal(bank.stations.length, 162)
  assert.equal(questions.length, 3587)
  assert.equal(new Set(questions.map((q) => q.id)).size, questions.length)
  for (const s of bank.stations) {
    assert.equal(items[s.id].level, s.level)
    assert.equal(items[s.id].variants.length, s.questions.length)
  }
  for (const { slug: topic } of bank.topics) {
    for (const level of bank.levels) {
      const picks = draw(bank, { topic, level, count: 5 }, fixed)
      assert.ok(picks.length)
      assert.ok(
        picks.every((q) =>
          bank.stations.some((s) => s.topic === topic && s.level === level && s.questions.includes(q)),
        ),
      )
    }
  }
})

test('all response types retain exact answers, reject plausible wrong moves and keep hints out of play', () => {
  const count = {}
  for (const s of bank.stations)
    for (const q of s.questions) {
      const src = items[s.id].variants[q.variant]
      assert.equal(q.stationId, s.id)
      assert.equal(q.id, src.revision)
      assert.equal(q.response.kind, items[s.id].kind)
      if (src.visual?.kind === 'fraction') assert.deepEqual(src.fraction, q.prompt.visual)
      const before = JSON.stringify(q)
      const card = present(q, fixed)
      count[card.kind] = (count[card.kind] || 0) + 1
      assert.equal(card.text, src.text)
      assert.equal(card.ask, src.ask)
      assert.equal(q.support.hint, src.hint)
      assert.equal(q.support.explanation, src.why)
      assert.deepEqual(q.support.evidence, src.evidence)
      assert.ok(!['answer', 'response', 'hint', 'support', 'evidence'].some((k) => k in card))
      if (src.order) {
        assert.equal(card.kind, s.subject === 'english' && ![119, 142].includes(s.id) ? 'sentence' : 'order')
        assert.deepEqual([...card.tiles].sort(), [...src.choices].sort())
        assert.ok(accepts(q, src.choices))
        assert.ok(!accepts(q, card.tiles))
        assert.ok(!accepts(q, src.choices.slice(1)))
        assert.ok(!accepts(q, src.choices.join(' ')))
      } else if (src.choices.length === 1) {
        const n = Number(src.choices[0])
        assert.ok(accepts(q, n))
        assert.ok(!accepts(q, n - 1))
        assert.ok(!accepts(q, String(n)))
        if (card.kind === 'fill') {
          assert.equal(card.visual.capacity, 5)
          assert.ok(!('count' in card.visual))
          assert.ok(n >= 1 && n <= card.visual.capacity)
          assert.equal(card.visual.each, Number(card.text.match(/\d+/)[0]))
          assert.equal(n * card.visual.each, Number(card.ask.match(/\d+/)[0]))
        } else {
          assert.equal(card.kind, 'repair')
          assert.equal(card.visual.cells.length, src.visual.count)
          assert.deepEqual(
            card.visual.cells.map((v, i) => (v === card.visual.each ? 0 : i + 1)).filter(Boolean),
            [n],
          )
        }
      } else {
        assert.equal(card.kind, 'choice')
        if (src.visual?.kind === 'fraction') {
          const { task, collectionSize, ...original } = card.visual
          assert.deepEqual(original, src.visual)
          if (task === 'share') {
            assert.equal(collectionSize, Number(src.text.match(/\d+/)[0]))
            assert.equal(collectionSize, Number(src.choices[0]) * original.total)
          } else {
            assert.equal(collectionSize, undefined)
            assert.equal(task, { 93: 'count-lit', 95: 'make-half', 141: 'count-dark' }[s.id])
          }
        } else assert.deepEqual(card.visual, src.visual)
        assert.deepEqual([...card.options].sort(), [...src.choices].sort())
        for (const [i, choice] of src.choices.entries()) assert.equal(accepts(q, choice), i === 0)
      }
      assert.equal(JSON.stringify(q), before)
    }
  assert.deepEqual(count, { choice: 2893, fill: 20, repair: 40, order: 545, sentence: 89 })
})

test('practice is reproducible with an injected random source, and avoids previously seen prompts', () => {
  const filter = { topic: 'spelling', count: 12 }
  const picked = draw(bank, filter, fixed)
  assert.deepEqual(draw(bank, filter, fixed), picked)
  const excluded = picked.map((q) => q.id)
  const more = draw(bank, { ...filter, exclude: excluded, count: 100 }, fixed)
  assert.ok(more.length)
  const all = [...picked, ...more].map((q) => JSON.stringify(q.prompt))
  assert.equal(new Set(all).size, all.length)
  assert.deepEqual(draw(bank, { topic: 'missing' }), [])
  assert.deepEqual(draw(bank, { subject: 'english', kind: 'fill' }), [])
  assert.throws(() => draw(bank, { count: -1 }))
  assert.throws(() => draw({ schemaVersion: 0 }))
})

test('ordering cards with the same directions retain distinct tile sets', () => {
  const trains = { ...bank, stations: [bank.stations[46]] }
  const all = draw(trains, { count: 100 }, fixed)
  assert.equal(all.length, 60)
  const rest = draw(trains, { count: 100, exclude: [all[0].id] }, fixed)
  assert.equal(rest.length, 59)
  assert.ok(!rest.includes(all[0]))
  assert.equal(draw(bank, { count: 4000 }, fixed).length, 3554)
})

test('a topic mismatch fails the build and editing an answer changes that revision alone', () => {
  const edited = structuredClone(items)
  const q = edited[111].variants[0]
  q.choices.reverse()
  const changed = makeBank(edited, topics)
  assert.notEqual(changed.stations[111].questions[0].id, bank.stations[111].questions[0].id)
  assert.equal(changed.stations[111].questions[1].id, bank.stations[111].questions[1].id)
  assert.throws(() => makeBank(items, topics.slice(1)))
})
