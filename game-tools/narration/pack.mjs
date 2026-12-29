// Offline production. Existing clips can be unpacked in a clean checkout,
// so an edit to one question only requires the affected sentences to be read.
import { content } from '../content.mjs'
import { scripts } from './segments.mjs'
import { prepare, finish } from './cache.mjs'

const [command, folder, flag, ...extra] = process.argv.slice(2)
if (
  !folder ||
  folder.startsWith('-') ||
  !['scripts', 'pack'].includes(command) ||
  extra.length ||
  (flag && (flag !== '--fresh' || command !== 'scripts'))
)
  throw new Error('Use scripts <cache folder> [--fresh] or pack <cache folder>')
const lines = scripts(content().items)
const count = Object.keys(lines).length
if (command === 'scripts') {
  const missing = prepare(lines, folder, flag === '--fresh')
  console.log(count, 'lines,', missing, 'need recording')
} else {
  finish(lines, folder)
  console.log(count, 'indexed speech recordings')
}
