// The shipped game reads the compiled bank locally, including offline on Windows.
import assert from 'node:assert/strict'
import { copyFile, mkdir, writeFile } from 'node:fs/promises'
import { makeBank } from '../question-bank/compile.mjs'
import { rescue } from './rescue.mjs'
import { atlas } from './atlas.mjs'
import { topics } from './topics.mjs'
import { transfer } from './transfer/english.mjs'
import { evidence } from './evidence/index.mjs'
import { varyDistractors } from './audit/distractors.mjs'
import { maths } from '../src/data/maths.ts'
import { english } from '../src/data/english.ts'
import { voyage, isReading } from '../src/data/voyage/index.ts'
import { dialogue, paints } from '../src/data/missions.ts'
const books = atlas()
const items = []
const counts = []
for (let episode = 0; episode < 6; episode++) {
  let count = 0
  for (let index = 0; index < 27; index++) {
    const reading = episode === 2 || (episode >= 3 && isReading(episode, index))
    const get = episode < 3 ? [rescue, maths, english][episode] : (n, s) => voyage(episode, n, s)
    const { title, skill } = get(index, 0)
    const variants = []
    const seen = new Set()
    for (let seed = 0; seed < 64; seed++) {
      const q = get(index, seed)
      assert.equal(q.title, title)
      assert.equal(q.skill, skill)
      const { text, ask, hint, why, choices, visual, order, cue } = q
      const code = JSON.stringify([text, ask, choices, visual])
      if (seen.has(code)) continue
      seen.add(code)
      assert.equal(new Set(choices).size, choices.length)
      assert.ok(choices.length && choices.length <= 7)
      assert.ok(text && ask && hint && why)
      variants.push({
        text,
        ask,
        hint,
        why,
        choices,
        ...(visual ? { visual } : {}),
        ...(order ? { order: true } : {}),
        ...(cue ? { cue } : {}),
      })
    }
    if (reading) {
      const next = transfer(items.length)
      assert.equal(next.length, 2)
      for (const q of next) {
        assert.ok(!variants.some((first) => q.text === first.text))
        assert.equal(!!q.order, !!variants[0].order)
        assert.ok(q.text && q.ask && q.why && q.hint)
        assert.equal(q.choices.length, new Set(q.choices).size)
        variants.push(q)
      }
      for (const [seed, q] of variants.entries()) {
        const spans = evidence(items.length, seed, q)
        if (spans.length) q.evidence = spans
      }
    }
    assert.ok(variants.length >= 2)
    count += variants.length
    items.push({
      episode,
      index,
      title,
      skill,
      reading,
      variants: reading ? variants : varyDistractors(items.length, variants),
    })
  }
  counts.push(count)
}
assert.equal(items.length, 162)
console.log(
  counts,
  items.length,
  'stations,',
  items.reduce((sum, t) => sum + t.variants.length, 0),
  'variants,',
  items.filter((t) => t.reading).length,
  'English stations',
)
assert.deepEqual(
  topics.flatMap((t) => t.ids).sort((a, b) => a - b),
  items.map((_, i) => i),
)
// Open a relevant physical model without guessing at words in the passage.
const toolForShelf = [
  'groups',
  'groups',
  'blocks',
  'blocks',
  'groups',
  'fractions',
  'clock',
  'line',
  'groups',
]
const exceptions = new Map([
  ...[5, 14, 23, 29, 33, 83, 85, 143, 156].map((id) => [id, 'line']),
  ...[41, 89, 139].map((id) => [id, 'groups']),
  ...[50, 51].map((id) => [id, 'coins']),
])
for (const [index, t] of topics.entries()) {
  for (const id of t.ids) {
    assert.equal(t.reading, items[id].reading, String(id))
    if (t.reading) continue
    const tool = exceptions.get(id) ?? toolForShelf[index]
    assert.ok(tool, `Choose a maths tool for ${id}`)
    items[id].tool = tool
  }
}
const bank = makeBank(items, topics)
for (const station of bank.stations) items[station.id].level = station.level
const atlasData = { books, items, dialogue, paints, topics }
await writeFile('godot/data/atlas.json', JSON.stringify(atlasData) + '\n')
await mkdir('releases/questions', { recursive: true })
await writeFile('releases/questions/bank.json', JSON.stringify(bank, null, 2) + '\n')
for (const name of ['practice.mjs', 'README.md']) {
  await copyFile('question-bank/' + name, 'releases/questions/' + name)
}
