import { spawnSync } from 'node:child_process'
import { existsSync, mkdirSync, statSync } from 'node:fs'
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
      const dir = join(cwd, '..', 'releases', target)
      mkdirSync(dir, { recursive: true })
      const artifacts = {
        windows: ['StarPaws.exe'],
        linux: ['StarPaws.x86_64'],
        web: ['index.html', 'index.pck', 'index.wasm', 'index.js'],
      }[target].map((name) => join(dir, name))
      const previous = artifacts.map((file) => statSync(file, { throwIfNoEntry: false })?.mtimeMs)
      launch(['--headless', '--export-release', presets.get(target)])
      for (const [i, file] of artifacts.entries()) {
        const stat = statSync(file)
        if (!stat.isFile() || !stat.size || stat.mtimeMs === previous[i]) {
          throw new Error('Expected a fresh export at ' + file)
        }
      }
    }
  } else {
    process.exitCode = 2
  }
}
