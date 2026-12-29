import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { english } from '../src/data/english.ts'

const key = readFileSync(new URL('../docs/english.md', import.meta.url), 'utf8')
  .split('## Answer key')[1]
  .split('\n')
  .filter((line) => /^\| \d+ \|/.test(line))
  .map((line) =>
    line
      .split('|')
      .slice(1, 4)
      .map((cell) => cell.trim()),
  )

const messageJobs = [3, 6, 9, 12, 18, 21, 27]

test('The Ghost Signal matches the adult answer key for every job on both trips', () => {
  assert.equal(key.length, 27)
  for (const [index, [job, first, replay]] of key.entries()) {
    assert.equal(Number(job), index + 1)
    for (const [seed, answer] of [first, replay].entries()) {
      const q = english(index, seed)
      assert.equal(!!q.order, messageJobs.includes(Number(job)))
      assert.equal(q.order ? q.choices.join(' ') : q.choices[0], answer, 'Job ' + job)
    }
  }
  for (const index of [-1, 0.5, 27]) assert.throws(() => english(index, 0), RangeError)
})

test('All English cards fit the UI copy limits and tile messages have distinct pieces and one end mark', () => {
  const limits = { title: 30, text: 150, ask: 75, hint: 115, why: 120 }
  for (const index of key.keys()) {
    for (const seed of [0, 1]) {
      const q = english(index, seed)
      assert.ok(q.skill.trim())
      for (const [field, limit] of Object.entries(limits)) {
        const value = q[field]
        assert.ok(
          value.trim() && value.length <= limit,
          field + ' too long or missing in ' + q.title + ' — ' + value,
        )
      }
      assert.equal(new Set(q.choices).size, q.choices.length)
      assert.ok(q.choices.every((c) => c.trim() === c && c.length > 0 && c.length <= 26))
      if (q.order) {
        assert.ok(q.choices.length >= 2 && q.choices.length <= 6)
        assert.match(q.choices[0], /^[A-Z]/)
        assert.match(q.choices.at(-1), /[.?!]$/)
        assert.ok(q.choices.slice(0, -1).every((word) => !/[.?!]$/.test(word)))
      } else {
        assert.equal(q.choices.length, 3)
      }
    }
  }
})

test('English replays change every clue and answer while preserving the skill and saved trip', () => {
  for (const index of key.keys()) {
    const first = english(index, 0)
    const second = english(index, 1)
    assert.equal(first.skill, second.skill)
    assert.notEqual(first.text, second.text)
    assert.notDeepEqual(
      first.order ? first.choices : first.choices[0],
      second.order ? second.choices : second.choices[0],
    )
    assert.deepEqual(english(index, 2), first)
    assert.deepEqual(english(index, 101), second)
    english(index, 0).choices.reverse()
    assert.deepEqual(english(index, 0), first)
  }
})
