// Build all outputs before replacing any of them. A failed rename (for example
// a pack held open by the editor) restores the previous set in reverse order.
import { existsSync, mkdirSync, mkdtempSync, renameSync, rmSync } from 'node:fs'
import { dirname, join } from 'node:path'

export function publish(root, prepare) {
  const stage = mkdtempSync(join(root, '.paws-stage-'))
  const moved = []
  let clean = true
  try {
    const files = prepare(stage)
    for (const [name, dest] of files) {
      mkdirSync(dirname(dest), { recursive: true })
      const old = existsSync(dest) ? join(stage, 'backup-' + moved.length) : null
      if (old) renameSync(dest, old)
      moved.push({ name, dest, old })
      renameSync(join(stage, name), dest)
    }
  } catch (error) {
    for (const { name, dest, old } of moved.reverse()) {
      try {
        if (existsSync(dest)) renameSync(dest, join(stage, name))
        if (old) renameSync(old, dest)
      } catch {
        clean = false
      }
    }
    if (!clean)
      throw new Error('Could not roll back all changes. Backups retained in ' + stage, { cause: error })
    throw error
  } finally {
    if (clean) rmSync(stage, { recursive: true, force: true })
  }
}
