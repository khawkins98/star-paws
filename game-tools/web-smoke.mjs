// Check the exported game with a fresh Chromium profile and software WebGL 2.
import assert from 'node:assert/strict'
import { chromium } from 'playwright'
import { preview } from 'vite'

const server = await preview({
  base: '/star-paws/',
  configFile: false,
  appType: 'mpa',
  build: { outDir: 'releases/web' },
  preview: { host: '127.0.0.1', port: 0 },
})
let browser
try {
  browser = await chromium.launch({ args: ['--enable-unsafe-swiftshader'] })
  const page = await browser.newPage({ viewport: { width: 800, height: 450 } })
  const errors = []
  page.on('pageerror', (err) => errors.push(err.message))
  page.on('console', (msg) => {
    if (msg.type() === 'error' || /(?:SCRIPT )?ERROR:/.test(msg.text())) errors.push(msg.text())
  })
  try {
    await page.goto(server.resolvedUrls.local[0])
    await page.locator('#status').waitFor({ state: 'detached', timeout: 180_000 })
    const canvas = page.locator('#canvas')
    await canvas.waitFor()

    // Godot changes the canvas cursor over its buttons. The centre of English
    // missions is empty on the home screen and interactive only after Quick play.
    const missions = { x: 400, y: 304 }
    const quick = { x: 257, y: 408 }
    async function checkCursor(position, button) {
      await canvas.hover({ position })
      await page.waitForFunction(
        (expected) => (document.querySelector('#canvas').style.cursor === 'pointer') === expected,
        button,
      )
    }
    await checkCursor(missions, false)
    await checkCursor(quick, true)
    await canvas.click({ position: quick })
    // Let Godot clear the previous button's cursor before checking the new menu.
    await checkCursor({ x: 780, y: 240 }, false)
    await checkCursor(missions, true)
    assert.deepEqual(errors, [])
    console.log('Godot WebGL opened Quick play and found the English missions button.')
  } catch (error) {
    for (const message of errors) console.error(message)
    throw error
  }
} finally {
  await browser?.close()
  await server.close()
}
