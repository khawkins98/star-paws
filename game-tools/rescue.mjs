// Each leg revisits a concrete fact from the browser game and adds an action plus a transfer.
import { missions, options } from '../src/data/missions.ts'
const kinds = [
  ['model', 'count', 'pack'],
  ['fix', 'count', 'order'],
  ['count', 'build', 'check'],
  ['model', 'count', 'fix'],
  ['count', 'build', 'order'],
  ['fix', 'count', 'check'],
  ['model', 'count', 'build'],
  ['count', 'build', 'order'],
  ['fix', 'count', 'check'],
]
const titles = [
  ['Wake the bridge', 'Charge the engine', 'Fill the launch pads'],
  ['Fix the radar', 'Ping the sky', 'Tune the signal'],
  ['Find Sunny', 'Build a rescue beam', 'Bring Sunny aboard'],
  ['Cool the canyon', 'Wake the fans', 'Fix a fan'],
  ['Check the vents', 'Power the lift', 'Send up the rescue kit'],
  ['Fix the beacon', 'Track Peach', 'Bring Peach aboard'],
  ['Warm up the heaters', 'Light the path', 'Melt an ice gate'],
  ['Read a warm signal', 'Defrost the scanner', 'Find Mint'],
  ['Fix the last lamp', 'Power the tractor beam', 'Lift Mint into the sky'],
]
const payloads = [
  ['bridge', 'launch pad', 'landing lamp'],
  ['radar', 'satellite', 'antenna'],
  ['trail', 'beam', 'basket'],
  ['cooler', 'fan', 'vent'],
  ['lift', 'winch', 'toolbox'],
  ['beacon', 'tracker', 'basket'],
  ['heater', 'lantern', 'ice gate'],
  ['signal', 'scanner', 'trail'],
  ['lamp', 'beam', 'basket'],
]
export function rescue(index, seed) {
  const leg = Math.floor(index / 3),
    slot = index % 3,
    old = missions[leg]
  const kind = kinds[leg][slot]
  const title = titles[leg][slot]
  const each = index === 21 ? 10 : old.each
  const groups =
    2 +
    ((seed +
      ((slot === 1 ? old.groups : kind === 'model' ? (each === 2 ? 2 : 3) : 2 + ((leg + slot) % 4)) - 2)) %
      4)
  const total = each * groups
  const cue =
    kind === 'model' && seed === 0
      ? each === 2
        ? 4
        : each === 5
          ? 8
          : 10
      : kind === 'build'
        ? 6
        : kind === 'count'
          ? index === 1
            ? 5
            : 15
          : 0
  const hardware = payloads[leg][slot]
  const visual = { kind: 'pods', count: groups, each, mode: kind }
  const make = (skill, text, ask, choices, hint, why, extra = {}) => ({
    title,
    skill,
    text,
    ask,
    choices: choices.map(String),
    hint,
    why,
    visual,
    cue,
    ...extra,
  })
  const step = Array.from({ length: groups }, (_, i) => (i + 1) * each).join(', ')
  const countHint = 'Light one pod at a time. Start at ' + each + ', then add ' + each + ' for every new pod.'
  const product = groups + ' × ' + each + ' = ' + total + '.'
  const size = each === 2 ? 'pairs' : each === 5 ? 'fives' : 'tens'
  if (kind === 'order') {
    const starts = 1 + (seed % 3)
    const items = Array.from({ length: 4 }, (_, i) => (starts + i) * each)
    return make(
      'Counting in ' + size,
      'Each new pod adds ' + each + ' cells to the ' + hardware + '.',
      'Tap the totals in counting order, from smallest to largest.',
      items,
      'Find the lowest number. Each jump should be ' + each + ' more.',
      items.join(' → ') + '. Each jump adds one whole pod.',
      { order: true, visual: null },
    )
  }
  if (kind === 'fix') {
    const fault = (leg + seed) % groups
    return make(
      'Recognise equal groups',
      'Every pod must hold ' + each + ' cells. One pod has an empty space.',
      'Tap the pod that needs one more cell.',
      [fault + 1],
      'Look for the pod with a dark slot. Count the bright cells in that pod.',
      'One more makes ' + each + '. Now all ' + groups + ' pods match. ' + product,
      { visual: { ...visual, fault } },
    )
  }
  if (kind === 'pack' || kind === 'build') {
    return make(
      'How many groups of ' + each + '?',
      'The ' + hardware + ' needs ' + total + ' cells. Each pod adds ' + each + '.',
      'Fill pods to make ' + total + ' cells. Then press Charge.',
      [groups],
      'Fill the pods one by one. Stop when the lit cells add up to ' + total + '.',
      groups +
        ' pods of ' +
        each +
        ' make ' +
        total +
        '. ' +
        total +
        ' ÷ ' +
        each +
        ' = ' +
        groups +
        ' pods.',
    )
  }
  if (kind === 'check') {
    const how = groups + ' × ' + each
    const distractor = groups === each ? groups + 1 + ' × ' + each : groups + ' + ' + each
    const alternative = groups === each ? groups + ' × ' + (each - 1) : groups + 1 + ' × ' + each
    return make(
      'Choose a multiplication',
      'The ' + hardware + ' has ' + groups + ' pods of ' + each + ' cells.',
      'Which calculation shows how many cells there are in all?',
      [how, distractor, alternative],
      'Use × for equal groups. Count the pods first, then the cells inside just one.',
      Array(groups).fill(each).join(' + ') + ' = ' + total + '. ' + product,
    )
  }
  return make(
    'Count in ' + size,
    kind === 'model'
      ? 'A pod is a box. A cell is a yellow light. Each box has ' + each + ' lights.'
      : groups + ' pods. ' + each + ' cells in each pod. Tap to count along.',
    'How many cells altogether?',
    options({ groups, each }, () => 0.99).sort((a, b) => (a === total ? -1 : b === total ? 1 : a - b)),
    countHint,
    'Count ' + step + '. ' + product + ' The ' + hardware + ' is powered!',
  )
}
