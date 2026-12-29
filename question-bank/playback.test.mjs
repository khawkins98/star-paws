import assert from 'node:assert/strict'
import { test } from 'node:test'
import { createReader } from './playback.mjs'

const bank = {
  narration: {
    clips: {
      first: { file: 'audio/read-ab.mp3' },
      last: { file: 'audio/read-cd.mp3' },
      pip: { file: 'audio/groups-ask.mp3' },
    },
  },
}
const question = { audio: { read: ['first', 'last'], ask: ['pip'] } }

function setup(onPlay) {
  const players = []
  const played = []
  const base = new URL('file:///game%20files/questions/')
  const reader = createReader(bank, {
    base,
    createAudio() {
      const audio = {
        paused: false,
        play() {
          played.push(this.src)
          return onPlay?.()
        },
        pause() {
          this.paused = true
        },
      }
      players.push(audio)
      return audio
    },
  })
  return { reader, players, played }
}

test('starts immediately, waits for each end event and resolves paths beside the bank', async () => {
  const { reader, players, played } = setup()
  const done = reader.play(question)
  assert.deepEqual(played, ['file:///game%20files/questions/audio/read-ab.mp3'])
  const [audio] = players
  audio.onended()
  assert.equal(played[1], 'file:///game%20files/questions/audio/read-cd.mp3')
  assert.equal(players.length, 1)
  audio.onended()
  assert.equal(await done, 'ended')
  assert.equal(audio.onended, null)
  assert.equal(audio.onerror, null)
  assert.deepEqual(question.audio.read, ['first', 'last'])
})

test('changing roles or leaving a card stops the whole queue, even with a pending play request', async () => {
  const pending = Promise.withResolvers()
  const { reader, players, played } = setup(() => pending.promise)
  const old = reader.play(question)
  const lateEnd = players[0].onended
  const current = reader.play(question, 'ask')
  assert.equal(await old, 'stopped')
  assert.ok(players[0].paused)
  assert.ok(played[1].endsWith('/audio/groups-ask.mp3'))
  lateEnd()
  assert.equal(played.length, 2)
  assert.ok(!players[1].paused)
  reader.stop()
  reader.stop()
  pending.reject(new Error('interrupted by pause'))
  assert.equal(await current, 'stopped')
  assert.ok(players[1].paused)
})

test('a late rejection for the first sentence cannot cancel the next one', async () => {
  const pending = Promise.withResolvers()
  const { reader, players, played } = setup(() => (played.length === 1 ? pending.promise : Promise.resolve()))
  const done = reader.play(question)
  players[0].onended()
  pending.reject(new Error('source changed'))
  await Promise.resolve()
  players[0].onended()
  assert.equal(await done, 'ended')
})

test('blocked playback can be tried again and a media failure stops before the next sentence', async () => {
  const denied = new DOMException('Gesture required', 'NotAllowedError')
  const { reader, players, played } = setup(() =>
    played.length === 1 ? Promise.reject(denied) : Promise.resolve(),
  )
  assert.equal(await reader.play(question), 'blocked')
  const retry = reader.play(question)
  players[1].onerror()
  assert.equal(await retry, 'error')
  assert.ok(players[1].paused)
  assert.equal(played.length, 2)
  const sync = setup(() => {
    throw denied
  })
  assert.equal(await sync.reader.play(question), 'blocked')
})

test('absent roles, broken references and off-package files stay silent', async () => {
  const { reader, played } = setup()
  assert.equal(await reader.play(question, 'completed'), 'unavailable')
  assert.equal(await reader.play({ audio: { read: ['first', 'missing'] } }), 'error')
  assert.deepEqual(played, [])
  const invalid = { narration: { clips: { pip: { file: 'https://example.invalid/audio.mp3' } } } }
  const local = createReader(invalid, { createAudio: () => ({ play: () => played.push(1), pause() {} }) })
  assert.equal(await local.play(question, 'ask'), 'error')
  assert.deepEqual(played, [])
})
