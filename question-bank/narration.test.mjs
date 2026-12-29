import assert from 'node:assert/strict'
import { test } from 'node:test'
import { readFileSync, mkdtempSync, rmSync, statSync } from 'node:fs'
import { join } from 'node:path'
import { tmpdir } from 'node:os'
import { makeBank } from './compile.mjs'
import { recordings, present } from './practice.mjs'
import { content } from '../game-tools/content.mjs'
import { assignAudio, transcripts } from '../game-tools/narration/lessons.mjs'
import { exportAudio } from '../game-tools/narration/library.mjs'
import { reading } from '../game-tools/narration/read.mjs'
import { supportLines } from '../game-tools/narration/support.mjs'
import { scripts } from '../game-tools/narration/segments.mjs'

const read = (file) => JSON.parse(readFileSync(file, 'utf8'))
const { items, topics } = content()
assignAudio(items)
const bank = makeBank(items, topics)

test('spoken prompts retain the quantities and preserve spelling gaps until completion', () => {
  const script = reading(0, { text: 'At 5:05, pay £1 for 2 m and 20p for 15 cm.', ask: 'What is 4 × 3?' })
  assert.equal(
    script,
    'At five oh five, pay one pound for two metres and twenty pence for fifteen centimetres. What is four times three?',
  )
  assert.deepEqual(supportLines(95, { why: '4/8 = 2/4. Both are 1/2.' }, 'why'), [
    'Four eighths equals two quarters.',
    'Both are one half.',
  ])
  const { variants } = items[111]
  const see = variants[0]
  assert.match(reading(111, see), /Can I blank your wing/)
  assert.match(supportLines(111, see, 'why').join(' '), /S, E, E.*S, E, A/)
  assert.equal(see.audio.frame, 'Can I ___ your wing?')
  assert.equal(see.audio.blend, items[148].variants[0].audio.blend)
  assert.notEqual(see.audio.contrast, items[148].variants[0].audio.contrast)
  for (const line of Object.values(scripts(items))) {
    assert.ok(line.length && !/[0-9_£×=÷−→]|undefined/.test(line), line)
  }
})

test('the checked-in atlas has the current narration for every card', () => {
  const atlas = read('godot/data/atlas.json')
  for (const [i, item] of items.entries()) {
    for (const [j, q] of item.variants.entries()) {
      assert.deepEqual(atlas.items[i].variants[j].audio, q.audio, i + '/' + j)
    }
  }
  for (const key of Object.keys(transcripts))
    assert.ok(statSync('godot/assets/audio/lessons/' + key + '.mp3').size > 1024, key)
})

test('standalone export resolves every role and letter timing, including answers kept off the player card', () => {
  const dest = mkdtempSync(join(tmpdir(), 'star-paws-voice-'))
  try {
    exportAudio(bank, dest)
    let spelling = 0
    const used = new Set()
    for (const s of bank.stations)
      for (const q of s.questions) {
        const shown = present(q)
        for (const field of ['audio', 'support', 'completed', 'hint', 'why']) assert.ok(!(field in shown))
        for (const role of ['read', 'ask', 'help', 'example', 'hint', 'why']) {
          const clips = recordings(bank, q, role)
          assert.ok(clips.length && clips.every((clip) => clip.file), q.id)
          if (['ask', 'help', 'example'].includes(role))
            assert.equal(clips[0].text, items[s.id].variants[q.variant].audio[role + '_text'])
          for (const clip of clips) used.add(clip.file)
        }
        if (q.audio.blend) {
          spelling++
          assert.ok(!q.support.completed.includes('___'))
          assert.ok(recordings(bank, q, 'completed').length)
        } else assert.deepEqual(recordings(bank, q, 'completed'), [])
        for (const role of Object.keys(q.audio)) assert.ok(recordings(bank, q, role).length)
      }
    assert.equal(spelling, 31)
    assert.ok(used.size > 2000)
    assert.equal(Object.keys(bank.narration.words).length, 32)
    for (const [word, { starts }] of Object.entries(bank.narration.words)) {
      assert.equal(starts.length, word.length)
      assert.ok(starts.every((t, i) => t > (starts[i - 1] ?? 0)))
    }
    for (const list of [bank.narration.clips, bank.narration.words]) {
      for (const { file } of Object.values(list))
        assert.ok(/^audio\/[a-z0-9-]+\.mp3$/.test(file) && statSync(join(dest, file)).size > 1024, file)
    }
    assert.deepEqual(recordings({ schemaVersion: 1 }, {}), [])
  } finally {
    rmSync(dest, { recursive: true, force: true })
  }
})
