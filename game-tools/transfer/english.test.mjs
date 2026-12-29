import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { answers } from './answers.mjs'
import { transfer } from './english.mjs'

const { items } = JSON.parse(readFileSync(new URL('../../godot/data/atlas.json', import.meta.url), 'utf8'))
const ids = items.flatMap((s, id) => (s.reading ? [id] : []))
const tasks = ids.flatMap((id) => transfer(id).map((q, index) => ({ id, index, q })))
const instructions = new Set([119, 142])

function solution(id, q) {
  return q.order ? q.choices.join(instructions.has(id) ? ' → ' : ' ') : q.choices[0]
}

function* permutations(parts) {
  if (parts.length === 0) yield []
  for (const [i, first] of parts.entries()) {
    const rest = parts.filter((_, n) => n !== i)
    for (const after of permutations(rest)) yield [first, ...after]
  }
}

test('two independently keyed cases for every English station, preserving the existing interaction', () => {
  assert.equal(ids.length, 66)
  assert.deepEqual(Object.keys(answers).map(Number), ids)
  assert.equal(tasks.length, 132)
  for (const [id, station] of items.entries()) {
    const cases = transfer(id)
    assert.equal(cases.length, station.reading ? 2 : 0, 'coverage at ' + id)
    for (const q of cases) {
      assert.equal(q.order, station.variants[0].order, 'mechanic at ' + id)
      assert.deepEqual(
        Object.keys(q).sort(),
        q.order
          ? ['ask', 'choices', 'hint', 'order', 'text', 'why']
          : ['ask', 'choices', 'hint', 'text', 'why'],
      )
    }
  }
  assert.equal(tasks.filter((t) => t.q.order).length, 36)
})

test('out-of-range input and mutations cannot affect other compilations', () => {
  for (const value of [-1, 162, NaN, 54.5, '54', null, undefined, '__proto__']) {
    assert.deepEqual(transfer(value), [])
  }
  const [first] = transfer(54)
  first.text = ''
  first.choices.reverse()
  assert.ok(transfer(54)[0].text)
  assert.equal(transfer(54)[0].choices[0], answers[54][0])
})

test('all tile orders and all shuffled button layouts admit the keyed solution exactly once', () => {
  for (const { id, index, q } of tasks) {
    const key = answers[id][index]
    const note = id + '/' + index
    assert.ok(key)
    assert.equal(solution(id, q), key, note)
    assert.equal(new Set(q.choices).size, q.choices.length, note)
    assert.ok(q.order ? q.choices.length >= 3 && q.choices.length <= 6 : q.choices.length === 3, note)
    let matches = 0
    for (const choices of permutations(q.choices)) {
      if (q.order) matches += Number(solution(id, { order: true, choices }) === key)
      else assert.equal(choices.filter((c) => c === key).length, 1, note)
    }
    if (q.order) {
      assert.equal(matches, 1, note)
      if (!instructions.has(id)) {
        assert.match(key, /^[A-Z].*[.!?]$/u)
        assert.ok(q.choices.slice(0, -1).every((part) => !/[.!?]/.test(part)))
      }
    }
  }
})

test('English-specific checks distinguish punctuation, spelling and sound-alikes', () => {
  for (const { id, q } of tasks) {
    if (id === 57)
      assert.deepEqual(
        q.choices.filter((t) => t.endsWith('?')),
        [q.choices[0]],
      )
    if (id === 66) assert.ok(['I’ve', 'don’t'].includes(q.choices[0]))
    if (id === 75) assert.ok(q.choices[0].endsWith('ies'))
    if (id === 77) {
      assert.deepEqual(
        q.choices.filter((t) => /^Flick, |, Flick!$/.test(t)),
        [q.choices[0]],
      )
    }
    if (id === 120) {
      assert.equal(q.choices.filter((t) => /’s /.test(t)).length, 1)
      assert.ok(q.choices[0].includes('’s '))
    }
    if (id === 127) {
      assert.deepEqual(
        q.choices.filter((t) => /^“[A-Z].+[.!?]”$/u.test(t)),
        [q.choices[0]],
      )
    }
    if ([58, 78, 111, 148].includes(id)) {
      assert.equal(q.text.split('___').length, 2)
      assert.ok(q.choices.every((t) => !t.includes(' ')))
    }
  }
})

