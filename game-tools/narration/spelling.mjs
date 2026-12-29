// The guide displays a single sentence. Use the same sentence for the
// recording after success, with no surrounding question or answer options.
const labels = {
  whisper: 'I can ___ to the caller.',
  quiet: 'Keep the tuba ___.',
  gentle: 'Try a ___ hello.',
  softly: 'Sing ___ to the caller.',
  'they’re': '___ waiting for us.',
}

export function spellingFrame(id, q) {
  if (![58, 70, 75, 78, 111, 148].includes(id)) return null
  const label = labels[q.choices[0].toLowerCase()]
  if (label) return label
  const [before, after] = q.text.split('___')
  const start = Math.max(before.lastIndexOf('“'), before.lastIndexOf('.'))
  const left = before.slice(start + 1).trimStart()
  const right = after.split(/[”.]/)[0].replace(/,$/, '')
  return left.slice(0, 1).toUpperCase() + left.slice(1) + '___' + right + (/[!?]$/.test(right) ? '' : '.')
}
