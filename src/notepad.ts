import { $, btn, icon, on, round } from './ui'

// Keep marks only while this task is open. No canvas snapshots leave the browser.
export function sketchpad() {
  const pad = $('notes')
  pad.innerHTML = `<canvas width="1200" height="420" aria-label="Draw your working"></canvas><div>${round('erase', 'RotateCcw', 'Undo stroke')}${btn('clear', 'Clear', 'glass')}${btn('hide', 'Done', 'blue')}</div>`
  const canvas = pad.querySelector('canvas')!
  const ctx = canvas.getContext('2d')!
  type Point = [number, number]
  const strokes: Point[][] = []
  let pen: number | undefined
  const point = (e: PointerEvent): Point => {
    const rect = canvas.getBoundingClientRect()
    return [
      ((e.clientX - rect.left) * canvas.width) / rect.width,
      ((e.clientY - rect.top) * canvas.height) / rect.height,
    ]
  }
  ctx.strokeStyle = '#ffec66'
  ctx.lineWidth = 7
  ctx.lineCap = ctx.lineJoin = 'round'
  function paint(stroke: Point[]) {
    ctx.beginPath()
    ctx.moveTo(...stroke[0])
    for (const p of stroke) ctx.lineTo(...p)
    ctx.stroke()
  }
  canvas.onpointerdown = (e) => {
    if (pen !== undefined) return
    pen = e.pointerId
    canvas.setPointerCapture(pen)
    strokes.push([point(e)])
    paint(strokes.at(-1)!)
  }
  canvas.onpointermove = (e) => {
    if (e.pointerId !== pen) return
    const path = strokes.at(-1)!
    path.push(point(e))
    paint(path.slice(-2))
  }
  canvas.onlostpointercapture = () => {
    pen = undefined
  }
  on('erase', () => {
    if (pen !== undefined) return
    strokes.pop()
    ctx.clearRect(0, 0, canvas.width, canvas.height)
    for (const stroke of strokes) paint(stroke)
  })
  on('clear', () => {
    if (pen !== undefined) return
    strokes.length = 0
    ctx.clearRect(0, 0, canvas.width, canvas.height)
  })
  function toggle() {
    pad.hidden = !pad.hidden
    $('note').setAttribute('aria-expanded', String(!pad.hidden))
    if (!pad.hidden) pad.scrollIntoView({ block: 'nearest' })
    else $('note').focus()
  }
  on('note', toggle)
  on('hide', toggle)
}

export function marker() {
  const words = $('challenge').querySelector('.source p')!
  words.innerHTML = words
    .textContent!.split(' ')
    .map((word) => `<span>${word}</span>`)
    .join(' ')
  const toggle = () => {
    const active = words.classList.toggle('marking')
    $('note').setAttribute('aria-pressed', String(active))
    $('note').innerHTML = active ? icon('Check') + 'Done' : icon('Highlighter') + 'Mark clues'
    $('notes').hidden = !active
    $('notes').textContent = 'Tap a word to highlight it. Tap again to remove the mark.'
  }
  on('note', toggle)
  words.querySelectorAll('span').forEach(
    (word) =>
      (word.onclick = () => {
        if (words.classList.contains('marking')) word.classList.toggle('marked')
      }),
  )
}
