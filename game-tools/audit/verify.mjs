// Check the cards the game actually loads. No generators, seed arithmetic or
// production answer helpers. The player sees choices shuffled. Godot treats
// the stored first choice as correct, or the whole array as the intended order.
import assert from 'node:assert/strict'

const numbers = (s) => (s.match(/\d+/g) ?? []).map(Number)
const digits = (s) => {
  assert.match(s, /^[1-9]\d*$/)
  return Number(s)
}
function lengthCm(s) {
  assert.match(s, /^[1-9]\d* (?:m|cm)$/)
  return parseInt(s) * (s.endsWith(' m') ? 100 : 1)
}
function fare(s) {
  assert.match(s, /^[1-9]\d*p$/)
  return parseInt(s)
}
function duration(s) {
  assert.match(s, /^[1-9]\d* min$/)
  return parseInt(s)
}
const inMinutes = (hour, minute) => hour * 60 + minute
const hands = (t) => [Math.floor(t / 60), t % 60]
function time(s) {
  assert.match(s, /^(?:[1-9]|1[0-2]):[0-5]\d$/)
  return inMinutes(...numbers(s))
}
function fraction(s) {
  assert.match(s, /^[1-9]\d*\/[1-9]\d*$/)
  const [top, bottom] = numbers(s)
  assert.ok(top < bottom)
  return top / bottom
}
function calculation(s) {
  assert.match(s, /^[1-9]\d* [×+] [1-9]\d*$/)
  const [a, b] = numbers(s)
  return s.includes('+') ? a + b : a * b
}
function load(s) {
  assert.match(s, /^[1-9]\d* × [1-9]\d*(?: \+ [1-9]\d*)?$/)
  const [groups, each, loose = 0] = numbers(s)
  return groups * each + loose
}

// Check the operators in the actual equations as well as the quantities
// below. An explanation can have the right numbers and the wrong sign.
function equations(copy) {
  const clean = copy
    .replace(/(\d+) m =/g, (_, m) => String(Number(m) * 100) + ' =')
    .replace(
      /(\d+)(?:p| (?:cm|hooks|ropes|baskets|shells|turns|bags|triangles|corners|beads|boxes|dragons|stars))\b/g,
      '$1',
    )
  let found = 0
  for (const [, lhs, rhs] of clean.matchAll(/(\d+(?: [+−×÷] \d+)*) = (\d+)/g)) {
    const [a, b] = numbers(lhs)
    let value = a
    if (lhs.includes('+')) value = numbers(lhs).reduce((x, y) => x + y)
    if (lhs.includes('−')) value = a - b
    if (lhs.includes('×')) value = a * b
    if (lhs.includes('÷')) value = a / b
    assert.equal(value, Number(rhs), copy)
    found++
  }
  assert.equal(found, copy.split('=').length - 1, copy)
}

function steps(q, hint, why) {
  // Include worked examples and intermediate quantities, not just totals.
  assert.deepEqual(numbers(q.hint), hint, q.hint)
  assert.deepEqual(numbers(q.why), why, q.why)
  equations(q.hint)
  equations(q.why)
}

function values(q, read, count) {
  assert.equal(q.choices.length, count)
  const options = q.choices.map(read)
  assert.equal(new Set(options).size, count, 'Different labels have the same value: ' + q.choices)
  return options
}

function choice(q, answer, hint, why, read = digits, count = 3) {
  assert.ok(!q.order)
  const options = values(q, read, count)
  assert.equal(options[0], answer, 'Wrong key for ' + q.ask)
  steps(q, hint, why)
}

function order(q, read, count = 3) {
  assert.equal(q.order, true)
  assert.match(
    q.ask,
    /(?:smallest|fewest|earliest|shortest|lowest).*?(?:largest|most|latest|longest|highest)/,
  )
  const options = values(q, read, count)
  assert.deepEqual(
    options,
    options.toSorted((x, y) => x - y),
  )
  return options
}

