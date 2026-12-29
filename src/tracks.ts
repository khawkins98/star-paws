import { maths } from './data/maths'
import { english } from './data/english'
export const books = [
  {
    name: 'Moon Market',
    subject: 'Maths',
    focus: 'Deliver cargo and light up a festival.',
    get: maths,
    art: 'market',
    chapters: ['Cargo Docks', 'Comet Café', 'Festival Express'],
    topics: ['Place value · Add & subtract', 'Sharing · Fractions', 'Money · Time · Measures'],
    scenes: ['docks', 'docks', 'market', 'market', 'express', 'festival'],
    medal: 'Festival Hero',
    strategies: ['I split the numbers', 'I drew it', 'I checked twice'],
  },
  {
    name: 'The Ghost Signal',
    subject: 'English',
    focus: 'Follow clues to crack a mystery.',
    get: english,
    art: 'signal',
    chapters: ['Forest Radio', 'Echo Caves', 'Frostfall Station'],
    topics: ['Words · Sentences', 'Reading · Evidence', 'Messages · Grammar'],
    scenes: ['signal', 'signal', 'caves', 'flick', 'zone2', 'family'],
    medal: 'Star Detective',
    strategies: ['I read it again', 'I used a clue', 'I said it aloud'],
  },
]
export type Phase = 'opening' | 'flight' | 'challenge' | 'solved' | 'outro' | 'badge'
export function checkpoint() {
  return { seed: 0, index: 0, phase: 'opening' as Phase, reflection: -1, records: [] as string[] }
}
export function readTracks() {
  return books.map((_, i) => {
    const empty = checkpoint()
    try {
      const data = JSON.parse(localStorage.getItem('star-paws.missions.' + i) ?? 'null')
      if (
        !data ||
        !Number.isInteger(data.index) ||
        data.index < 0 ||
        data.index >= 27 ||
        !Number.isSafeInteger(data.seed) ||
        data.seed < 0
      )
        return empty
      if (!['opening', 'flight', 'challenge', 'solved', 'outro', 'badge'].includes(data.phase)) return empty
      if (!Number.isInteger(data.reflection)) return empty
      const records = data.records
        .slice(0, 27)
        .map((r: string) => (['First try', 'Hint', 'Retry'].includes(r) ? r : ''))
      return {
        index: data.index as number,
        seed: data.seed as number,
        phase: data.phase as Phase,
        reflection: data.reflection as number,
        records,
      } as ReturnType<typeof checkpoint>
    } catch {
      return empty
    }
  })
}
export const tracks = readTracks()
export function keep(i: number) {
  try {
    localStorage.setItem('star-paws.missions.' + i, JSON.stringify(tracks[i]))
  } catch {
    /* In-memory checkpoints still work. */
  }
}
