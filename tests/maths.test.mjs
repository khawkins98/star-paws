import { test } from 'node:test'
import assert from 'node:assert/strict'
import { maths } from '../src/data/maths.ts'

const key = [
  '236',
  '224',
  '226 → 262 → 302',
  '245',
  '246',
  '252',
  '15',
  '143',
  '94',
  '6',
  '3 × 5 → 8 × 2 → 3 × 10',
  '2',
  '6',
  '12',
  '3',
  '4',
  '3',
  '10',
  '3:45',
  '5:35 → 6:00 → 6:25',
  '7:05',
  '75 cm',
  '1 m → 106 cm → 116 cm',
  '69p',
  '25p',
  '29 min',
  '8:10',
]
const solution = (q) => (q.order ? q.choices.join(' → ') : q.choices[0])
const quantities = (text) => (text.match(/\d+/g) ?? []).map(Number)
function minutes(label) {
  assert.match(label, /^(?:[1-9]|1[0-2]):[0-5]\d$/)
  const [h, m] = quantities(label)
  return h * 60 + m
}
function cm(label) {
  assert.match(label, /^\d+ (?:m|cm)$/)
  return parseInt(label) * (label.endsWith(' m') ? 100 : 1)
}
function product(label) {
  assert.match(label, /^\d+ × (?:2|5|10)$/)
  const [n, per] = quantities(label)
  return n * per
}

test('Moon Market first trip agrees with the grown-up key', () => {
  assert.deepEqual(
    key.map((_, index) => solution(maths(index, 0))),
    key,
  )
  assert.throws(() => maths(-1, 0), RangeError)
  assert.throws(() => maths(27, 0), RangeError)
})

// Derive the answer from the information visible to a player. This does
// not use the game's seed or generation helpers.
function checkJob(i, q) {
  const [a, b, c, d] = quantities(q.text)
  const label = q.choices[0]
  if (q.order) {
    const score = { 2: Number, 10: product, 19: minutes, 22: cm }[i]
    const [x, y, z] = q.choices.map(score)
    assert.ok(x < y && y < z)
    return
  }
  switch (i) {
    case 0:
      assert.equal(label, '' + a + b + c)
      break
    case 1:
    case 3:
    case 5:
      assert.equal(+label, a + b)
      break
    case 4:
      assert.equal(+label + b, a)
      break
    case 6:
      assert.equal(+label + b, a)
      break
    case 7:
    case 8:
      assert.equal(+label + c, a + b)
      break
    case 9:
    case 12:
    case 13:
      assert.deepEqual(q.visual, { kind: 'groups', count: b, each: a })
      assert.ok(b >= 2 && b <= 5 && a <= 5)
      assert.equal(+label, a * b)
      break
    case 11:
      assert.equal(+label * b, a)
      break
    case 14:
      assert.equal(+label * a, b)
      break
    case 15:
    case 16: {
      const shares = i === 15 ? 2 : 4
      assert.deepEqual(q.visual, { kind: 'fraction', total: shares, lit: 1 })
      assert.equal(+label * shares, a)
      break
    }
    case 17:
      assert.equal(+label + c, a * b)
      break
    case 18:
      assert.equal(q.visual.kind, 'clock')
      assert.equal(minutes(label), q.visual.hour * 60 + q.visual.minute)
      break
    case 20:
      assert.equal(minutes(label), a * 60 + b + c)
      break
    case 21:
      assert.equal(cm(label) + b, a * 100)
      break
    case 23:
      assert.equal(label, b * 100 - a + 'p')
      break
    case 24:
      assert.equal(label, a * b + c + 'p')
      break
    case 25:
      assert.equal(label, a + b + c + ' min')
      break
    case 26:
      assert.equal(minutes(label), a * 60 + b + c + d)
      break
    default:
      assert.fail('Missing independent check for job ' + i)
  }
  if ([18, 20, 26].includes(i)) q.choices.forEach(minutes)
}

for (const [chapter, offset] of [
  ['Cargo Docks', 0],
  ['Comet Café', 9],
  ['Festival Express', 18],
]) {
  test(chapter + ' has valid, readable choices and repeatable variants', () => {
    for (let i = offset; i < offset + 9; i++) {
      const answers = new Set()
      let previous
      for (let seed = 0; seed < 840; seed++) {
        const q = maths(i, seed)
        assert.deepEqual(q, maths(i, seed))
        if (previous) {
          assert.notEqual(q.text, previous.text)
          assert.notEqual(solution(q), solution(previous))
        }
        previous = q
        checkJob(i, q)
        assert.equal(q.choices.length, 3)
        assert.equal(new Set(q.choices).size, 3)
        assert.equal(Boolean(q.order), [2, 10, 19, 22].includes(i))
        for (const label of q.choices) assert.ok(label.length <= 15 && parseInt(label) > 0)
        for (const [field, limit] of Object.entries({
          title: 30,
          text: 150,
          ask: 75,
          hint: 115,
          why: 120,
          skill: 40,
        })) {
          assert.ok(q[field].length && q[field].length <= limit, `Job ${i} has a long or missing ${field}`)
        }
        answers.add(solution(q))
      }
      assert.ok(answers.size >= 3, `Job ${i} needs more varied answers`)
    }
  })
}

test('the station clock rotates through twenty different readings', () => {
  const times = Array.from({ length: 20 }, (_, seed) => maths(18, seed).choices[0])
  assert.equal(new Set(times).size, 20)
})
