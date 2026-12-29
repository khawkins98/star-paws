import type { Challenge } from '../quest'
import { sea } from './sea.ts'
import { library } from './library.ts'
import { lantern, readingJobs } from './lantern.ts'
export { chapter } from './story.ts'
export type { Chapter } from './story.ts'

const adventures = [sea, library, lantern]

function validate(episode: number, index: number) {
  if (
    !Number.isInteger(episode) ||
    episode < 3 ||
    episode > 5 ||
    !Number.isInteger(index) ||
    index < 0 ||
    index >= 27
  )
    throw new RangeError('Unknown voyage task')
}

export function voyage(episode: number, index: number, seed: number): Challenge {
  validate(episode, index)
  if (!Number.isSafeInteger(seed) || seed < 0)
    throw new RangeError('A trip needs a non-negative whole number')
  return adventures[episode - 3](index, seed)
}

export function isReading(episode: number, index: number): boolean {
  validate(episode, index)
  return episode === 4 || (episode === 5 && readingJobs.some((i) => i === index))
}
