// Run the actual station with fresh cards before or after regenerating the atlas.
// Send cases to the engine on stdin. The project and player profile stay untouched.
import { spawnSync } from 'node:child_process'
import { existsSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { answers } from './answers.mjs'
import { transfer } from './english.mjs'
import { enginePath } from '../engine.mjs'

const cases = Object.entries(answers).flatMap(([id, keys]) =>
  transfer(Number(id)).map((q, index) => ({ id: Number(id), index, q, key: keys[index] })),
)
const script = fileURLToPath(new URL('layout.gd', import.meta.url))
const cwd = fileURLToPath(new URL('../../godot/', import.meta.url))
if (!existsSync(join(cwd, '.godot', 'imported'))) {
  const first = spawnSync(enginePath, ['--headless', '--import'], { cwd, stdio: 'inherit' })
  if (first.status !== 0) throw first.error ?? new Error('Godot import failed')
}
const capture = process.argv[2]
const renderer = capture ? ['--display-driver', 'x11', '--resolution', '1600x900'] : ['--headless']
const cmd = [...renderer, '--audio-driver', 'Dummy', '--script', script]
if (capture) cmd.push('--', capture)
const result = spawnSync(enginePath, cmd, {
  cwd,
  encoding: 'utf8',
  timeout: 180000,
  input: [cases.length, ...cases].map((row) => JSON.stringify(row) + '\n').join(''),
})
if (result.error) throw result.error
process.stdout.write(result.stdout)
process.stderr.write(result.stderr)
if (result.status !== 0 || /(?:SCRIPT )?ERROR:/.test(result.stderr) || !result.stdout.includes('PASS')) {
  process.exitCode = 1
}
