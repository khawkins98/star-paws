import type { Challenge } from '../quest'

// Stable per trip. Keep all the evidence needed to answer a puzzle on that card.
// Every generator returns a new list so the UI can shuffle its copy.
export const numbers = (...values: number[]) => values.map(String)
export const lengths = (...values: number[]) => values.map((n) => n + ' cm')
export const clock = (minute: number) => Math.floor(minute / 60) + ':' + String(minute % 60).padStart(2, '0')
// Spoken UK times for the two analogue clock jobs, including the approach to the next hour.
export function sayTime(hour: number, minute: number) {
  if (!minute) return `${hour} o’clock`
  if (minute === 30) return `half past ${hour}`
  const gap = Math.min(minute, 60 - minute)
  const amount = gap === 15 ? 'quarter' : `${gap} ${gap === 1 ? 'minute' : 'minutes'}`
  return minute < 30 ? `${amount} past ${hour}` : `${amount} to ${(hour % 12) + 1}`
}
export const groups = (count: number, each: number) => ({ kind: 'groups' as const, count, each })
export const fraction = (total: number, lit: number) => ({ kind: 'fraction' as const, total, lit })
export const dial = (hour: number, minute: number) => ({ kind: 'clock' as const, hour, minute })
export function ordered(
  title: string,
  skill: string,
  text: string,
  ask: string,
  choices: string[],
  hint: string,
  why: string,
): Challenge {
  return { title, skill, text, ask, choices, hint, why, order: true }
}
export function question(
  title: string,
  skill: string,
  text: string,
  ask: string,
  choices: [string, string, string],
  hint: string,
  why: string,
): Challenge {
  return { title, skill, text, ask, choices, hint, why }
}
