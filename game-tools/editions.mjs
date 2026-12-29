import { makeBank } from '../question-bank/compile.mjs'
import { content } from './content.mjs'
import { assignAudio } from './narration/lessons.mjs'

export function editions() {
  const atlas = content()
  assignAudio(atlas.items)
  const bank = makeBank(atlas.items, atlas.topics)
  for (const station of bank.stations) {
    const item = atlas.items[station.id]
    item.level = station.level
    item.kind = station.questions[0].response.kind
    for (const q of station.questions) {
      if (item.kind !== q.response.kind) throw new Error('Mixed interaction at ' + station.id)
      const variant = item.variants[q.variant]
      variant.revision = q.id
      // Keep source diagram fields intact for auditing against the generators.
      if (q.prompt.visual?.kind === 'fraction') variant.fraction = q.prompt.visual
    }
  }
  return { atlas, bank }
}
