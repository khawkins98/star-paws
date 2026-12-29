import assert from 'node:assert/strict'
import { maths } from './maths.mjs'
import { english } from './english.mjs'
import { club } from './club.mjs'
import { guides, sounds } from './guides.mjs'
import { readingRoles, segments } from './segments.mjs'
import { spellingFrame } from './spelling.mjs'

// Each role has either a transcript or an explicit link to a shared recording.
const roles = ['ask', 'help', 'example']
export const transcripts = { ...guides, ...club }
const lessons = new Map()
for (const set of [...maths, ...english]) {
  const keys = roles.map((role) => {
    const shared = set.shared?.[role]
    assert.ok(Boolean(set[role]) !== Boolean(shared), 'Expected one source for ' + set.key + '-' + role)
    if (shared) return shared
    const key = set.key + '-' + role
    assert.ok(!(key in transcripts), 'Duplicate recording ' + key)
    transcripts[key] = set[role]
    return key
  })
  for (const id of set.ids) {
    assert(!lessons.has(id), 'Two scripts for station ' + id)
    lessons.set(id, { set, keys })
  }
}

export function assignAudio(items) {
  assert.equal(lessons.size, items.length)
  for (const [id, item] of items.entries()) {
    const { set, keys } = lessons.get(id)
    assert.equal(item.reading, english.includes(set))
    for (const q of item.variants) {
      const audio = {}
      for (const role of readingRoles) {
        const parts = segments(id, item, q, role)
        if (parts.length) audio[role] = 'read-' + parts.map(([k]) => k).join('-')
      }
      for (const [i, role] of roles.entries()) {
        const key = keys[i]
        assert.ok(transcripts[key], key)
        audio[role] = key
        audio[role + '_text'] = transcripts[key]
      }
      if (set.transfer) audio.transfer = set.transfer
      if (audio.completed) {
        audio.frame = spellingFrame(id, q)
        const word = q.choices[0].toLowerCase()
        const blend = Object.keys(sounds).find((key) => sounds[key][0].includes(word))
        assert.ok(blend, word)
        audio.blend = 'blend-' + blend
        if (['see', 'sea'].includes(word)) audio.contrast = 'tip-' + word
        // Model a different word on the example screen.
        if (word === 'quiet' || word === 'babies') {
          audio.example = word === 'quiet' ? 'blend-whisper' : 'blend-cities'
          audio.example_text = transcripts[audio.example]
        }
      }
      q.audio = audio
    }
  }
}
