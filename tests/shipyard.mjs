import { chromium } from 'playwright'
import { pathToFileURL } from 'node:url'
import assert from 'node:assert/strict'
const browser = await chromium.launch({
  args: process.env.WEBGL ? ['--enable-unsafe-swiftshader'] : ['--disable-webgl'],
})
const p = await browser.newPage({ viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true })
const errors = []
p.on('pageerror', (err) => errors.push(err.message))
const el = (id) => p.locator('#' + id)
async function tap(...ids) {
  for (const id of ids) await el(id).tap({ timeout: 7500 })
}
const hasBlock = async (i, b) => (await p.locator('#cell' + i + ' .b' + b).count()) === 1
async function shot(name) {
  if (process.env.SHOTS) await p.screenshot({ path: process.env.SHOTS + '/' + name + '.jpg', quality: 90 })
}
try {
  await p.goto(pathToFileURL('dist/Star-Paws.html').href)
  await tap('settings', 's-reduced', 'done', 'hangar', 'build', 'ink3', 'cell7')
  await shot('blocks')
  assert.ok((await hasBlock(7, 3)) && (await hasBlock(13, 3)))
  await tap('mirror', 'cell7')
  assert.ok(!(await hasBlock(7, 3)) && (await hasBlock(13, 3)))
  await tap('erase', 'empty', 'erase')
  assert.ok(await hasBlock(7, 3))
  await tap('pattern', 'cell4')
  assert.equal(await p.locator('#grid .match').count(), 1)
  await shot('match')
  for (const [j, pieces] of [
    [32, 33, 34],
    [25, 26, 32, 33, 34],
    [18, 19, 25, 26, 27, 32, 34],
  ].entries()) {
    if (j) await tap('more')
    await tap('wingHint')
    await tap('cell' + pieces[0])
    assert.match(await el('tip').textContent(), /this row/)
    if (!j) {
      await tap('cell41')
      assert.equal(await p.locator('#grid .match').getAttribute('id'), 'cell33')
    }
    await tap(...pieces.slice(1).map((i) => 'cell' + i))
    assert.equal(await el('amount').textContent(), String((j + 1) * 5))
  }
  await tap('free')
  assert.ok(await hasBlock(7, 3))
  await tap('useShip')
  await p.reload()
  await tap('hangar')
  await el('classic').waitFor()
  await p.locator('#preview canvas').waitFor()
  await p.waitForTimeout(500)
  if (process.env.WEBGL) {
    // With Less motion, the hangar only needs a new frame when the ship changes.
    await p.evaluate(() => {
      const gl = document.querySelector('#preview canvas').getContext('webgl2')
      const draw = gl.drawElements.bind(gl)
      window.draws = 0
      gl.drawElements = (...args) => {
        window.draws++
        draw(...args)
      }
    })
    await tap('paint1')
    await p.waitForFunction(() => window.draws > 0)
    const draws = await p.evaluate(() => window.draws)
    await p.waitForTimeout(250)
    assert.equal(await p.evaluate(() => window.draws), draws)
    await tap('paint0')
  }
  await shot('custom')
  await tap('home', 'shortcuts', 'routes', 'mission0')
  await p.waitForFunction(() => Number(document.querySelector('#amount')?.textContent) > 15)
  assert.equal(
    await p.evaluate(() => !!document.querySelector('#air canvas').getContext('webgl2')),
    !!process.env.WEBGL,
  )
  await shot('flying')
  await tap('pause', 'toHangar', 'classic')
  assert.equal(await el('classic').count(), 0)
  await tap('home', 'shortcuts', 'skills')
  await p.locator('.skills summary').nth(2).tap()
  await shot('skills')
  await tap('skill-0-18')
  const time = () => p.locator('.clock').getAttribute('aria-label')
  const first = await time()
  await tap('item0', 'next')
  assert.notEqual(await time(), first)
  await tap('home', 'skills')
  await p.locator('.skills summary').nth(3).tap()
  await tap('skill-1-0')
  const clue = () => p.locator('.source p').textContent()
  const original = await clue()
  await tap('item0', 'next')
  assert.notEqual(await clue(), original)
  assert.deepEqual(errors, [])
  console.log('Passed blocks, undo, wing puzzles, draft, equipped ship, flight and focused practice.')
} finally {
  await browser.close()
}
