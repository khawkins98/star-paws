import { recordings } from './practice.mjs'

// Keep one reader per game. Each request replaces the whole previous playlist.
export function createReader(bank, { base = import.meta.url, createAudio = () => new Audio() } = {}) {
  let active

  function stop() {
    active?.('stopped')
  }

  function play(question, role = 'read') {
    stop()
    return new Promise((resolve) => {
      let clips
      let audio

      function finish(status) {
        if (active !== finish) return
        active = null
        if (audio) {
          audio.onended = audio.onerror = null
          audio.pause()
        }
        resolve(status)
      }

      function advance() {
        if (active !== finish) return
        const clip = clips.shift()
        if (!clip) return finish('ended')
        // A pending play() can reject after a stop or source change.
        function failed(error) {
          if (audio.onerror === failed) finish(error?.name === 'NotAllowedError' ? 'blocked' : 'error')
        }
        audio.onerror = failed
        try {
          if (!/^audio\/[a-z0-9-]+\.mp3$/.test(clip.file)) return finish('error')
          audio.src = new URL(clip.file, base).href
          Promise.resolve(audio.play()).catch(failed)
        } catch (error) {
          failed(error)
        }
      }

      active = finish
      try {
        clips = recordings(bank, question, role)
        if (!clips.length) return finish('unavailable')
        // Start inside the button gesture. Reuse this element for later sentences.
        audio = createAudio()
        audio.onended = advance
        advance()
      } catch {
        finish('error')
      }
    })
  }
  return { play, stop }
}