function rescue(id, q) {
  const [a, b] = numbers(q.text)
  if ([5, 14, 23].includes(id)) {
    assert.match(q.text, /Each new pod adds \d+ cells/)
    assert.equal(q.visual, undefined)
    const totals = order(q, digits, 4)
    assert.equal(totals[0] % a, 0)
    for (let i = 1; i < 4; i++) assert.equal(totals[i] - totals[i - 1], a)
    return steps(q, [a], totals)
  }

  const { kind, mode, count, each, fault } = q.visual
  assert.equal(kind, 'pods')
  assert.ok(Number.isInteger(count) && count >= 2 && count <= 5, 'Must fit five pod slots')
  assert.ok([2, 5, 10].includes(each))
  if (mode !== 'fix') assert.equal(fault, undefined)
  const product = [count, each, count * each]
  switch (mode) {
    case 'model':
    case 'count': {
      assert.match(q.ask, /cells altogether/)
      assert.deepEqual(numbers(q.text), mode === 'count' ? [count, each] : [each])
      const stepsOf = Array.from({ length: count }, (_, i) => (i + 1) * each)
      return choice(q, count * each, [each, each], [...stepsOf, ...product])
    }
    case 'build':
    case 'pack': {
      assert.match(q.text, /^Each pod adds \d+ cells/)
      assert.deepEqual(numbers(q.text), [each])
      assert.match(q.ask, /^How many pods make \d+ cells\?$/)
      const [target] = numbers(q.ask)
      assert.equal(target, count * each)
      return choice(q, target / a, [target], [count, a, target, target, a, count], digits, 1)
    }
    case 'fix':
      assert.match(q.ask, /pod that needs one more/)
      assert.equal(a, each)
      assert.ok(Number.isInteger(fault) && fault >= 0 && fault < count)
      // The hit region is zero based. The adult journal lists pod 1 first.
      return choice(q, fault + 1, [], [each, count, ...product], digits, 1)
    case 'check':
      assert.match(q.text, /has \d+ pods of \d+ cells/)
      assert.deepEqual([a, b], [count, each])
      assert.equal(q.choices[0], a + ' × ' + b)
      return choice(q, a * b, [], [...Array(a).fill(b), a * b, ...product], calculation)
    default:
      assert.fail('Unknown pod task ' + mode)
  }
}

function groups(q, count, each, hint, why) {
  assert.deepEqual(q.visual, { kind: 'groups', count, each })
  assert.ok(count >= 2 && count <= 5 && each >= 2 && each <= 8)
  choice(q, count * each, hint, why)
}

function portions(id, q) {
  const { kind, total, lit } = q.visual
  assert.equal(kind, 'fraction')
  assert.ok(Number.isInteger(total) && total >= 2 && total <= 8)
  assert.ok(Number.isInteger(lit) && lit > 0 && lit < total)
  const [amount, sections] = numbers(q.text)
  if (id === 93) {
    assert.match(q.ask, /fraction.*lit/)
    return choice(q, lit / total, [1, 4, 1, 4], [total, lit, lit, total], fraction)
  }
  if (id === 141) {
    assert.match(q.ask, /fraction.*dark/)
    return choice(q, (total - lit) / total, [], [total, lit, total - lit, total - lit, total], fraction)
  }
  assert.equal(lit, 1)
  if (id === 95) {
    assert.match(q.text, /half.*first one/)
    assert.equal(total, amount)
    assert.equal(total % 2, 0)
    return choice(q, 1 / 2, [], [total / 2, total / 2, total / 2, total], fraction)
  }
  assert.match(q.text, /\b(half|quarter)\b/i)
  assert.equal(total, /\bhalf\b/i.test(q.text) ? 2 : 4)
  assert.equal(amount % total, 0)
  const share = amount / total
  if (id === 159) {
    assert.equal(total, sections)
    return choice(q, share, [amount, total], [total, share, amount, share])
  }
  if (id === 42) return choice(q, share, [amount], [share, share, amount, share])
  return choice(q, share, [amount, amount / 2], [amount, total, share, share])
}

