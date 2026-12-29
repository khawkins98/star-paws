import { test } from 'node:test'
import assert from 'node:assert/strict'
import { missions, options, practice } from '../src/data/missions.ts'
import { readFile } from 'node:fs/promises'

test('rescue answer key and group sizes', () => {
  const answers = missions.map(({ each, groups, build }) =>
    build ? groups + ' pods' : each * groups + ' cells',
  )
  assert.deepEqual(answers, [
    '6 cells',
    '8 cells',
    '5 pods',
    '20 cells',
    '3 pods',
    '25 cells',
    '40 cells',
    '4 pods',
    '50 cells',
  ])
  assert.deepEqual(
    missions.map((t) => t.each),
    [2, 2, 2, 5, 5, 5, 10, 5, 10],
  )
})
test('every lab and story total has three distinct positive choices, correct answer can appear anywhere', () => {
  for (const each of [2, 5, 10])
    for (const groups of [2, 3, 4, 5]) {
      const positions = new Set()
      for (const r of [0.01, 0.45, 0.9]) {
        const choices = options({ each, groups }, () => r)
        assert.equal(new Set(choices).size, 3)
        assert.ok(choices.every((n) => n > 0))
        positions.add(choices.indexOf(each * groups))
      }
      assert.deepEqual([...positions].sort(), [0, 1, 2])
    }
})
test('a practice retry keeps the method and cell size but changes the count', () => {
  for (const task of missions) {
    const next = practice(task, true)
    assert.equal(next.build, task.build)
    assert.equal(next.each, task.each)
    assert.notEqual(next.groups, task.groups)
    assert.ok(next.groups <= 5 && next.groups >= 2)
  }
})
test('all voice cues and both scores are present', async () => {
  for (const file of [
    'flight',
    'theme',
    ...Array.from({ length: 26 }, (_, i) => 'pip/' + (i < 18 ? i + 1 : i + 7)),
  ])
    assert.ok((await readFile('public/audio/' + file + '.mp3')).length > 4000)
})
