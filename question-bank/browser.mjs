// Optional integration test. Serve the published directory in isolation
// and use real audio playback events in a fresh browser context.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { chromium } from 'playwright'
import { preview } from 'vite'

const folder = resolve(process.argv[2] ?? 'releases/questions')
const bank = JSON.parse(readFileSync(join(folder, 'bank.json')))
const cards = bank.stations.filter((s) => s.topic === 'spelling').flatMap((s) => s.questions)
const browser = await chromium.launch()
const server = await preview({
  configFile: false,
  appType: 'mpa',
  build: { outDir: folder },
  preview: { host: '127.0.0.1', port: 0 },
})
try {
  const page = await browser.newPage({ viewport: { width: 375, height: 720 } })
  page.setDefaultTimeout(7000)
  const errors = []
  page.on('pageerror', (err) => errors.push(err.message))
  await page.addInitScript(() => {
    window.tracks = []
    const play = HTMLMediaElement.prototype.play
    HTMLMediaElement.prototype.play = function () {
      this.addEventListener('playing', () => window.tracks.push(new URL(this.currentSrc).pathname), {
        once: true,
      })
      return play.call(this)
    }
  })
  await page.goto(server.resolvedUrls.local[0] + 'example.html')
  const listen = page.locator('#listen')
  const choices = page.locator('#choices button')
  const next = page.locator('#next')
  const seen = new Set()
  async function hear(button, q, role) {
    await page.evaluate(() => (window.tracks.length = 0))
    await button.click()
    const file = bank.narration.clips[q.audio[role][0]].file
    await page.waitForFunction((path) => window.tracks.includes(path), '/' + file)
  }
  for (const _ of cards) {
    await choices.first().waitFor()
    const prompt = await page.locator('#prompt').textContent()
    const q = cards.find((card) => card.prompt.text === prompt)
    assert.ok(q && !seen.has(q.id), prompt)
    seen.add(q.id)
    assert.equal(await listen.textContent(), 'Read to me')
    const options = await choices.allTextContents()
    const index = options.indexOf(q.response.answer)
    assert.ok(index >= 0)
    if (seen.size === 1) {
      await hear(listen, q, 'read')
      await page.locator('#stop').click()
      assert.equal(await page.locator('#stop').isDisabled(), true)
      await hear(choices.nth((index + 1) % options.length), q, 'hint')
      assert.equal(await page.locator('#feedback').textContent(), q.support.hint)
      assert.deepEqual(await choices.allTextContents(), options)
    }
    await hear(choices.nth(index), q, 'why')
    assert.equal(await page.locator('#prompt').textContent(), q.support.completed)
    assert.equal(await page.locator('#feedback').textContent(), q.support.explanation)
    assert.equal(await listen.textContent(), 'Read it back')
    await hear(listen, q, 'completed')
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    await next.click()
  }
  assert.equal(await next.textContent(), 'Play again')
  await next.click()
  await choices.first().waitFor()
  assert.deepEqual(errors, [])
  console.log('Playback, retry, filled sentence and restart checked for', seen.size, 'cards')
} finally {
  await browser.close()
  await server.close()
}
