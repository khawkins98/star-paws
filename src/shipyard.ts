import { place, chassis, fixed, plans, remember, twin, wingPuzzle } from './blueprint'
import { state } from './save'
import { $, btn, burst, icon, img, on, round } from './ui'
import { chirp } from './sound'
import { paints } from './data/missions'
import './shipyard.css'

const palette = ['Empty', 'Ship paint', 'Pearl', 'Ice', 'Sun']
function block(colour: string, i: number) {
  if (i === 17) return '<i class="canopy"></i>'
  if (i === 36 || i === 40) return '<i class="jet"></i>'
  return colour === '0'
    ? ''
    : '<i class="block b' +
        colour +
        '">' +
        (colour === '4' ? icon('Sparkles') : i === 24 ? icon('PawPrint') : '') +
        '</i>'
}
export function shipyard(leave: () => void, reward: () => void) {
  const box = $('builder')
  const history: string[] = []
  let paint = '1',
    mirror = true,
    puzzle = false,
    hint = -1
  let roundData = wingPuzzle(plans.round)
  let layout = plans.draft
  box.style.setProperty('--coat', paints[state.paint].color)
  box.innerHTML = `
   <div id="grid" role="group" aria-label="Ship viewed from above">${Array.from(layout, (_, i) => '<button id="cell' + i + '"></button>').join('')}</div>
   <div class="build-tools">
     <small>Star Paws · Hangar</small>
     <h2 id="yard-title"></h2>
     <div class="row tip">${img('bit')}<p role="status" id="tip"></p></div>
     <div id="tools"></div>
     <div class="row" id="buildActions"></div>
   </div>`

  function draw() {
    for (let i = 0; i < 42; i++) {
      const cell = $<HTMLButtonElement>('cell' + i)
      cell.innerHTML = block(layout[i], i)
      cell.disabled = fixed(i) || (puzzle && (i % 7 < 3 || layout[i] !== '0' || layout === roundData.full))
      const label = fixed(i) ? (i === 36 || i === 40 ? 'Engine' : 'Cockpit') : palette[Number(layout[i])]
      cell.setAttribute(
        'aria-label',
        'Row ' + (Math.floor(i / 7) + 1) + ', column ' + ((i % 7) + 1) + ', ' + label,
      )
      cell.classList.toggle('match', hint !== -1 && i === hint)
      cell.classList.toggle('example', hint !== -1 && i === twin(hint))
    }
    if (!puzzle) {
      $<HTMLButtonElement>('erase').disabled = !history.length
      $('mirror').setAttribute('aria-pressed', String(mirror))
      $('mirror').innerHTML = icon('FlipHorizontal') + (mirror ? 'Mirror on' : 'Mirror off')
      for (let i = 1; i <= 4; i++) $('ink' + i).setAttribute('aria-pressed', String(String(i) === paint))
    }
  }

  function equip() {
    remember({ ship: layout })
    leave()
    burst()
  }
  function workshop() {
    puzzle = false
    layout = plans.draft
    hint = -1
    $('yard-title').textContent = 'Build a ship'
    $('tip').textContent = 'Pick a block and tap a square. Tap the same block to take it off.'
    $('tools').innerHTML = `
      <div class="row inks">${palette
        .slice(1)
        .map(
          (colour, i) =>
            '<button id="ink' +
            (i + 1) +
            '" aria-label="' +
            colour +
            '">' +
            block(String(i + 1), -1) +
            '</button>',
        )
        .join('')}
      ${round('erase', 'RotateCcw', 'Undo')}</div>
      <div class="row">${btn('mirror', 'Mirror on', 'glass')}${btn('empty', 'Clear', 'glass')}</div>`
    $('buildActions').innerHTML =
      btn('pattern', 'Wing puzzle') + btn('useShip', icon('Rocket') + 'Use ship', 'gold')
    for (let i = 1; i <= 4; i++)
      on('ink' + i, () => {
        paint = String(i)
        draw()
      })
    on('mirror', () => {
      mirror = !mirror
      $('tip').textContent = mirror
        ? 'Your next tap builds on both sides.'
        : 'Now you can change one block at a time.'
      draw()
    })
    on('erase', () => {
      layout = history.pop() ?? layout
      remember({ draft: layout })
      draw()
    })
    on('empty', () => update(chassis))
    on('useShip', equip)
    on('pattern', start)
    draw()
  }
  function update(next: string) {
    if (next === layout) return
    if (history.length >= 80) history.shift()
    history.push(layout)
    layout = next
    remember({ draft: layout })
    draw()
  }

  function start() {
    puzzle = true
    hint = -1
    roundData = wingPuzzle(plans.round)
    layout = roundData.start
    $('yard-title').textContent = 'Mirror the wing'
    $('tip').textContent = 'The top blocks match. Tap squares on the right to copy the left wing.'
    $('tools').innerHTML = '<p id="blocks-left"></p>'
    $('buildActions').innerHTML =
      btn('free', 'Free build', 'glass') + btn('wingHint', icon('Lightbulb') + 'Hint', 'gold')
    on('free', workshop)
    on('wingHint', help)
    progress()
  }
  function help() {
    hint = roundData.gaps.find((i) => layout[i] === '0') ?? -1
    if (hint < 0) return
    const count = (hint % 7) - 3
    $('tip').textContent =
      'Stay on the same row. Count ' +
      count +
      (count === 1 ? ' square' : ' squares') +
      ' from the middle on each side.'
    draw()
  }
  function progress() {
    hint = -1
    draw()
    const gaps = roundData.gaps.filter((i) => layout[i] === '0').length
    $('blocks-left').textContent =
      gaps === 0 ? 'Wings ready!  +5 sparks' : gaps === 1 ? 'One more block!' : gaps + ' blocks to go'
    if (gaps) return
    remember({ round: plans.round + 1 })
    chirp(380, 1400, 0.42)
    burst()
    reward()
    $('tip').textContent = 'Both wings match like a reflection in a mirror. That’s symmetry!'
    $('buildActions').innerHTML =
      btn('free', 'Free build', 'glass') + btn('more', 'Another') + btn('useShip', 'Use ship', 'gold')
    on('free', workshop)
    on('more', start)
    on('useShip', equip)
  }
  for (let i = 0; i < 42; i++)
    on('cell' + i, () => {
      if (!puzzle) {
        const value = layout[i] === paint ? '0' : paint
        update(place(layout, i, value, mirror))
        chirp(240, value === '0' ? 140 : 545, 0.12)
        return
      }
      if (roundData.full[i] === '0') return help()
      layout = place(layout, i, roundData.full[i], false)
      chirp(320, 750, 0.13)
      const row = Math.floor(i / 7)
      const sameRow = roundData.gaps.some((k) => layout[k] === '0' && Math.floor(k / 7) === row)
      $('tip').textContent = sameRow
        ? 'A match! There’s another missing block on this row.'
        : 'That row matches! Look for another block without a partner.'
      progress()
    })
  workshop()
}
