// Use a clean Godot user directory so even a failed test cannot affect a real save.
import { spawnSync } from 'node:child_process'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { enginePath as godot } from './engine.mjs'
const cwd = fileURLToPath(new URL('../godot/', import.meta.url))
const scratch = mkdtempSync(join(tmpdir(), 'star-paws-it-'))
const tests = [
  ['flight/test/smoke', 'flight'],
  ['flight/test/powers', 'powers'],
  ['world/test/traversal', 'walk'],
  ['crew/test/roster', 'crew'],
  ['sky/test', 'mail'],
  ['hangar/test/smoke', 'ships'],
  ['locker/test/show', 'locker'],
  ['theatre/test/props', 'props'],
  ['theatre/test/curtain', 'curtain'],
  ['theatre/test/plays', 'plays'],
  ['theatre/test/voices', 'voices'],
  ['workbench/test/suite', 'workbench'],
  ['workbench/test/integration', 'overlays'],
  ['puzzles/test/pip', 'guidance'],
  ['puzzles/test/ordering', 'ordering'],
  ['puzzles/test/spelling', 'spelling'],
  ['puzzles/test/voice_words', 'words'],
  ['puzzles/test/voice_lesson', 'lessons'],
  ['puzzles/test/voice_archive', 'archive'],
  ['puzzles/test/regroup', 'regroup'],
  ['puzzles/test/shares', 'shares'],
  ['puzzles/test/clues', 'clues'],
  ['puzzles/receiver/test', 'receiver'],
  ['rail/test/route', 'tracks'],
  ['rail/test/play', 'rail'],
  ['courier/test/orders', 'weights'],
  ['courier/test/smoke', 'courier'],
  ['haven/test/checks', 'village'],
  ['radio/test/suite', 'radio'],
  ['radio/test/integration', 'channels'],
  ['smoke/continuity', 'saves'],
  ['smoke/revisions', 'revisions'],
  ['smoke/family', 'family'],
  ['smoke/finder', 'finder'],
  ['smoke/pad', 'pad'],
  ['smoke/catalogue', 'questions'],
  ['smoke/campaign', 'story'],
  ['smoke/campaign', 'return'],
]
const full = process.argv.includes('--full')
const selected = process.argv.slice(2).filter((s) => !s.startsWith('--'))
const env = { ...process.env, XDG_DATA_HOME: scratch, APPDATA: scratch, HOME: scratch }
function engine(args, timeout = 600000) {
  const res = spawnSync(godot, ['--headless', ...args], {
    env,
    cwd,
    encoding: 'utf-8',
    timeout,
    maxBuffer: 16 * 1024 * 1024,
  })
  const lines = [res.stdout, res.stderr]
    .join('\n')
    .replace(/\x1b\[[0-9;]*m/g, '')
    .trim()
  if (res.error) throw res.error
  const leak = /Leaked instance:|ObjectDB instances (?:were )?leaked at exit/
  if (res.status !== 0 || leak.test(lines) || /^\s*(?:SCRIPT )?ERROR:|Assertion failed/m.test(lines)) {
    console.error(lines.slice(-2800))
    throw new Error('Godot failed: ' + args.join(' '))
  }
  return lines.split('\n').at(-1)
}
try {
  for (const name of selected) {
    if (!tests.some(([, suite]) => suite === name)) throw new Error('Unknown test suite ' + name)
  }
  console.log(engine(['--version']))
  engine(['--import'])
  engine(['--quit-after', '20'])
  for (const [path, name] of tests) {
    if (selected.length && !selected.includes(name)) continue
    if (name === 'return' && !full && !selected.includes(name)) continue
    const args = ['--fixed-fps', '30', '--script', 'res://' + path + '.gd']
    if (full && name === 'questions') args.push('--', '--all')
    if (!full && name === 'story') args.push('--', '--chapters=1')
    if (name === 'return') args.push('--', '--return-trip')
    console.log(name, engine(args))
  }
} finally {
  rmSync(scratch, { recursive: true, force: true })
}
