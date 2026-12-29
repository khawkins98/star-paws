import { test } from 'node:test'
import assert from 'node:assert/strict'
import { voyage } from '../src/data/voyage/index.ts'

// Recompute the answer using only what a player can read in the prompt,
// supplied diagrams and possible answers. No generator helpers or seeds here.
const quantities = (text) => (text.match(/\d+/g) ?? []).map(Number)
function time(label) {
  assert.match(label, /^(?:[1-9]|1[0-2]):[0-5]\d$/)
  const [h, m] = quantities(label)
  return 60 * h + m
}
function cm(label) {
  assert.match(label, /^\d+ (?:cm|m)$/)
  return parseInt(label) * (label.endsWith(' m') ? 100 : 1)
}
function total(label) {
  assert.match(label, /^\d+ × \d+(?: \+ \d+)?$/)
  const [size, per, extra = 0] = quantities(label)
  return size * per + extra
}

function checkOrder(q, weight) {
  assert.equal(q.order, true)
  const values = q.choices.map(weight)
  for (let n = 1; n < values.length; n++) {
    assert.ok(values[n] > values[n - 1], 'ambiguous order ' + q.choices.join(', '))
  }
}
function checkFractions(q, parts, lit, answer) {
  assert.deepEqual(q.visual, { kind: 'fraction', total: parts, lit })
  const matches = q.choices.filter((label) => {
    assert.match(label, /^\d+\/\d+$/)
    const [top, bottom] = quantities(label)
    assert.ok(top > 0 && top < bottom)
    return top * parts === answer * bottom
  })
  assert.deepEqual(matches, [q.choices[0]])
}
function checkDial(q) {
  const { hour, minute } = q.visual
  assert.equal(q.visual.kind, 'clock')
  assert.ok(hour >= 1 && hour <= 11 && minute % 5 === 0 && minute >= 0 && minute < 60)
  assert.equal(time(q.choices[0]), 60 * hour + minute)
  q.choices.forEach(time)
}
function checkGroups(q, count, each) {
  assert.deepEqual(q.visual, { kind: 'groups', count, each })
  assert.equal(q.choices[0], String(count * each))
  assert.ok(count >= 2 && count <= 5 && each >= 2 && each <= 8)
}
function sea(i, q) {
  const [a, b, c, d] = quantities(q.text)
  const label = q.choices[0]
  switch (i) {
    case 0:
      checkGroups(q, a, 2)
      break
    case 1:
      assert.equal(Number(label) + b, a)
      break
    case 2:
      checkOrder(q, Number)
      break
    case 3:
    case 9:
      checkGroups(q, a, b)
      break
    case 4:
      assert.equal(b - a, c - b)
      assert.equal(+label - c, b - a)
      assert.equal(d - label, b - a)
      break
    case 5:
    case 8:
    case 11:
      assert.equal(Number(label) * b, a)
      break
    case 6:
      assert.equal(a * b, c)
      assert.equal(2 * c, +label)
      checkGroups(q, a, d)
      break
    case 7:
    case 16:
      checkOrder(q, total)
      break
    case 10:
      assert.equal(a, c)
      assert.equal(2 * b, +label)
      checkGroups(q, c, d)
      break
    case 12:
      checkFractions(q, q.visual.total, q.visual.lit, q.visual.lit)
      break
    case 13:
      assert.deepEqual(q.visual, { kind: 'fraction', total: 4, lit: 1 })
      assert.equal(4 * Number(label), a)
      break
    case 14:
      checkFractions(q, a, 1, a / 2)
      break
    case 15: {
      const tied = q.choices.filter((option) => {
        assert.match(option, /^\d+ [×+] \d+$/)
        const [x, y] = quantities(option)
        return a * b === (option.includes('×') ? x * y : x + y)
      })
      assert.deepEqual(tied, [label])
      assert.equal(c + d, a + b)
      break
    }
    case 17:
      assert.equal(+label + c, a * b)
      break
    case 18:
      assert.equal(cm(label), 100 * a + b)
      q.choices.forEach(cm)
      break
    case 19:
      checkOrder(q, cm)
      break
    case 20:
      assert.equal(cm(label) + b, 100 * a)
      q.choices.forEach(cm)
      break
    case 21:
      checkDial(q)
      break
    case 22:
      q.choices.forEach((value) => assert.match(value, /^[1-9]\d? min$/))
      assert.equal(parseInt(label), 60 * c + d - (60 * a + b))
      break
    case 23:
      assert.equal(time(label), 60 * a + b + c)
      q.choices.forEach(time)
      break
    case 24:
      assert.equal(+label, a * c)
      assert.notEqual(+label, a * b)
      break
    case 25:
      assert.equal(+label, a * b + c)
      break
    case 26:
      assert.equal(Number(label) * c + b, a)
      break
    default:
      assert.fail('Unverified clockwork puzzle ' + i)
  }
}
function finale(i, q) {
  const [a, b, c, d] = quantities(q.text)
  const label = q.choices[0]
  switch (i) {
    case 1:
    case 12:
    case 19:
      checkGroups(q, a, b)
      break
    case 4:
      assert.equal(Number(label) * a, b)
      break
    case 5:
      assert.equal(+label, a * b + c)
      break
    case 6:
      checkFractions(q, q.visual.total, q.visual.lit, q.visual.total - q.visual.lit)
      break
    case 8:
      assert.equal(a - Number(label) * c, b)
      break
    case 10:
      assert.equal(cm(label) + b + c, 100 * a)
      q.choices.forEach(cm)
      break
    case 11:
      checkOrder(q, cm)
      break
    case 14:
      assert.equal(Number(label) * c + b, a)
      break
    case 16:
      checkDial(q)
      break
    case 17:
      assert.equal(time(label), 60 * a + b + c + d)
      q.choices.forEach(time)
      break
    case 21:
      assert.equal(c - b, b - a)
      assert.equal(+label - c, b - a)
      break
    case 23:
      assert.equal(+label + b + c, a)
      break
    case 24:
      assert.deepEqual(q.visual, { kind: 'fraction', total: b, lit: 1 })
      assert.ok(q.text.includes(b === 2 ? 'half' : 'quarter'))
      assert.equal(Number(label) * b, a)
      break
    default:
      assert.fail('Unverified Lantern puzzle ' + i)
  }
}
for (const [episode, indices, verify] of [
  [3, Array.from({ length: 27 }, (_, i) => i), sea],
  [5, [1, 4, 5, 6, 8, 10, 11, 12, 14, 16, 17, 19, 21, 23, 24], finale],
]) {
  test('Episode ' + episode + ' maths agrees with visible quantities, units and representations', () => {
    for (const i of indices) {
      const distinct = new Set()
      for (let seed = 0; seed < 840; seed++) {
        const q = voyage(episode, i, seed)
        verify(i, q)
        distinct.add(q.order ? q.choices.join(' → ') : q.choices[0])
      }
      assert.ok(distinct.size >= 3, 'Number of different solutions at job ' + i)
    }
  })
}

test('Two-step lighthouse and valley clock jobs include crossing an hour', () => {
  for (const [e, i] of [
    [3, 23],
    [5, 17],
  ]) {
    const cards = Array.from({ length: 64 }, (_, n) => voyage(e, i, n))
    assert.ok(cards.some((q) => quantities(q.text)[0] !== parseInt(q.choices[0])))
  }
})

test('Matching the flash on the clock and turning the mirror use the same time within a trip', () => {
  for (let seed = 0; seed < 840; seed++) {
    const dial = voyage(5, 16, seed)
    assert.ok(voyage(5, 17, seed).text.includes(dial.choices[0]))
  }
})
