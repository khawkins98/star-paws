// Source order is authoritative. The station shuffles buttons as it displays the card.
export function choose(text, ask, choices, hint, why) {
  return { text, ask, choices, hint, why }
}

export function build(text, ask, pieces, hint, why) {
  return { ...choose(text, ask, pieces, hint, why), order: true }
}