function dial(id, q) {
  const { kind, hour, minute } = q.visual
  assert.equal(kind, 'clock')
  assert.ok(Number.isInteger(hour) && hour >= 1 && hour <= 12)
  assert.ok(minute >= 0 && minute < 60 && minute % 5 === 0)
  const long = minute / 5 || 12
  const to = minute > 30
  const shown = to ? (hour % 12) + 1 : hour
  const left = to ? 60 - minute : minute
  const description =
    minute === 0
      ? shown + ' o’clock'
      : minute === 30
        ? 'half past ' + shown
        : (left === 15 ? 'quarter' : left + ' minutes') + (to ? ' to ' : ' past ') + shown
  assert.ok(q.why.includes(description), q.why)
  const prefix = id === 45 ? [long] : [hour, long, minute]
  const hint = id === 45 ? [12] : id === 102 ? [12, 2, 10] : [12, 1, 2]
  choice(q, inMinutes(hour, minute), hint, [...prefix, ...numbers(description), hour, minute], time)
}

function timetable(id, q) {
  if (id === 46) {
    const [first, second, third] = order(q, time)
    assert.equal(hands(second)[0], hands(third)[0], 'Last two trains share an hour')
    return steps(q, [4, 55, 5, 5], [...hands(first), ...hands(second), ...hands(third)])
  }
  const [a, b, c, d] = numbers(q.text)
  if (id === 52) {
    assert.match(q.text, /wait \d+ minutes, ride for \d+ minutes, then walk for \d+ minutes/)
    return choice(q, a + b + c, [], [a, b, a + b, c, a + b + c], duration)
  }
  const [start, end] = [...q.text.matchAll(/\d+:\d+/g)].map(([s]) => time(s))
  assert.equal(start, inMinutes(a, b))
  if (id === 103) {
    assert.equal(a, c)
    assert.ok(end > start)
    return choice(q, end - start, [], [d, b, d - b, d - b, b], duration)
  }
  if (id === 53 || id === 152) {
    assert.match(q.text, /\d+(?:-minute ride| minutes).*?\d+ minutes/)
    const final = start + c + d
    if (id === 53) return choice(q, final, [], [...hands(start + c), d, ...hands(final)], time)
    return choice(q, final, [c, d, 60, 0], [a, b, ...hands(start + c), d, ...hands(final)], time)
  }
  const jump = 60 - b
  const arrival = hands(start + c)
  assert.match(q.text, /\d+ minutes/)
  assert.ok(c > jump)
  if (id === 47)
    return choice(q, start + c, [60, a, b, jump, a + 1, 0], [jump, a + 1, 0, c - jump, ...arrival], time)
  return choice(q, start + c, [jump, a + 1, 0, jump, c], [jump, c - jump, c, ...arrival], time)
}

function distance(id, q) {
  if ([49, 100, 146].includes(id)) {
    const cm = order(q, lengthCm, id === 146 ? 4 : 3)
    const metres = q.choices.filter((s) => s.endsWith(' m'))
    assert.equal(metres.length, 1)
    const m = parseInt(metres[0])
    if (id === 100) {
      assert.equal(m * 100, cm[1])
      return steps(q, [100], [m, m * 100, cm[0], cm[2]])
    }
    return steps(q, id === 49 ? [100] : [], [m, m * 100, ...cm])
  }
  const [a, b, c, d] = numbers(q.text)
  assert.match(q.text, /\d+ (?:m|metre)\b.*\d+ (?:cm|centimetres)\b/)
  const whole = a * 100
  switch (id) {
    case 48:
      return choice(q, whole - b, [whole, b, whole], [b, whole - b, whole, whole - b], lengthCm)
    case 99:
      assert.deepEqual([c, d], [1, 100])
      return choice(q, whole + b, [100, 1, 20, 120], [whole, b, whole + b], lengthCm)
    case 101:
      return choice(q, whole - b, [a, whole, b, whole], [whole, b, whole - b], lengthCm)
    case 145:
      assert.match(q.text, /\d+ cm.*\d+ cm/)
      return choice(q, whole - b - c, [whole, whole], [b, c, b + c, whole - b - c, whole], lengthCm)
  }
}

