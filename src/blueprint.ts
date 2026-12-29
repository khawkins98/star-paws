// Nose first. The central spine and two engines stay put, even on a bare chassis.
export const fixed = (i: number) => i % 7 === 3 || i === 36 || i === 40
export const twin = (i: number) => i + 6 - 2 * (i % 7)
export const starter = ['0001000', '0021200', '0011100', '0311130', '4121214', '0101010'].join('')
export const chassis = Array.from(starter, (c, i) => (fixed(i) ? c : '0')).join('')
export const wings = [
  starter,
  ['0001000', '0301030', '0411140', '0211120', '3111113', '0101010'].join(''),
  ['0001000', '0041400', '0321230', '1111111', '3021203', '0101010'].join(''),
]

export function place(board: string, index: number, colour: string, mirror: boolean) {
  if (fixed(index)) return board
  return Array.from(board, (c, i) => (i === index || (mirror && i === twin(index)) ? colour : c)).join('')
}
export function ready(layout: unknown): layout is string {
  return (
    typeof layout === 'string' &&
    /^[0-4]{42}$/.test(layout) &&
    Array.from(layout).every((c, i) => !fixed(i) || c === starter[i])
  )
}
export function wingPuzzle(round: number) {
  const full = wings[round % wings.length]
  // One finished pair shows how the reflection works.
  const right = Array.from(full, (c, i) => (i % 7 > 3 && c !== '0' && !fixed(i) ? i : -1)).filter(
    (i) => i >= 0,
  )
  const gaps = right.slice(-(3 + (round % 3) * 2))
  const start = Array.from(full, (c, i) => (gaps.includes(i) ? '0' : c)).join('')
  return { full, start, gaps }
}
const key = 'star-paws.ship'
const defaults = { draft: starter, ship: null as string | null, round: 0 }
function read() {
  if (typeof window === 'undefined') return defaults
  try {
    const data = JSON.parse(localStorage.getItem(key) || '{}')
    return {
      draft: ready(data.draft) ? (data.draft as string) : starter,
      ship: ready(data.ship) ? (data.ship as string) : null,
      round: Number.isSafeInteger(data.round) && data.round >= 0 ? (data.round as number) : 0,
    }
  } catch {
    return defaults
  }
}
export const plans = read()
export function equipped(): string | null {
  return plans.ship
}
export function remember(change: Partial<typeof plans>) {
  Object.assign(plans, change)
  try {
    localStorage.setItem(key, JSON.stringify(plans))
  } catch {
    // All controls still work in memory if the browser blocks storage.
  }
}
