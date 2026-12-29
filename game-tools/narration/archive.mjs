import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { publish } from '../publish.mjs'

const manifest = 'data/readings.json'
const fileFor = (id) => join('assets/readings', id[0] + '.pvoice')
const digest = (bytes) => createHash('sha256').update(bytes).digest('hex')

export function packVersion(root = 'godot') {
  const path = join(root, manifest)
  return existsSync(path) ? digest(readFileSync(path)) : null
}

// A 48 kbps mono MPEG-2 Layer III frame at 24 kHz takes 144 bytes.
// Keep complete frames, without tags between sentences. Validate both ends
// of the pipeline so swapping in an ordinary tagged MP3 fails at build time.
export function checkFrames(bytes, id) {
  assert.ok(bytes.length >= 1440 && bytes.length % 144 === 0, 'Invalid frame length for ' + id)
  for (let i = 0; i < bytes.length; i += 144) {
    if (bytes.readUInt32BE(i) >>> 8 !== 0xfff364 || bytes[i + 3] >> 6 !== 3)
      throw new Error('Bad frame in ' + id + ' at byte ' + i)
  }
  return bytes
}

// Iterate in prefix order. A caller never needs all the clips in memory.
export function* recordings(keys, optional = false, root = 'godot') {
  if (optional && !existsSync(join(root, manifest))) return
  const index = JSON.parse(readFileSync(join(root, manifest)))
  let prefix = ''
  let bytes
  for (const id of [...keys].sort()) {
    if (!index[id] && optional) continue
    assert.ok(index[id], 'No audio for ' + id + '. See game-tools/narration/README.md')
    if (prefix !== id[0]) {
      prefix = id[0]
      bytes = readFileSync(join(root, fileFor(id)))
    }
    const [offset, length, checksum] = index[id]
    assert.ok(
      Number.isInteger(offset) && Number.isInteger(length) && offset >= 0 && offset + length <= bytes.length,
      id,
    )
    const clip = checkFrames(bytes.subarray(offset, offset + length), id)
    assert.equal(digest(clip), checksum, 'Recording bytes have changed for ' + id)
    yield [id, clip]
  }
}

export function pack(keys, cache, root = 'godot') {
  const sorted = [...keys].sort()
  const source = (key) => join(cache, 'sentences', key + '.mp3')
  publish(root, (stage) => {
    const index = {}
    const outputs = []
    mkdirSync(join(stage, 'assets/readings'), { recursive: true })
    mkdirSync(join(stage, 'data'))
    for (const prefix of '0123456789abcdef') {
      const chunks = []
      let offset = 0
      for (const key of sorted.filter((id) => id.startsWith(prefix))) {
        if (!existsSync(source(key))) {
          throw new Error(
            'Missing recording ' +
              key +
              '. See game-tools/narration/README.md. ' +
              'For a question, run npm run voice:map -- read-' +
              key,
          )
        }
        const buf = checkFrames(readFileSync(source(key)), key)
        chunks.push(buf)
        index[key] = [offset, buf.length, digest(buf)]
        offset += buf.length
      }
      const name = fileFor(prefix)
      writeFileSync(join(stage, name), Buffer.concat(chunks))
      outputs.push([name, join(root, name)])
    }
    writeFileSync(join(stage, manifest), JSON.stringify(index) + '\n')
    // Verify the exact on-disk files before replacing the active ones.
    for (const [, bytes] of recordings(sorted, false, stage)) assert.ok(bytes.length)
    outputs.push([manifest, join(root, manifest)])
    return outputs
  })
}