function bay(id, q) {
  const [a, b, c] = numbers(q.text)
  const ones = b % 10
  const tens = b - ones
  switch (id) {
    case 27:
      assert.match(q.text, /\d hundreds, \d tens and \d ones/)
      return choice(q, 100 * a + 10 * b + c, [a, 100 * a, b], [100 * a, 10 * b, c, 100 * a + 10 * b + c])
    case 28:
      assert.equal(b, 10)
      return choice(q, a + b, [243, 243 + b], [a, b, a + b])
    case 29: {
      const [x, y, z] = order(q, digits)
      const hundreds = (v) => Math.floor(v / 100)
      const tensDigit = (v) => Math.floor(v / 10) % 10
      assert.equal(hundreds(x), hundreds(y))
      assert.ok(hundreds(y) < hundreds(z) && tensDigit(x) < tensDigit(y))
      return steps(q, [], [x, y, z, tensDigit(x), tensDigit(y)])
    }
    case 30:
      return choice(q, a + b, [b, tens, ones, a], [a, tens, a + tens, ones, a + b])
    case 31:
      return choice(q, a - b, [a, tens, ones], [a - b, a - b, b, a])
    case 32: {
      const next = Math.ceil(a / 10) * 10
      const first = next - a
      assert.ok(first > 0 && first < b)
      return choice(q, a + b, [a, first, next, b], [b, first, b - first, next, b - first, a + b])
    }
    case 33: {
      const next = Math.ceil(b / 10) * 10
      assert.ok(next > b && next < a)
      return choice(q, a - b, [b, next - b, next, a], [next - b, a - next, a - b, b, a - b, a])
    }
    case 34:
      return choice(q, a + b - c, [a, b, a + b], [a, b, a + b, a + b, c, a + b - c])
    case 35:
      return choice(q, a + b - c, [a, b, a + b], [a + b, c, a + b - c])
  }
}

