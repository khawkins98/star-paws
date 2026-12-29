import { spawnSync } from 'node:child_process'
import { existsSync, mkdirSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const local = join(homedir(), '.local', 'opt', 'star-paws', 'godot')
export const enginePath = process.env.GODOT_EXE || (existsSync(local) ? local : 'godot')
const cwd = fileURLToPath(new URL('../godot/', import.meta.url))

function launch(args) {
  const result = spawnSync(enginePath, args, { cwd, stdio: 'inherit' })
  if (result.error?.code === 'ENOENT') {
    console.error('Install Godot 4.8 or set GODOT_EXE to the editor executable.')
    process.exit(1)
  }
  if (result.error) throw result.error
  if (result.status !== 0) process.exit(result.status ?? 1)
}

if (import.meta.main) {
  const [, , command, ...args] = process.argv
  if (command === 'play') {
    if (!existsSync(join(cwd, '.godot', 'imported'))) launch(['--headless', '--import'])
    launch(args)
  } else if (command === 'export') {
    const presets = new Map([
      ['windows', 'Windows Desktop'],
      ['linux', 'Linux'],
      ['web', 'Web'],
    ])
    const targets = args.length ? args : Array.from(presets.keys())
    if (targets.some((t) => !presets.has(t))) {
      console.error('Choose windows, linux, web or leave blank for all three.')
      process.exit(2)
    }
    launch(['--headless', '--import'])
    for (const target of targets) {
      mkdirSync(join(cwd, '..', 'releases', target), { recursive: true })
      launch(['--headless', '--export-release', presets.get(target)])
    }
  } else {
    process.exitCode = 2
  }
}
