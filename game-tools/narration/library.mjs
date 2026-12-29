// The portable bank uses ordinary MP3s. No dependency on the Godot importer,
// the recording toolchain, or the game-specific packed files.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { copyFileSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { transcripts } from './lessons.mjs'
import { letters, stepKeys } from './segments.mjs'

import { recordings } from './archive.mjs'

export function exportAudio(bank, folder) {
  const version = createHash('sha256')
  const dest = join(folder, 'audio')
  mkdirSync(dest, { recursive: true })
  const clips = {}
  const wanted = new Set(Object.values(stepKeys).map((id) => id.slice(5)))
  for (const s of bank.stations) {
    for (const q of s.questions) {
      for (const key of Object.values(q.audio).flat()) {
        if (key.startsWith('read-')) wanted.add(key.slice(5))
        else clips[key] ??= { file: 'audio/' + key + '.mp3', text: transcripts[key] }
      }
    }
  }
  for (const [key, text] of Object.entries(transcripts)) {
    if (key.startsWith('fold-')) clips[key] = { file: 'audio/' + key + '.mp3', text }
  }
  for (const [key, { file, text }] of Object.entries(clips)) {
    assert.ok(text)
    copyFileSync('godot/assets/audio/lessons/' + key + '.mp3', join(folder, file))
    version.update(readFileSync(join(folder, file)))
  }
  // Check that all of Mallow’s branches exist, without exporting them.
  for (const [, bytes] of recordings(letters.flat().map((key) => key.slice(5)))) assert.ok(bytes.length)
  for (const [key, mp3] of recordings(wanted)) {
    const file = 'audio/read-' + key + '.mp3'
    writeFileSync(join(folder, file), mp3)
    version.update(mp3)
    clips['read-' + key] = { file }
  }
  // Letter animation and the MP3 must always be updated together.
  const timings = JSON.parse(readFileSync('godot/puzzles/pip/spell/cues.json', 'utf8'))
  const words = {}
  for (const [word, starts] of Object.entries(timings)) {
    const name = word.replace('’', '') + '.mp3'
    const file = 'audio/spell-' + name
    copyFileSync('godot/assets/audio/words/' + name, join(folder, file))
    version.update(readFileSync(join(folder, file)))
    words[word] = { file, starts }
  }
  bank.narration = { clips, words, steps: stepKeys }
  // Include alternate takes and support corrections without invalidating a
  // learner's question IDs. Derive this before adding the version itself.
  const { contentVersion, ...body } = bank
  bank.contentVersion = version.update(JSON.stringify(body)).digest('hex').slice(0, 16)
}
