import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { paths, levels } from './progression.mjs'

// Equal-sized diagrams can ask for very different reasoning. Describe the
// task once here so other games need no knowledge of the station numbers.
function fraction(id, { visual, text, choices }) {
  const { total, lit } = visual
  if ([42, 43, 94, 159].includes(id)) {
    const collectionSize = Number(text.match(/\d+/)?.[0])
    assert.ok(Number.isInteger(collectionSize) && collectionSize % total === 0)
    assert.equal(collectionSize / total, Number(choices[0]))
    return { ...visual, task: 'share', collectionSize }
  }
  const task = { 93: 'count-lit', 95: 'make-half', 141: 'count-dark' }[id]
  assert.ok(task, 'Missing fraction representation for station ' + id)
  const parts = task === 'make-half' ? total / 2 : task === 'count-dark' ? total - lit : lit
  assert.equal(choices[0], parts + '/' + total)
  return { ...visual, task }
}

// Classify by the interaction the pupil performs. The original slot is retained
// for game saves. Changing a prompt or its answer gives the item a new ID.
function question(station, variant, q) {
  const { text, ask, choices, visual, hint, why, evidence } = q
  const support = { hint, explanation: why, ...(evidence && { evidence }) }
  const prompt = { text, ask }
  let response = { kind: 'choice', answer: choices[0], options: [...choices].sort() }
  if (q.order) {
    const sentence = station.reading && ![119, 142].includes(station.id)
    response = { kind: sentence ? 'sentence' : 'order', answer: [...choices] }
  } else if (['build', 'pack'].includes(visual?.mode)) {
    // The target count is private. A renderer needs five initially empty pods.
    response = { kind: 'fill', answer: Number(choices[0]) }
    prompt.visual = { kind: 'pods', capacity: 5, each: visual.each }
  } else if (visual?.mode === 'fix') {
    response = { kind: 'repair', answer: Number(choices[0]) }
    const cells = Array(visual.count).fill(visual.each)
    cells[visual.fault]--
    prompt.visual = { kind: 'pods', each: visual.each, cells }
  } else {
    assert.equal(choices.length, 3)
    if (visual) prompt.visual = visual.kind === 'fraction' ? fraction(station.id, q) : { ...visual }
  }
  const revision = createHash('sha256')
    .update(JSON.stringify([prompt, response]))
    .digest('hex')
    .slice(0, 16)
  const { read, ask: task, help, example, blend, contrast, transfer } = q.audio
  const audio = { read, ask: task, help, example, hint: q.audio.hint, why: q.audio.why }
  if (blend) audio.blend = blend
  if (q.audio.completed) {
    audio.completed = q.audio.completed
    support.frame = q.audio.frame
    support.completed = q.audio.frame.replace('___', choices[0])
  }
  if (contrast) audio.contrast = contrast
  if (transfer) support.transfer = transfer
  // Keep the compact game encoding private. Any player can iterate the IDs
  // in order, even when several sentences make up a single reading.
  const playlist = {}
  for (const [role, key] of Object.entries(audio)) {
    if (!key) continue
    playlist[role] = key.startsWith('read-')
      ? key
          .slice(5)
          .split('-')
          .map((part) => 'read-' + part)
      : [key]
  }
  return {
    id: 'sp-' + station.id + '-' + revision,
    stationId: station.id,
    variant,
    prompt,
    response,
    support,
    audio: playlist,
  }
}

// This is the boundary between the story compiler and portable content.
// Reject a misplaced or duplicate ID instead of quietly changing a practice set.
export function makeBank(items, topics) {
  const stations = []
  const assigned = new Set()
  const catalogue = []
  for (const [slug, groups] of Object.entries(paths)) {
    const ids = groups.flat()
    const topic = topics.find((t) => t.ids.includes(ids[0]))
    assert.ok(topic && groups.length === levels.length && groups.every((g) => g.length))
    assert.deepEqual([...ids].sort(), [...topic.ids].sort(), slug)
    const subject = topic.reading ? 'english' : 'maths'
    catalogue.push({ slug, subject, name: topic.name, discuss: topic.prompt })
    for (const [level, group] of groups.entries()) {
      for (const id of group) {
        const { skill, title, variants, reading, tool } = items[id]
        assert.equal(reading, topic.reading)
        assert.ok(!assigned.has(id))
        assigned.add(id)
        const questions = variants.map((q, i) => question({ id, reading }, i, q))
        stations.push({
          id,
          topic: slug,
          subject,
          level: levels[level],
          skill,
          title,
          ...(tool && { tool }),
          questions,
        })
      }
    }
  }
  assert.equal(assigned.size, items.length)
  assert.equal(catalogue.length, topics.length)
  return {
    schemaVersion: 1,
    locale: 'en-GB',
    levels,
    topics: catalogue,
    stations: stations.sort((a, b) => a.id - b.id),
  }
}
