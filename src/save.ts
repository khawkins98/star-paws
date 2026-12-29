const key = 'star-paws.v1'
export const scenes = [
  'intro',
  'briefing',
  'flight',
  'demo',
  'puzzle',
  'charged',
  'rescue',
  'ending',
  'medal',
] as const
export type Scene = (typeof scenes)[number]
export const initial = {
  badges: 0,
  active: -1,
  step: 0,
  scene: 'intro' as Scene,
  unlocked: 0,
  completed: false,
  paint: 0,
  sparks: 0,
  sound: true,
  music: true,
  voice: true,
  effects: true,
  reduced: matchMedia('(prefers-reduced-motion: reduce)').matches,
  records: [] as string[],
  strategy: '',
  best: [0, 0, 0],
}
export let canSave = true
function load() {
  try {
    const raw = JSON.parse(localStorage.getItem(key) ?? '{}')
    const data = { ...initial }
    for (const k of Object.keys(initial) as (keyof typeof initial)[]) {
      if (typeof raw[k] === typeof initial[k] && (!Array.isArray(initial[k]) || Array.isArray(raw[k])))
        Object.assign(data, { [k]: raw[k] })
    }
    if (!Number.isInteger(data.badges)) data.badges = 0
    if (![-1, 0, 1, 2].includes(data.active)) data.active = -1
    if (
      !scenes.includes(data.scene) ||
      !Number.isInteger(data.step) ||
      data.step < 0 ||
      data.step > 8 ||
      !Number.isInteger(data.paint) ||
      data.paint < 0 ||
      data.paint > 4
    )
      return initial
    if (
      !Number.isSafeInteger(data.sparks) ||
      data.sparks < 0 ||
      !Number.isInteger(data.unlocked) ||
      data.unlocked < 0 ||
      data.unlocked > 3
    )
      return initial
    data.best = initial.best.map((_, i) => (Number.isInteger(data.best[i]) ? data.best[i] : 0))
    data.records = data.records
      .slice(0, 9)
      .map((r) => (['With help', 'Counted along', 'Built pods', 'First pick'].includes(r) ? r : ''))
    return data
  } catch {
    return initial
  }
}
export const state = load()
export function save() {
  try {
    localStorage.setItem(key, JSON.stringify(state))
    canSave = true
  } catch {
    canSave = false
  }
  document.body.classList.toggle('reduced', state.reduced)
}
save()
