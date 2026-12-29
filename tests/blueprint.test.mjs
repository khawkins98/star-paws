import { test } from 'node:test'
import assert from 'node:assert/strict'
import { fixed, ready, twin, starter, chassis, place, wingPuzzle } from '../src/blueprint.ts'

test('wing puzzles can be solved by reflecting each missing square in the centre column', () => {
  for (let n = 0; n < 3; n++) {
    const { full, start, gaps } = wingPuzzle(n)
    assert.equal(gaps.length, 3 + n * 2)
    assert.ok(ready(start))
    let grid = start
    for (const i of gaps) {
      assert.equal(grid[i], '0')
      assert.equal(twin(twin(i)), i)
      grid = place(grid, i, grid[twin(i)], false)
    }
    assert.equal(grid, full)
    assert.ok(Array.from(grid).every((c, i) => grid[twin(i)] === c))
  }
})
test('blocks reflect across the centre and the cockpit and engines stay put', () => {
  assert.equal(ready(starter), true)
  assert.equal(ready('0'.repeat(42)), false)
  for (let i = 0; i < 42; i++) {
    const next = place(chassis, i, '4', true)
    assert.equal(ready(next), true)
    if (fixed(i)) assert.equal(next, chassis)
    else {
      assert.equal(next[i], '4')
      assert.equal(next[twin(i)], '4')
      assert.equal(place(next, twin(i), '0', true), chassis)
    }
  }
})
