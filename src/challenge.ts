import { marker, sketchpad } from './notepad'
import type { Challenge } from './data/quest'
import { $, btn, burst, icon, img, on, round } from './ui'
import { chirp, speak } from './sound'

import './challenge.css'

function model(v: Challenge['visual']) {
  if (!v) return ''
  if (v.kind === 'fraction') {
    return `<div class="fraction" role="img" aria-label="${v.lit} of ${v.total} equal parts shaded">${Array.from({ length: v.total }, (_, i) => `<i class="${i < v.lit ? 'filled' : ''}"></i>`).join('')}</div>`
  }
  if (v.kind === 'groups') {
    return `<div class="blocks" role="img" aria-label="${v.count} groups of ${v.each}">${('<div>' + '<b></b>'.repeat(v.each) + '</div>').repeat(v.count)}</div>`
  }
  const hand = (angle: number, length: number, width: number, color: string) =>
    `<path d="M0 4 V-${length}" stroke="${color}" stroke-linecap="round" stroke-width="${width}" transform="rotate(${angle})"/>`
  return `<svg class="clock" role="img" aria-label="Clock showing ${v.hour}:${String(v.minute).padStart(2, '0')}" viewBox="-61 -61 122 122"><circle r="58" fill="#fcfcff" stroke="#52e4ff" stroke-width="5"/>${Array.from(
    { length: 12 },
    (_, i) => {
      const a = (i / 6) * Math.PI
      return `<text fill="#091852" font-size="12" text-anchor="middle" x="${44 * Math.sin(a)}" y="${-44 * Math.cos(a) + 4}">${i || 12}</text>`
    },
  ).join(
    '',
  )}${hand((v.hour + v.minute / 60) * 30, 21, 6, '#0c275e')}${hand(v.minute * 6, 35, 3.8, '#da421e')}<circle r="3" fill="#ffb400"/></svg>`
}
function shuffle(choices: string[]) {
  const order = choices.map((_, i) => i)
  for (let i = order.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[order[i], order[j]] = [order[j], order[i]]
  }
  return order
}
type Result = 'First try' | 'Hint' | 'Retry'
export function challenge(
  q: Challenge,
  reading: boolean,
  label: string,
  nextText: string,
  solved: boolean,
  win: (r: Result) => void,
  next: () => void,
) {
  let result: Result = 'First try'
  const order = shuffle(q.choices)
  if (q.order && order.every((v, i) => q.choices[v] === q.choices[i])) order.reverse()
  const chosen: number[] = []
  const tiles = !!q.order
  const answer = tiles
    ? q.choices.join(q.choices.some((item) => /^\d/.test(item)) ? ' → ' : ' ')
    : q.choices[0]
  $('challenge').innerHTML =
    `<div class="comms">${img('pip')}<div><small>${label}</small><h2>${q.title}</h2></div><div class="mini">${icon(tiles ? 'Wrench' : 'Sparkles')}</div></div>
 <div class="screen"><div class="source"><p>${q.text}</p>${model(q.visual)}</div><h3>${q.ask}</h3>
 ${tiles ? '<div id="assembled" aria-live="polite"></div>' : ''}</div>
 <div id="notes" hidden></div>
 <div id="choices" class="${tiles ? 'pieces' : 'decisions'}">${order.map((i) => btn('item' + i, q.choices[i], 'blue')).join('')}</div>
 <div id="feedback" role="status"></div>
 <div id="commands">${btn('note', reading ? icon('Highlighter') + 'Mark clues' : icon('Pencil') + 'Draw', 'help')}${btn('clue', icon('Lightbulb') + 'Hint', 'help')}${tiles ? round('undo', 'RotateCcw', 'Undo last piece') + btn('send', 'Check' + icon('Check'), 'gold') : ''}</div>`
  function hint() {
    if (result === 'First try') result = 'Hint'
    speak(32)
    $('feedback').textContent = q.hint
    $('clue').hidden = true
    $('challenge').querySelector('.pip')!.outerHTML = img('support', 'pip')
  }
  function finish() {
    speak()
    if (!solved) {
      win(result)
      solved = true
      burst()
      chirp(370, 1400, 0.48)
    }
    $('challenge').querySelector('.pip')!.outerHTML = img('wink', 'pip')
    $('challenge').querySelector('.screen')!.innerHTML =
      `<h3 class="solution">${icon('Check')} ${answer}</h3><p>${q.why}</p>`
    $('choices').remove()
    $('notes').remove()
    $('feedback').innerHTML = `<div class="row">${img('spark')} +3 sparks</div>`
    $('commands').innerHTML = btn('next', nextText + icon('ChevronRight'), 'gold')
    on('next', next)
    if (nextText === 'Fly on') speak(18)
    if (document.activeElement?.matches(':focus-visible')) $('next').focus({ preventScroll: true })
  }
  if (solved) {
    finish()
    return
  }
  if (reading) marker()
  else sketchpad()
  on('clue', hint)
  if (!tiles) {
    for (const i of order)
      on('item' + i, () => {
        if (i === 0) {
          finish()
          return
        }
        $<HTMLButtonElement>('item' + i).disabled = true
        result = 'Retry'
        hint()
        if ($('choices').querySelectorAll('button:enabled').length === 1) {
          $('feedback').textContent = 'Tap “' + q.choices[0] + '” to see how it works.'
        }
      })
    return
  }
  const send = $<HTMLButtonElement>('send')
  const undo = $<HTMLButtonElement>('undo')
  function render() {
    undo.disabled = !chosen.length
    send.disabled = chosen.length !== order.length
    $('assembled').innerHTML = chosen.length
      ? chosen.map((i) => `<span>${q.choices[i]}</span>`).join(' ')
      : '<em>Tap the pieces in order</em>'
    order.forEach((i) => ($<HTMLButtonElement>('item' + i).disabled = chosen.includes(i)))
  }
  on('undo', () => {
    chosen.pop()
    render()
  })
  for (const i of order)
    on('item' + i, () => {
      chosen.push(i)
      render()
      chirp(420, 610 + chosen.length * 60, 0.16)
    })
  let tries = 0
  on('send', () => {
    const wrong = chosen.findIndex((v, i) => q.choices[v] !== q.choices[i])
    if (wrong === -1) return finish()
    result = 'Retry'
    hint()
    // Preserve the correct start. Give one extra piece on each repeated mismatch.
    chosen.length = wrong
    if (++tries > 1) {
      const matching = order.find((i) => !chosen.includes(i) && q.choices[i] === q.choices[wrong])
      if (matching !== undefined) chosen.push(matching)
    }
    render()
    $('feedback').textContent = (chosen.length ? 'Keep this start. ' : '') + q.hint
  })
  speak(31)
  render()
}
