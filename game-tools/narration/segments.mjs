import { createHash } from 'node:crypto'
import { reading } from './read.mjs'
import { mail } from './mail.mjs'
import { supportLines } from './support.mjs'
import { spellingFrame } from './spelling.mjs'

export const readingRoles = ['read', 'hint', 'why', 'completed']

export function idFor(line) {
  return createHash('sha256').update(line).digest('hex').slice(0, 16)
}

export const letters = mail.map((row) => row.map((line) => 'read-' + idFor(line)))

// Spoken versions of the suggested place-value button. The button can
// change after a trade, independently of the original question.
export const steps = {
  trade: 'Swap ten ones for one ten.',
  check: 'Check the hundreds, tens and ones. What total do they make?',
}
for (const unit of ['hundred', 'ten', 'one']) {
  for (let amount = -9; amount <= 9; amount++) {
    if (!amount || (amount < 0 && unit === 'hundred')) continue
    const verb = amount > 0 ? 'Add' : 'Take away'
    const n = Math.abs(amount)
    const text = verb + ' ' + n + ' ' + unit + (n === 1 ? '.' : 's.')
    steps[amount + '-' + unit] = reading(null, { text, ask: '' })
  }
}
export const stepKeys = Object.fromEntries(
  Object.entries(steps).map(([k, line]) => [k, 'read-' + idFor(line)]),
)

// A whole story stays in one performance. For maths, only split on sentence
// boundaries. Repeated questions can share a recording without splicing words.
export function segments(id, item, question, role = 'read') {
  let lines
  if (role === 'read') {
    const script = reading(id, question)
    lines = item.reading ? [script] : script.split(/(?<=[.!?]) /)
  } else if (role === 'completed') {
    const frame = spellingFrame(id, question)
    if (!frame) return []
    lines = [reading(id, { text: frame.replace('___', question.choices[0]), ask: '' })]
  } else {
    lines = supportLines(id, question, role)
  }
  return lines.map((line) => [idFor(line), line])
}

export function scripts(items) {
  const out = {}
  for (const [id, item] of items.entries()) {
    for (const q of item.variants) {
      for (const role of readingRoles) {
        for (const [key, line] of segments(id, item, q, role)) {
          if (key in out && out[key] !== line) throw new Error('Colliding readings')
          out[key] = line
        }
      }
    }
  }
  for (const line of mail.flat()) out[idFor(line)] = line
  for (const line of Object.values(steps)) out[idFor(line)] = line
  return out
}