// The answer, hint and successful repair often show different operations.
// Check all three from the story, including the inverse used to check a share.
export function verify(id, q) {
  const [a, b, c, d] = numbers(q.text)
  assert.ok(q.text && q.ask && q.hint && q.why)
  assert.ok(q.choices.every((x) => typeof x === 'string'))
  if (id < 27) return rescue(id, q)
  if ([42, 43, 93, 94, 95, 141, 159].includes(id)) return portions(id, q)
  if ([45, 102, 151].includes(id)) return dial(id, q)
  if (![36, 39, 40, 81, 84, 87, 90, 91, 136, 147, 154].includes(id)) assert.equal(q.visual, undefined)
  if (id <= 35) return bay(id, q)
  if ([46, 47, 52, 53, 103, 104, 152].includes(id)) return timetable(id, q)
  if ([48, 49, 99, 100, 101, 145, 146].includes(id)) return distance(id, q)
  switch (id) {
    case 36:
      assert.equal(a, 2)
      return groups(q, b, a, [2, 2, 4], [b, a, a * b])
    case 37: {
      const products = order(q, load)
      const working = q.choices.flatMap((s, i) => [...numbers(s), products[i]])
      return steps(q, [2, 5, 10], working)
    }
    case 38:
      assert.equal(b, 5)
      assert.match(q.text, /equally between \d+ tables/)
      return choice(q, a / b, [b, a], [a, b, a / b, b, a / b, a])
    case 39:
      assert.equal(a, 3)
      return groups(q, b, a, [], [...Array(b).fill(a), a * b, b])
    case 40:
      assert.equal(a, 4)
      return groups(q, b, a, [a / 2, (a * b) / 2, a], [2 * b, 2 * b, a * b, b, a])
    case 41:
      assert.match(q.text, /visitors.*equally/)
      return choice(q, b / a, [a, b], [b, a, b / a, a, b / a, b])
    case 44:
      return choice(q, a * b - c, [a, b, a * b], [a * b, c, a * b - c])
    case 50: {
      assert.match(q.text, /costs \d+p.*£1 coin/)
      const change = b * 100 - a
      return choice(q, change, [b, 100, a, Math.ceil(a / 5) * 5, 100], [a, change, 100, change], fare)
    }
    case 51:
      assert.match(q.text, /Each ticket costs \d+p.*one extra fee of \d+p/)
      return choice(q, a * b + c, [a, b], [a, b, a * b, c, a * b + c], fare)
    case 81:
      assert.match(q.text, /pair.*each/)
      return groups(q, a, 2, [2, 2], [a, 2 * a])
    case 82:
      return choice(q, a - b, [b, a, b], [b, a - b, a])
    case 83:
      return steps(q, [18, 21], order(q, digits, 4))
    case 84:
    case 90:
    case 136:
    case 154:
      return groups(q, a, b, [], [a, b, a * b])
    case 85: {
      assert.match(q.text, /\d+, \d+, \d+, smudge, \d+/)
      const jump = b - a
      assert.equal(c - b, jump)
      assert.equal(d - c, 2 * jump)
      return choice(q, d - jump, [a, b, c], [jump, c, jump, c + jump, c + jump, jump, d])
    }
    case 86:
      assert.equal(b, 3)
      return choice(q, a / b, [b, a], [a / b, b, a])
    case 87:
      assert.equal(a * b, c)
      assert.equal(d, b + 2)
      return groups(q, a, d, [c, c], [c, c, 2 * c, a])
    case 88:
    case 97:
      return steps(q, [], order(q, load))
    case 89:
      assert.equal(b, 4)
      return choice(q, a / b, [], [b, a / b, a])
    case 91:
      assert.equal(c, a)
      assert.equal(d, (2 * b) / a)
      return groups(q, c, d, [c, b], [b, b, b * 2, c])
    case 92:
      assert.equal(b, 8)
      return choice(q, a / b, [b, b, a], [a / b, b, a])
    case 96:
      assert.deepEqual([c, d], [a, b])
      return choice(q, a * b, [2, b, b, b, b, a], [a, b, a, b, a * b], calculation)
    case 98:
      return choice(q, a * b - c, [a, a], [a, b, a * b, c, a * b - c])
    case 105:
      assert.match(q.ask, /Bit’s net/)
      assert.notEqual(b, c)
      return choice(q, a * c, [a], [a, a, c, a * c])
    case 106:
      assert.equal(b, 3)
      return choice(q, a * b + c, [], [a, b, a * b, c, a * b + c])
    case 107:
    case 149: {
      const boxes = (a - b) / c
      assert.ok(Number.isInteger(boxes))
      return choice(q, boxes, [b], [boxes, c, a - b, b, a])
    }
    case 139:
      assert.ok([4, 8].includes(a))
      return choice(q, b / a, [a], [a, b / a, b])
    case 140:
      return choice(q, a * b + c, [b], [b, a, a * b, c, a * b + c])
    case 143:
      assert.equal(c, 1)
      return choice(q, (a - b) / c, [b, a, b, a], [a, a - b, b])
    case 147:
      return groups(q, a, b, [], [a, b, a * b, a])
    case 156: {
      const increase = b - a
      assert.equal(c - b, increase)
      assert.ok(increase > 0)
      return choice(q, c + increase, [], [increase, c, increase, c + increase])
    }
    case 158: {
      const missing = a - b - c
      return choice(q, missing, [], [b, c, b + c, missing, a, missing])
    }
    default:
      assert.fail('No independent key for station ' + id)
  }
}
