// Inspect both the current text and every place that uses a recording.
import { content } from '../content.mjs'
import { assignAudio, transcripts } from './lessons.mjs'
import { scripts } from './segments.mjs'

const { items } = content()
assignAudio(items)
const lines = scripts(items)
const matches = new Map()
const query = process.argv[2] ?? ''
const byStation = /^\d+$/.test(query)
for (const [id, item] of items.entries()) {
  for (const [variant, q] of item.variants.entries()) {
    for (const [role, key] of Object.entries(q.audio)) {
      if (role.endsWith('_text') || role === 'frame' || role === 'transfer') continue
      const keys = key.startsWith('read-')
        ? key
            .slice(5)
            .split('-')
            .map((k) => 'read-' + k)
        : [key]
      for (const clip of keys) {
        if (!matches.has(clip)) matches.set(clip, new Map())
        const users = matches.get(clip)
        const label = id + ' ' + role
        if (!users.has(label)) users.set(label, [])
        users.get(label).push(variant)
      }
    }
  }
}
let found = 0
for (const [clip, users] of matches) {
  if (byStation ? ![...users.keys()].some((label) => label.startsWith(query + ' ')) : !clip.includes(query))
    continue
  found++
  const uses = [...users].map(([label, slots]) => {
    const id = Number(label.split(' ')[0])
    return label + (slots.length === items[id].variants.length ? '' : ' variants ' + slots.join(','))
  })
  console.log(clip, ' ', transcripts[clip] ?? lines[clip.slice(5)], '\n  ', uses.join(' · '))
}
if (!found) throw new Error('No question assignment for ' + query)
