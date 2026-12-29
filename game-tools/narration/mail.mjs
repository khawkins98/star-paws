import { readFileSync } from 'node:fs'
import { reading } from './read.mjs'

// The text and branch order live in one place. Only Mallow’s three lines
// per island are voiced here. The other two lines are the player’s choices.
const letters = JSON.parse(readFileSync(new URL('../../godot/sky/letters.json', import.meta.url), 'utf8'))

function speak(line) {
  const text = line
    .replace('D_t', 'Dee, blank, tee')
    .replace('the ‘o’ in Dot', 'the letter Oh in Dot')
    // Without the spelling, the sign’s joke disappears in speech.
    .replace('‘Keep write’.', 'Keep write. Double you, ar, eye, tee, ee.')
    .replace('I turn right.', 'I turn right. Ar, eye, gee, aitch, tee.')
    .replace('You read that just right', 'You red that just right')
    .replace('CLONK', 'clonk')
    .replaceAll('TING', 'Ting')
    .replace('LOT', 'lot')
    .replace('ALL FIVE', 'all five')
  return reading(null, { text, ask: '' })
}

export const mail = letters.map(({ text, replies }) => {
  if (replies.length !== 2) throw new Error('Each island needs two replies')
  return [text, ...replies.map(({ result }) => result)].map(speak)
})
