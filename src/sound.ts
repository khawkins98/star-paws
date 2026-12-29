import { asset } from './asset'
import { state } from './save'
let ctx: AudioContext | undefined
let active = false
const voice = new Audio()
const tracks = [new Audio(), new Audio()]
let index = 0,
  line = 0,
  paused = false
let fade = 0
function mix() {
  const target =
    state.sound && state.music && !document.hidden && active
      ? paused
        ? 0.12
        : !voice.paused
          ? 0.105
          : 0.29
      : 0
  cancelAnimationFrame(fade)
  function tick() {
    let moving = false
    tracks.forEach((t, i) => {
      const vol = i === index ? target : 0
      const diff = vol - t.volume
      if (Math.abs(diff) < 0.015) {
        t.volume = vol
        if (!vol) t.pause()
      } else {
        t.volume += Math.sign(diff) * 0.015
        moving = true
      }
    })
    if (moving) fade = requestAnimationFrame(tick)
  }
  if (target) {
    const t = tracks[index]
    if (!t.src) {
      t.src = asset('/audio/' + (index ? 'flight' : 'theme') + '.mp3')
      t.loop = true
      t.volume = 0
    }
    if (t.paused) void t.play().catch(() => {})
  }
  tick()
}
voice.onplaying = voice.onended = voice.onpause = mix
export function unlock() {
  active = true
  if (window.AudioContext && state.sound) {
    ctx ??= new AudioContext()
    if (ctx.state === 'suspended') void ctx.resume()
  }
  mix()
}
export function refreshAudio() {
  if (!state.sound || !state.voice) voice.pause()
  if (!state.sound || !state.music)
    tracks.forEach((t) => {
      t.volume = 0
      t.pause()
    })
  mix()
}
export function music(flight = false) {
  index = Number(flight)
  mix()
}
export function speak(n = 0) {
  line = n
  voice.pause()
  if (n && state.sound && state.voice) {
    voice.src = asset('/audio/pip/' + n + '.mp3')
    if (!paused) void voice.play().catch(() => {})
  }
  mix()
}
export function replay() {
  speak(line)
}
let interrupted = false
export function pauseAudio(p: boolean) {
  if (paused === p) return
  paused = p
  if (p) {
    interrupted = !voice.paused
    voice.pause()
  } else if (interrupted && line && state.voice && state.sound) void voice.play().catch(() => {})
  mix()
}
// Short synthetic UI transients, pitched glides and a filtered turbine burst.
export function chirp(hz = 560, end = 890, length = 0.13, gain = 0.085) {
  if (!state.effects || !state.sound || !ctx) return
  const now = ctx.currentTime,
    osc = ctx.createOscillator(),
    amp = ctx.createGain()
  osc.type = 'sine'
  osc.frequency.setValueAtTime(hz, now)
  osc.frequency.exponentialRampToValueAtTime(end, now + length * 0.64)
  amp.gain.setValueAtTime(0.0001, now)
  amp.gain.exponentialRampToValueAtTime(gain, now + 0.009)
  amp.gain.exponentialRampToValueAtTime(0.0001, now + length)
  osc.connect(amp).connect(ctx.destination)
  osc.start()
  osc.stop(now + length)
}
export function boost() {
  if (!ctx || !state.sound || !state.effects) return
  const now = ctx.currentTime,
    src = ctx.createBufferSource(),
    bp = ctx.createBiquadFilter(),
    amp = ctx.createGain()
  src.buffer = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate)
  const a = src.buffer.getChannelData(0)
  for (let i = 0; i < a.length; i++) a[i] = Math.random() * 2 - 1
  bp.type = 'bandpass'
  bp.frequency.setValueAtTime(220, now)
  bp.frequency.exponentialRampToValueAtTime(2500, now + 0.28)
  bp.frequency.exponentialRampToValueAtTime(160, now + 1)
  amp.gain.setValueAtTime(0, now)
  amp.gain.linearRampToValueAtTime(0.17, now + 0.14)
  amp.gain.linearRampToValueAtTime(0, now + 1)
  src.connect(bp).connect(amp).connect(ctx.destination)
  src.start()
  chirp(90, 530, 0.65, 0.1)
}
export function narrationTime() {
  return state.sound && state.voice && !voice.error ? voice.currentTime : null
}
