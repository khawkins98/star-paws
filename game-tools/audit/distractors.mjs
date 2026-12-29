// Godot replay choices. The first example stays intact. Subsequent cards
// vary the numerical size of the correct answer while keeping at least one of
// the original misconceptions in play. This matters when all the correct
// labels in a series are the middle (or smallest or largest) number.
// No random state here. The station shuffles button positions separately.
const numbers = (s) => (s.match(/\d+/g) ?? []).map(Number)
function onClock(label, offset) {
  const [h, m] = numbers(label)
  const t = h * 60 + m + offset
  return Math.floor(t / 60) + ':' + String(t % 60).padStart(2, '0')
}

// Each entry is an alternative for one specific distractor. A blank entry
// keeps that slot unchanged. These depend on quantities, never on a seed.
function alternatives(id, { visual, text, choices }) {
  const [key] = choices
  const n = parseInt(key)
  const [a, b, c] = numbers(text)
  if (visual?.kind === 'pods' || visual?.kind === 'groups') {
    const { count, each, mode } = visual
    if (mode === 'check') {
      // Count one fewer pod or double-count a pair of pods.
      return [count + 2 + ' × ' + each, count - 1 + ' × ' + each]
    }
    // A missed group, a stray dot or a single extra group.
    if (id === 40 || id === 91) return [null, n + each]
    return [n + 1, choices[1] === String(n - each) ? n - 1 : n - each]
  }
  switch (id) {
    // Carry a ten twice, omit a bundle or count one endpoint twice.
    case 28:
      return [n + 10, a]
    case 30:
    case 32:
      return [null, n + 10]
    case 31:
      return [null, n - 10]
    case 33:
    case 143:
      return [n + 1, n - 1]
    case 34:
      return [a - c, null] // Forget the shuttle's delivery.
    case 35:
      return [n - 10, n + 10]
    // Stop one round early when sharing, halving or filling boxes.
    case 38:
    case 42:
    case 82:
    case 86:
    case 89:
    case 92:
    case 94:
    case 107:
    case 139:
    case 149:
    case 158:
    case 159:
      return [null, n - 1]
    case 43:
      return [null, n === 3 ? 4 : n - 1] // Four groups or four in each group?
    case 41:
      return [b % 2 === 0 ? b / 2 : a, a] // Make two shares or report the number of visitors.
    case 44:
    case 98:
      return [null, b > c ? a * (b - c) : n - c] // Subtract from every tray or twice.
    case 47:
    case 53:
    case 152:
      return [onClock(key, 5), onClock(key, -5)]
    case 104:
      return [onClock(key, -5), onClock(key, 5)]
    case 102:
    case 151:
      // The hour hand creeps towards the next number. Keep that next hour
      // among the options, so minutes alone never give away the answer.
      return [null, onClock(key, visual.minute === 55 ? -5 : 5)]
    case 48:
    case 101:
    case 145:
      return [null, n - 10 + ' cm']
    case 51:
      return [n + c + 'p', n - b + 'p'] // Another fee or one fewer fare.
    case 52:
      return [null, n + c + ' min'] // Include the walk twice.
    case 85:
      return [n + 2, n - 1]
    case 95: {
      if (visual.total === 4) return
      // Count all the dark panels, or only the additional panels to light.
      const d = visual.total
      return [d - 1 + '/' + d, d / 2 - 1 + '/' + d]
    }
    case 96:
      return [null, a + 1 + ' × ' + b] // Keep Bit's addition as a choice.
    case 99:
      return [n + b + ' cm', null] // Include the short piece twice.
    case 103:
      return [n / 5 + ' min', n + 5 + ' min'] // Count marks or count an extra jump.
    case 105:
      return [null, a * (b + c)] // Combine both nets.
    case 106:
    case 140:
      return [n + c, n - 2 * c] // Count loose pieces twice or subtract them.
    case 141: {
      const { total, lit } = visual
      if (lit > 1) return [null, total - lit + 1 + '/' + total]
      return
    }
    case 156:
      return [n + 1, n - 1]
  }
}

export function varyDistractors(id, variants) {
  return variants.map((card, i) => {
    if (!i || card.order || card.choices.length !== 3) return card
    // Reverse the cycle regularly so alternate turns have different traps.
    const phase = i + id
    const slot = (phase + Math.floor(phase / 4)) % 2
    const alt = alternatives(id, card)?.[slot]
    if (alt == null || card.choices.includes(String(alt))) return card
    return { ...card, choices: card.choices.with(slot + 1, String(alt)) }
  })
}
