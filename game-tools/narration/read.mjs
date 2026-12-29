// Spoken source for offline recordings only. Keep the written question intact
// for the puzzle, captions and ID. Never read a choice into a missing word.
const small =
  'zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen'.split(
    ' ',
  )
const tens = 'zero ten twenty thirty forty fifty sixty seventy eighty ninety'.split(' ')

function words(n) {
  if (n < 20) return small[n]
  if (n < 100) return tens[Math.floor(n / 10)] + (n % 10 ? '-' + small[n % 10] : '')
  if (n < 1000) return small[Math.floor(n / 100)] + ' hundred' + (n % 100 ? ' and ' + words(n % 100) : '')
  throw new RangeError('Unexpected number in spoken question ' + n)
}

function time(_, h, m) {
  if (m === '00') return words(+h) + " o'clock"
  return words(+h) + (+m < 10 ? ' oh ' : ' ') + words(+m)
}

export function reading(id, { text, ask }) {
  let line = text + ' ' + ask
  // These are partial map labels. Say only the visible letter names.
  if (id === 61) {
    line = line
      .replace('E… C…', 'Ee, blank. See, blank')
      .replace('…ce …lls', 'blank, see, ee. Blank, ell, ell, ess')
      .replace('“ay”', 'A, Y')
      .replace('…ar Hi…', 'blank, A, R. H, I, blank')
  }
  return (
    line
      .replace(/FROSTFALL STATION/g, 'Frostfall Station')
      .replace(/TUBA/g, 'tuba')
      .replace(/_{2,}/g, 'blank')
      .replace(/\b(\d+):(\d\d)\b/g, time)
      .replace(/£(\d+)\b/g, (_, n) => words(+n) + (+n === 1 ? ' pound' : ' pounds'))
      .replace(/\b(\d+)p\b/g, (_, n) => words(+n) + (+n === 1 ? ' penny' : ' pence'))
      .replace(
        /\b(\d+) (c?m)\b/g,
        (_, n, unit) => words(+n) + (unit === 'm' ? ' metre' : ' centimetre') + (+n === 1 ? '' : 's'),
      )
      .replace(' (m)', ', written em')
      .replace(' (cm)', ', written see em')
      .replace(/\d+/g, (n) => words(+n))
      .replace(/×/g, 'times')
      .replace(/\+/g, 'plus')
      .replace(/‘([^’]+)’/g, '$1')
      .replace(/[“”]/g, '')
      .replace(/’/g, "'")
      .replace(/…/g, '.')
      // Resolve ambiguous pronunciations in this bank for the speech model.
      .replace('He read it aloud', 'He red it aloud')
      .replace(/\bread\b/g, 'reed')
      .replace(/\blead\b/g, 'leed')
      .replace('past form of tear', 'past form of tare')
      .replace(/\s+/g, ' ')
      .trim()
      .replace(/(^|[.!?] )([a-z])/g, (_, prefix, first) => prefix + first.toUpperCase())
  )
}
