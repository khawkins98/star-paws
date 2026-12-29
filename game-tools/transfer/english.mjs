import { ghost } from './ghost.mjs'
import { library } from './library.mjs'
import { lantern } from './lantern.mjs'

const bank = new Map(
  Object.entries({ ...ghost, ...library, ...lantern }).map(([id, cards]) => [Number(id), cards]),
)

/** Fresh cases for the same reading station. Return independent copies for each compilation. */
export function transfer(id) {
  return (bank.get(id) ?? []).map((card) => ({ ...card, choices: [...card.choices] }))
}
