// Runtime helpers for another game. No engine, Node or network dependencies.
function shuffle(values, random) {
  const result = [...values]
  for (let i = result.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1))
    ;[result[i], result[j]] = [result[j], result[i]]
  }
  return result
}

// Draw across skills before repeating a station. A new combination of wrong
// options on the same prompt is not a fresh example. Return fewer if exhausted.
export function draw(
  bank,
  { subject, topic, level, kind, count = 3, exclude = [] } = {},
  random = Math.random,
) {
  if (bank.schemaVersion !== 1) throw new RangeError('Expected question bank v1')
  if (!Number.isSafeInteger(count) || count < 0) throw new RangeError('Invalid count')
  const seen = new Set(exclude)
  const used = new Set()
  // The movable tiles form part of the task. Two trains may have the same
  // instruction but entirely different departure times to compare.
  const key = ({ prompt, response }) =>
    JSON.stringify([prompt, Array.isArray(response.answer) ? [...response.answer].sort() : null])
  const queues = []
  for (const station of bank.stations) {
    if (
      (subject && station.subject !== subject) ||
      (topic && station.topic !== topic) ||
      (level && station.level !== level)
    )
      continue
    const eligible = []
    for (const q of station.questions) {
      if (seen.has(q.id)) used.add(key(q))
      else if (!kind || q.response.kind === kind) eligible.push(q)
    }
    if (eligible.length) queues.push(shuffle(eligible, random))
  }
  const result = []
  const round = shuffle(queues, random)
  while (round.length && result.length < count) {
    const queue = round.shift()
    while (queue.length) {
      const q = queue.pop()
      if (used.has(key(q))) continue
      used.add(key(q))
      result.push(q)
      break
    }
    if (queue.length) round.push(queue)
  }
  return result
}

// Give only this object to the renderer. The host chooses when to offer support.
export function present({ id, prompt, response }, random = Math.random) {
  const { kind, options, answer } = response
  const card = { id, ...structuredClone(prompt), kind }
  if (kind === 'choice') card.options = shuffle(options, random)
  if (kind === 'order' || kind === 'sentence') {
    card.tiles = shuffle(answer, random)
    if (card.tiles.every((s, i) => s === answer[i])) card.tiles.push(card.tiles.shift())
  }
  return card
}

export function accepts({ response: { kind, answer } }, value) {
  if (kind === 'order' || kind === 'sentence') {
    return Array.isArray(value) && value.length === answer.length && answer.every((s, i) => s === value[i])
  }
  return value === answer
}

// Keep support outside present(). Ask for a role only when the child requests
// it. Readings are complete sentences in playback order, never answer options.
export function recordings(bank, question, role = 'read') {
  const keys = question.audio?.[role]
  if (!Array.isArray(keys) || !bank.narration) return []
  return keys.map((id) => {
    const clip = bank.narration.clips[id]
    if (!clip?.file) throw new RangeError('Missing audio ' + id)
    return { ...clip }
  })
}
