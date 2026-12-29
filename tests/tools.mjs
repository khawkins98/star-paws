import { chromium } from 'playwright'
import { pathToFileURL } from 'node:url'
import assert from 'node:assert/strict'
const b = await chromium.launch()
const p = await b.newPage({ viewport: { width: 940, height: 640 } })
const shot = async (label) => {
  if (process.env.SHOTS) await p.screenshot({ path: process.env.SHOTS + '/' + label + '.jpg', quality: 87 })
}
const click = async (...ids) => {
  for (const id of ids) await p.locator('#' + id).click()
}
try {
  await p.goto(pathToFileURL('dist/Star-Paws.html').href)
  await click('settings', 's-reduced', 'done')
  await p.keyboard.press('Tab')
  assert.ok(await p.evaluate(() => document.activeElement?.id === 'profile'))
  await p.keyboard.press('Enter')
  await shot('pins')
  await click('home', 'shortcuts', 'path02', 'note')
  const rect = await p.locator('#notes canvas').boundingBox()
  const ink = () =>
    p.locator('#notes canvas').evaluate((c) =>
      c
        .getContext('2d')
        .getImageData(0, 0, c.width, c.height)
        .data.some((x) => x > 0),
    )
  await p.mouse.move(rect.x + 14, rect.y + 18)
  await p.mouse.down()
  await p.mouse.move(rect.x + 82, rect.y + 58, { steps: 5 })
  await p.mouse.up()
  assert.ok(await ink())
  await shot('draw')
  await click('erase')
  assert.ok(!(await ink()))
  await click('hide', 'home', 'home', 'play', 'book2', 'next', 'pause', 'skip', 'note')
  const word = p.locator('.source span').filter({ hasText: 'gold' }).first()
  await word.click()
  await click('note')
  assert.equal(await word.getAttribute('class'), 'marked')
  await shot('marked')
  await click('item0', 'next', 'pause')
  await p.keyboard.press('Escape')
  assert.ok(!(await p.locator('#panel').isVisible()))
  await click('pause', 'exit')
  await shot('resume')
  await p.setViewportSize({ width: 390, height: 844 })
  await shot('resume-small')
  await click('shortcuts')
  await shot('shortlist')
  console.log('Drawing, undo, marking, keyboard and returning home passed.')
} finally {
  await b.close()
}
