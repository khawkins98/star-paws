import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { chapter, isReading, voyage } from '../src/data/voyage/index.ts'

const key = readFileSync(new URL('../docs/voyage-guide.md', import.meta.url), 'utf8')
  .split('\n')
  .filter((line) => /^\| \d+ \|/.test(line))
  .map((line) =>
    line
      .split('|')
      .slice(1, 4)
      .map((s) => s.trim()),
  )
const readingInFinale = [0, 2, 3, 7, 9, 13, 15, 18, 20, 22, 25, 26]
const orders = {
  3: [2, 7, 16, 19],
  4: [2, 5, 11, 14, 17, 20, 26],
  5: [2, 7, 11, 20, 26],
}
const sentence = (e, i) => (e === 4 && i !== 11) || (e === 5 && ![7, 11].includes(i))
const answer = (e, i, q) => (q.order ? q.choices.join(sentence(e, i) ? ' ' : ' → ') : q.choices[0])

test('Nine locations, each with a spoken opening, three distinct stops and a resolution', () => {
  const legs = new Set()
  for (const e of [3, 4, 5])
    for (let z = 0; z < 3; z++) {
      const c = chapter(e, z)
      for (const text of [c.open, c.close]) assert.ok(text.length > 20 && text.length <= 170)
      assert.equal(c.goals.length, 3)
      assert.equal(c.legs.length, 3)
      for (const goal of c.goals) assert.ok(goal.length > 0 && goal.length <= 100)
      for (const leg of c.legs) {
        assert.ok(leg.length && leg.length <= 24)
        legs.add(leg)
      }
      c.legs.splice(0, 3)
      c.goals.splice(0, 3)
      assert.equal(chapter(e, z).goals.length, 3)
      assert.equal(chapter(e, z).legs.length, 3)
    }
  assert.equal(legs.size, 27)
  assert.match(chapter(3, 0).open, /bed/)
  assert.match(chapter(5, 2).close, /asleep/)
})

test('All first-trip answers and every English variant match the grown-up guide', () => {
  assert.equal(key.length, 81)
  for (const [offset, [n, title, cell]] of key.entries()) {
    const e = 3 + Math.floor(offset / 27),
      i = offset % 27
    assert.equal(+n, i + 1)
    assert.equal(title, voyage(e, i, 0).title)
    const reading = e === 4 || (e === 5 && readingInFinale.includes(i))
    assert.equal(isReading(e, i), reading)
    const answers = cell.split('<br>')
    if (reading) {
      assert.ok(answers.length >= 4)
      assert.equal(new Set(answers).size, answers.length)
      assert.deepEqual(voyage(e, i, 0), voyage(e, i, answers.length))
    } else {
      assert.equal(answers.length, 1)
    }
    for (const [n, solution] of answers.entries()) {
      const q = voyage(e, i, n)
      assert.equal(answer(e, i, q), solution, `${e}.${i} trip ${n}`)
    }
  }
})

test('Choices remain distinct, ordered phrases are readable and clues change between trips', () => {
  for (const e of [3, 4, 5])
    for (let i = 0; i < 27; i++) {
      const original = voyage(e, i, 0)
      const variants = new Set()
      let last
      for (let n = 0; n < 64; n++) {
        const q = voyage(e, i, n)
        const id = e + '.' + i + ' trip ' + n
        variants.add(JSON.stringify(q))
        assert.equal(q.title, original.title, id)
        assert.equal(q.skill, original.skill, id)
        assert.equal(Boolean(q.order), orders[e].includes(i), id)
        assert.ok(q.order ? q.choices.length >= 2 && q.choices.length <= 6 : q.choices.length === 3, id)
        assert.equal(new Set(q.choices).size, q.choices.length, id)
        assert.ok(
          q.choices.every((c) => c === c.trim() && c.length > 0 && c.length <= 26),
          id,
        )
        if (q.order && sentence(e, i)) {
          assert.match(q.choices[0], /^[A-Z]/, id)
          assert.match(q.choices.at(-1), /[.?!]$/, id)
          assert.ok(
            q.choices.slice(0, -1).every((c) => !/[.?!]/.test(c)),
            id,
          )
        }
        for (const [field, limit] of Object.entries({
          title: 30,
          text: 150,
          ask: 75,
          hint: 115,
          why: 120,
          skill: 40,
        })) {
          const value = q[field]
          assert.ok(
            value.trim() === value && value.length > 0 && value.length <= limit,
            id + ' ' + field + ' ' + value,
          )
          assert.doesNotMatch(value, /undefined|NaN| {2}|Yesterday (?:A |The )/)
        }
        if (q.visual) {
          assert.ok(!isReading(e, i))
          assert.ok(['groups', 'fraction', 'clock'].includes(q.visual.kind))
          if (q.visual.kind === 'fraction')
            assert.ok(
              q.visual.total <= 8 && q.visual.total >= 2 && q.visual.total > q.visual.lit && q.visual.lit > 0,
            )
        }
        if (last) {
          assert.notEqual(q.text, last.text, id + ' repeated question')
          assert.notEqual(answer(e, i, q), answer(e, i, last), id + ' repeated answer')
        }
        last = q
        // Make sure displaying a shuffled list cannot change the next load.
        const copy = voyage(e, i, n)
        copy.choices.reverse()
        assert.deepEqual(q, voyage(e, i, n))
      }
      assert.ok(variants.size >= 4, 'At least four variants per job at ' + e + '.' + i)
    }
})

test('Malformed or out-of-range jobs cannot select unrelated templates', () => {
  for (const e of [2, 3.5, 6, NaN]) {
    assert.throws(() => voyage(e, 0, 0), RangeError)
    assert.throws(() => isReading(e, 0), RangeError)
    assert.throws(() => chapter(e, 0), RangeError)
  }
  for (const i of [-1, 0.5, 27]) {
    assert.throws(() => voyage(3, i, 0), RangeError)
    assert.throws(() => isReading(5, i), RangeError)
    assert.throws(() => chapter(4, i), RangeError)
  }
  for (const n of [-1, 0.5, Number.MAX_SAFE_INTEGER + 1]) assert.throws(() => voyage(3, 0, n), RangeError)
})
