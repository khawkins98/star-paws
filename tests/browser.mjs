// End-to-end smoke test against the portable build. No dev server or remote requests.
import assert from 'node:assert/strict'
import { chromium } from 'playwright'
import { pathToFileURL } from 'node:url'
const browser = await chromium.launch({
  args: process.env.WEBGL ? ['--enable-unsafe-swiftshader'] : ['--disable-webgl'],
})
const page = await browser.newPage({ viewport: { width: 768, height: 1024 }, hasTouch: true, isMobile: true })
const errors = []
page.on('pageerror', (err) => errors.push(err.message))
page.on('request', (req) => {
  if (/^https?:/.test(req.url())) errors.push(req.url())
})
await page.addInitScript(() => {
  window.audioUrls = 0
  const createUrl = URL.createObjectURL
  URL.createObjectURL = (blob) => {
    if (blob.type.startsWith('audio/')) window.audioUrls++
    return createUrl.call(URL, blob)
  }
  window.clips = []
  const AudioClass = window.Audio
  window.Audio = class extends AudioClass {
    constructor(...args) {
      super(...args)
      window.clips.push(this)
    }
  }
})
const $ = (id) => page.locator('#' + id)
const tap = async (...ids) => {
  for (const id of ids) await $(id).tap()
}
const shot = async (label) => {
  if (process.env.SHOTS)
    await page.screenshot({ path: process.env.SHOTS + '/' + label + '.jpg', quality: 84 })
}
const checkWidth = async () => {
  const overflow = await page.evaluate(() => document.querySelector('main').scrollWidth - innerWidth)
  assert.ok(overflow <= 1, 'horizontal overflow ' + overflow)
}
try {
  await page.goto(pathToFileURL('dist/Star-Paws.html').href)
  assert.equal(await page.evaluate(() => window.audioUrls), 0, 'title should not unpack audio')
  await tap('play', 'book0')
  await page.waitForFunction(() => window.clips[0].currentTime > 0.25 && window.clips[1].currentTime > 0.1)
  assert.equal(await page.evaluate(() => window.audioUrls), 2, 'only the theme and opening cue')
  await shot('intro')
  await tap('next', 'next')
  await page.waitForFunction(() => Number(document.getElementById('amount')?.textContent) > 0)
  assert.equal(
    await page.evaluate(() => !!document.querySelector('#air canvas').getContext('webgl2')),
    !!process.env.WEBGL,
  )
  const firstCanvas = await page.locator('#air canvas').elementHandle()
  await tap('pause')
  const progress = await $('progress').getAttribute('style')
  assert.match(progress, /scaleX/)
  assert.equal(await $('progress').evaluate((bar) => bar.style.width), '')
  await page.waitForTimeout(300)
  assert.equal(await $('progress').getAttribute('style'), progress)
  await tap('settings', 's-reduced', 'done', 'resume')
  await tap('pause', 'skip')
  const count = await page.evaluate(() => Number(JSON.parse(localStorage['star-paws.v1']).sparks))
  assert.ok(count > 0)
  for (const [step, answer] of [6, 8, 5, 20, 3, 25, 40, 4, 50].entries()) {
    if (step > 0) {
      await $('air').locator('canvas').waitFor()
      assert.ok(Number(await $('amount').textContent()) >= count)
      if (step === 1) {
        if (process.env.WEBGL)
          assert.ok(await firstCanvas.evaluate((canvas) => canvas === document.querySelector('#air canvas')))
        await tap('magnet')
        assert.ok(await $('magnet').isDisabled())
      }
      await tap('pause', 'skip')
    }
    if (step % 3 === 0) {
      await checkWidth()
      await tap('next')
    }
    await checkWidth()
    if (step === 0) {
      await tap('answer5', 'pod1', 'pod2')
      assert.equal(await $('hint').textContent(), '2 + 2 + 2 = 6')
      await shot('corrected')
    }
    const target = { 2: 10, 4: 15, 7: 20 }[step]
    if (target) {
      assert.equal(await $('question').textContent(), `How many pods make ${target} cells?`)
      assert.equal(await $('readout').textContent(), `0 pods · 0 of ${target} cells`)
      await tap('pod0')
      assert.match(await $('readout').textContent(), /1 pod/)
      await tap('charge')
      assert.match(await $('readout').textContent(), /Add a pod/)
      await tap('plus')
      assert.match(await $('readout').textContent(), /cells to go/)
      assert.match(await $('hint').textContent(), /cells per pod/)
      for (let i = 2; i < answer; i++) await tap('plus')
      if (step === 4) {
        await tap('plus')
        assert.match(await $('readout').textContent(), /20 cells · 5 cells too many/)
        await tap('charge')
        assert.match(await $('readout').textContent(), /Take a pod away/)
        await tap('minus')
      }
      assert.match(await $('readout').textContent(), /Tap Charge!/)
      await tap('charge')
    } else {
      if (step === 5) {
        await tap('help', 'pod1', 'pod2', 'pod3', 'pod4')
        assert.ok(!(await $('hint').textContent()).includes('Tap any'))
      }
      await tap('answer' + answer)
    }
    if (step === 1) {
      await page.reload()
      await tap('play')
      assert.equal(await $('question').textContent(), 'Power on!')
    }
    await shot('repair' + step)
    await tap('next')
    if (step % 3 === 2) {
      await page.locator('.rescued').waitFor()
      await shot('star' + step)
      await tap('next')
    }
    console.log('Finished stage', step + 1)
  }
  await shot('end')
  await tap('next', 'method1', 'map')
  await checkWidth()
  await tap('home', 'shortcuts', 'lab', 'answer6', 'home', 'home', 'hangar')
  await $('preview').locator('canvas').waitFor()
  await checkWidth()
  assert.ok(Number(await $('amount').textContent()) >= count + 3)
  await tap('home', 'settings', 'guide')
  assert.equal(await page.locator('#panel > ol li').count(), 9)
  assert.match(await page.locator('#panel').textContent(), /I counted in groups/)
  assert.deepEqual(errors, [])
  console.log('Passed offline story, recovery, rewards, audio playback, lab, reflection and parent log.')
} finally {
  await browser.close()
}
