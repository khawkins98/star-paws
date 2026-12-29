import { reading } from './read.mjs'

// Preserve the written denominator, even when a fraction could be simplified.
const parts = {
  2: ['half', 'halves'],
  4: ['quarter', 'quarters'],
  6: ['sixth', 'sixths'],
  8: ['eighth', 'eighths'],
}

function maths(text) {
  return text
    .replace(/(\d+)\/(\d+)/g, (_, top, bottom) => top + ' ' + parts[bottom][Number(top) === 1 ? 0 : 1])
    .replace('Use ×', 'Use the times sign')
    .replaceAll('−', 'minus')
    .replaceAll('÷', 'divided by')
    .replaceAll('=', 'equals')
    .replaceAll(' → ', ', then ')
    .replace('in cm', 'in centimetres')
    .replace('new hour at 00', 'new hour at zero zero')
}

function letters(chunk) {
  return chunk.toUpperCase().split('').join(', ')
}

// The same letters can stand for sounds or for their names. In "quiet"
// the two beats are audible syllables, while the ending is spelt E, T.
function spelling(id, text) {
  switch (id) {
    case 61:
      return text.replace(/“(ce|lls|es|ar|Hi)”/g, (_, chunk) => letters(chunk))
    case 66:
      return text.replace(/(?<= )([imsont]|ve|ha)(?=[ .])/g, letters).replace('of the a.', 'of the A.')
    case 67:
      return text.replace('a d joins', 'a D joins')
    case 70:
      return text
        .replace('“qui” then “et”', 'kwy then it')
        .replace(/(?<= )(wh|er|et|g|j|le|t|ly)(?=[ .])/g, letters)
    case 75:
      return text.replace(/(?<= )(p|y|t|ies)(?=[ ,.])/g, letters)
    case 78:
      return text.replace('missing a leaves', 'missing A, leaves')
    case 111:
    case 148:
      return text.replace('silent w.', 'silent W.').replace(/s-e-([ae])/g, (_, last) => letters('se' + last))
    case 120:
      return text.replace(' ’s ', ' apostrophe S ').replace(/ s\b/g, ' S')
    case 121:
      return text.replace('“ed”', 'E, D').replace(/\btear\b/g, 'tare')
    default:
      return text
  }
}

// Split before normalising quotation marks, so a speaker tag like “Who is
// there?” asks the bell stays with its question. Only the requested field
// contributes words. Hints must never pick up an answer from the explanation.
export function supportLines(id, q, field) {
  if (field !== 'hint' && field !== 'why') throw new TypeError('Unknown support field ' + field)
  return q[field]
    .replace(/…(?=” [A-Z])/g, 'blank.')
    .replaceAll('…', 'blank')
    .split(/(?<=[.!?]”?) (?=[A-Z“£\d])/)
    .map((sentence) => {
      const text = spelling(id, maths(sentence))
        .replace('be read aloud', 'be red aloud')
        .replace(/(little|tiny) bow\b/g, '$1 bough')
      return reading(id, { text, ask: '' })
    })
}