function checkLine(line, max, note) {
  assert.equal(typeof line, 'string', note)
  assert.ok(line.length > 0 && line.length <= max, note + ' has ' + line.length + ' characters')
  assert.equal(line.normalize('NFC').trim(), line, note)
  // No control characters, tags, line breaks, straight quotes, interpolation or unsafe markup.
  assert.match(line, /^[A-Za-z0-9 ,.!?_“”’…-]+$/u, note)
  assert.doesNotMatch(line, / {2}| [,.!?]|_{4}|\bLuci(?!an\b)\w+/u, note)
  assert.equal(line.match(/“/gu)?.length ?? 0, line.match(/”/gu)?.length ?? 0, note)
}

test('short, clean text for the word marker, hint footer, buttons and journal', () => {
  for (const { id, q } of tasks) {
    for (const [key, max] of Object.entries({ text: 140, ask: 70, hint: 105, why: 110 })) {
      checkLine(q[key], max, id + ' ' + key)
      assert.match(q[key], /[.!?]”?$/u, id + ' ' + q[key])
    }
    for (const part of q.choices) checkLine(part, q.order ? 16 : 25, id + ' ' + part)
    assert.deepEqual(JSON.parse(JSON.stringify(q)), q)
  }
})

function pairs(text) {
  const words = text.toLowerCase().match(/[a-z]+/gu)
  return new Set(words.slice(1).map((w, index) => words[index] + ' ' + w))
}

function overlap(left, right) {
  let matches = 0
  for (const pair of left) if (right.has(pair)) matches++
  return (2 * matches) / (left.size + right.size)
}

test('no cloned cases, repeated explanations or recycled passages from the atlas', () => {
  for (const field of ['text', 'hint', 'why']) {
    assert.equal(new Set(tasks.map(({ q }) => q[field])).size, tasks.length, field)
  }
  for (const { id, q } of tasks) {
    // This test also runs after compile. An appended case must occur at most once.
    const all = items[id].variants
    const base = all.filter((t) => t.text !== q.text)
    assert.ok(all.length - base.length <= 1, 'duplicated atlas case at ' + id)
    assert.ok(base.length >= 2, 'missing originals at ' + id)
    const old = base.concat(transfer(id).filter((other) => other.text !== q.text))
    for (const other of old) {
      assert.ok(overlap(pairs(q.text), pairs(other.text)) < 0.5, id + ' repeated phrasing at ' + q.text)
      if (q.order) assert.notEqual(solution(id, q), solution(id, other), 'repeated assembly at ' + id)
    }
  }
})

test('compiled cards match the authored cases and the original stories are preserved', () => {
  // Before the first build no transfer cases need be present. Reject partial or stale builds.
  const appended = tasks.some(({ id, q }) => items[id].variants.some((t) => t.text === q.text))
  const originals = new Set()
  for (const id of ids) {
    const variants = items[id].variants
    const cases = transfer(id)
    if (appended) {
      // Passage highlights are authored and checked separately from the question itself.
      const cards = variants.slice(-cases.length).map(({ evidence, audio, revision, ...card }) => card)
      assert.deepEqual(cards, cases, 'recompile station ' + id)
    }
    const base = appended ? variants.slice(0, -cases.length) : variants
    assert.ok(base.length >= 2, 'expected original versions at ' + id)
    for (const { text } of base) originals.add(text)
  }
  for (const { id, q } of tasks) assert.equal(originals.has(q.text), false, 'copied story at ' + id)
})
