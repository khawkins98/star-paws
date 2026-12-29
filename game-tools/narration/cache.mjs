import assert from 'node:assert/strict'
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { pack, packVersion, recordings } from './archive.mjs'

function save(folder, file, value) {
  writeFileSync(join(folder, file + '.json'), JSON.stringify(value, null, 2) + '\n')
}

export function prepare(lines, folder, fresh = false, root = 'godot') {
  const dest = join(folder, 'sentences')
  mkdirSync(dest, { recursive: true })
  const keys = Object.keys(lines)
  const target = (key) => join(dest, key + '.mp3')
  const version = packVersion(root)
  if (fresh) {
    assert.equal(readdirSync(dest).length, 0, 'Use --fresh with an empty sentences directory')
  } else {
    // An updated take on another branch can have the same script ID.
    // Always use the current checkout as the starting point.
    for (const [key, bytes] of recordings(keys, true, root)) writeFileSync(target(key), bytes)
  }
  const missing = Object.fromEntries(keys.filter((k) => !existsSync(target(k))).map((k) => [k, lines[k]]))
  save(folder, 'scripts', lines)
  save(folder, 'missing', missing)
  save(folder, 'base', version)
  return Object.keys(missing).length
}

export function finish(lines, folder, root = 'godot') {
  const read = (name) => JSON.parse(readFileSync(join(folder, name + '.json')))
  assert.equal(read('base'), packVersion(root), 'Voice packs changed. Run voice:scripts in a new cache')
  const saved = read('scripts')
  const keys = Object.keys(lines)
  assert.ok(
    Object.keys(saved).length === keys.length && keys.every((k) => saved[k] === lines[k]),
    'Script changed. Run voice:scripts again',
  )
  pack(keys, folder, root)
  save(folder, 'base', packVersion(root))
  save(folder, 'missing', {})
}
