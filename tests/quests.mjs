import { chromium } from 'playwright'
import { pathToFileURL } from 'node:url'
import assert from 'node:assert/strict'
import { maths } from '../src/data/maths.ts'
import { english } from '../src/data/english.ts'

const browser = await chromium.launch({ args: ['--disable-webgl'] })
const p = await browser.newPage({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true })
const errors = []
p.on('pageerror', (err) => errors.push(err.message))
// Exercise the offline decoder on older browsers without Uint8Array.fromBase64.
await p.addInitScript(() => {
  delete Uint8Array.fromBase64
})
await p.goto(pathToFileURL('dist/Star-Paws.html').href)
const tap = async (...ids) =>
  p.evaluate((list) => {
    for (const id of list) {
      const button = document.getElementById(id)
      if (!button || button.disabled) throw Error('Missing or disabled ' + id)
      button.click()
    }
  }, ids)
async function shot(name) {
  if (process.env.SHOTS) {
    await p.waitForTimeout(80)
    await p.screenshot({ path: process.env.SHOTS + '/' + name + '.jpg', quality: 82 })
  }
}
try {
  await tap('settings', 's-reduced', 'done', 'play')
  for (let track = 0; track < 2; track++) {
    await tap('book' + (track + 1))
    const get = track ? english : maths
    for (let n = 0; n < 27; n++) {
      if (n % 9 === 0) await tap('next')
      // The real-time steering paths are exercised separately in browser.mjs.
      if (n % 3 === 0) await tap('pause', 'skip')
      const q = get(n, 0)
      assert.equal(await p.locator('#challenge h2').textContent(), q.title)
      if (n === 0) {
        await tap('item1')
        assert.equal(await p.locator('#feedback').textContent(), q.hint)
        await tap('item2')
        assert.ok((await p.locator('#feedback').textContent()).includes('Tap “' + q.choices[0]))
      } else await tap('clue')
      assert.ok(
        await p.evaluate(() => document.querySelector('main').scrollWidth <= innerWidth),
        'overflow ' + q.title,
      )
      if ([2, 10, 16, 18, 22, 25].includes(n)) await shot('task' + track + '-' + n)
      if (q.order) {
        await tap('item1', 'undo')
        const ids = q.choices.map((_, j) => 'item' + j)
        await tap('item1', 'item0', ...ids.slice(2), 'send')
        await tap(...ids, 'send')
      } else await tap('item0')
      assert.ok((await p.locator('.solution').textContent()).includes(q.choices[0]))
      if (n === 2) {
        await p.reload()
        await tap('play')
        assert.equal(await p.locator('#challenge h2').textContent(), q.title)
      }
      await tap('next')
      if (n % 9 === 8) {
        await shot('outro' + track + '-' + n)
        await tap('next')
        console.log(q.title, 'complete')
      }
    }
    await tap('method0', 'map')
    await tap('book' + (track + 1), 'next', 'pause', 'skip')
    assert.equal(await p.locator('.source p').textContent(), get(0, 1).text)
    await tap('pause', 'exit', 'map')
  }
  await tap('quick', 'path02')
  await shot('short')
  await tap('home', 'home', 'settings', 'guide')
  assert.equal(await p.locator('details li').count(), 54)
  assert.deepEqual(errors, [])
  console.log(
    'Both adventures passed. Verified 54 solves, retry, hints, saved progress, replay variants and chapter endings.',
  )
} finally {
  await browser.close()
}
