import { test } from 'node:test'
import assert from 'node:assert/strict'
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { tmpdir } from 'node:os'
import { finish, prepare } from '../game-tools/narration/cache.mjs'
import { checkFrames, packVersion, recordings } from '../game-tools/narration/archive.mjs'
import { publish } from '../game-tools/publish.mjs'

const key = '0123456789abcdef'
const script = { [key]: 'Example.' }
// Synthetic 48 kbps frame headers. Godot checks the real MP3 decodes separately.
function sample(value) {
  const b = Buffer.alloc(1440, value)
  for (let i = 0; i < b.length; i += 144) b.writeUInt32BE(0xfff364c0, i)
  return b
}
function work(t) {
  const dir = mkdtempSync(join(tmpdir(), 'star-paws-archive-'))
  t.after(() => rmSync(dir, { recursive: true, force: true }))
  return dir
}
const path = (cache) => join(cache, 'sentences', key + '.mp3')

test('a different checkout or a changed script cannot silently replace a corrected take', (t) => {
  const root = work(t),
    first = work(t),
    second = work(t)
  assert.equal(prepare(script, first, false, root), 1)
  assert.deepEqual(JSON.parse(readFileSync(join(first, 'missing.json'))), script)
  assert.throws(() => finish(script, first, root), /Missing recording 0123456789abcdef.*voice:map/)
  writeFileSync(path(first), sample(1))
  finish(script, first, root)
  assert.equal(prepare(script, second, false, root), 0)
  assert.deepEqual(readFileSync(path(second)), sample(1))
  writeFileSync(path(first), sample(2))
  finish(script, first, root)
  assert.throws(() => finish(script, second, root), /packs changed/)
  assert.throws(() => prepare(script, second, true, root), /empty/)
  assert.equal(prepare(script, second, false, root), 0)
  assert.deepEqual(readFileSync(path(second)), sample(2))
  assert.throws(() => finish({ ...script, other: 'New.' }, second, root), /Script changed/)
  assert.equal(prepare(script, work(t), true, root), 1)
})

test('incomplete frames, wrong headers and a valid frame from the wrong clip are rejected', (t) => {
  const root = work(t),
    cache = work(t)
  prepare(script, cache, false, root)
  writeFileSync(path(cache), sample(3))
  finish(script, cache, root)
  const before = packVersion(root)
  const bad = sample(3)
  bad[3] = 0
  assert.throws(() => checkFrames(bad, key), /Bad frame/)
  writeFileSync(path(cache), bad.subarray(2))
  assert.throws(() => finish(script, cache, root), /frame length/)
  assert.equal(before, packVersion(root))
  assert.deepEqual([...recordings([key], false, root)], [[key, sample(3)]])
  writeFileSync(join(root, 'assets/readings/0.pvoice'), sample(5))
  assert.throws(() => [...recordings([key], false, root)], /bytes have changed/)
  assert.throws(() => [...recordings(['unknown'], false, root)], /No audio/)
})

test('a late publication failure restores every previous output', (t) => {
  const root = work(t)
  const a = join(root, 'a'),
    b = join(root, 'b')
  writeFileSync(a, 'old a')
  writeFileSync(b, 'old b')
  assert.throws(
    () =>
      publish(root, (stage) => {
        writeFileSync(join(stage, 'a'), 'new a')
        return [
          ['a', a],
          ['b', b],
        ]
      }),
    /ENOENT/,
  )
  assert.equal(readFileSync(a, 'utf8'), 'old a')
  assert.equal(readFileSync(b, 'utf8'), 'old b')
})
