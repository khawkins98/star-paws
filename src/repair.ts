import { asset } from './asset'
import { $, btn, burst, icon, img, on, panel, replayBtn } from './ui'
import { dialogue, options, type Task } from './data/missions'
import { chirp, narrationTime, speak } from './sound'
import { type Scene } from './save'
import './repair.css'

type Advance = (method: string) => { text: string; go: () => void }

export function repair(task: Task, scene: Scene, step: number, done: Advance) {
  const demo = scene === 'demo',
    lab = step === -1
  const { each } = task
  const groups = demo ? (each === 2 ? 2 : 3) : task.groups
  const total = each * groups
  const build = !demo && task.build
  const cue = demo ? (each === 2 ? 4 : each === 5 ? 8 : 10) : build ? 6 : step === 0 ? 5 : 15
  const timing = each === 2 ? [5.9, 6.65] : each === 5 ? [5.55, 6.25, 7.07] : [4.18, 4.87, 5.72]
  let frame = 0,
    lit = 0,
    miss = false,
    help = false,
    solved = false
  const title = demo ? 'Count with Pip' : task.title
  const question = build
    ? `Make <b>${total} cells</b>. How many pods?`
    : demo
      ? `<b>${groups} pods</b> with <b>${each} cells</b> each`
      : 'How many cells altogether?'
  const note = build
    ? `Add pods of ${each} until you have ${total} cells.`
    : `${groups} pods · ${each} cells each · Tap a pod to count.`
  $('repair').innerHTML = `
    <div class="console">
      <div class="comms">${img('pip')}<div><small>${lab ? 'Power lab' : demo ? 'Pip’s tip' : 'Power pods'}</small><h2>${title}</h2></div>${replayBtn()}</div>
      <div class="screen">
        <h3 id="question">${question}</h3>
        <div id="pods" class="size${each}"></div>
        <div id="readout" role="status"></div>
      </div>
      <div id="actions"></div>
      <div id="hint"></div>
    </div>`
  function pod(i: number) {
    const empty = build && i >= lit
    return `<button class="pod${empty ? ' empty' : ''}" aria-label="Pod ${i + 1}, ${empty ? 'empty' : each + ' cells'}" id="pod${i}" ${demo ? 'disabled' : ''}>
      <span class="cells">${'<i></i>'.repeat(each)}</span><strong></strong>
    </button>`
  }
  $('pods').innerHTML = Array.from({ length: build ? 5 : groups }, (_, i) => pod(i)).join('')
  function light(n: number, animate = true) {
    if (n === lit) return
    if (animate) chirp(380 + n * 84, 540 + n * 100, 0.24)
    lit = n
    for (let i = 0; i < (build ? 5 : groups); i++) {
      const p = $('pod' + i)
      p.classList.toggle('on', i < n)
      if (build) {
        p.classList.toggle('empty', i >= n)
        p.setAttribute('aria-label', `Pod ${i + 1}, ${i >= n ? 'empty' : each + ' cells'}`)
      }
      p.querySelector('strong')!.textContent = i < n ? String((i + 1) * each) : ''
    }
  }
  function advance() {
    const next = done(miss ? 'With help' : help ? 'Counted along' : build ? 'Built pods' : 'First pick')
    $('actions').innerHTML = btn('next', next.text + icon('ChevronRight'), 'gold')
    on('next', next.go)
  }
  function expression(face: string) {
    const pip = $('repair').querySelector<HTMLImageElement>('.pip')!
    pip.src = asset('/art/' + face + '.webp')
  }
  function success() {
    expression('wink')
    solved = true
    cancelAnimationFrame(frame)
    light(groups, false)
    const result = build ? `${total} ÷ ${each} = ${groups} pods` : `${groups} × ${each} = ${total} cells`
    $('question').textContent = step % 3 === 2 ? 'Rescue beam ready!' : lab ? 'Ship charged!' : 'Power on!'
    $('readout').innerHTML = `<b>${result}</b>`
    $('hint').innerHTML = lab
      ? `<div class="row">${img('spark')} +3 sparks</div>`
      : `${groups} groups of ${each} make ${total}.`
    if (!lab && step % 3 !== 2)
      $('hint').innerHTML = icon('Magnet') + ' Tap Magnet next flight to pull in sparks!'
    $('repair').classList.add('powered')
    $('pods')
      .querySelectorAll('button')
      .forEach((p) => (p.disabled = true))
    advance()
    const cheer = step % 3 === 2 ? 16 : step % 2 === 0 ? 14 : 18
    speak(cheer)
    on('replay', () => speak(cheer))
    burst()
    chirp(300, 1060, 0.4)
  }
  function countDemo() {
    cancelAnimationFrame(frame)
    light(0, false)
    speak(cue)
    let clock = 0,
      last = performance.now()
    function tick(now: number) {
      if (!panel.open) clock += (now - last) * 0.001
      last = now
      const t = narrationTime()
      const n =
        t === null ? Math.min(groups, Math.floor(clock / 0.7)) : timing.filter((sec) => sec <= t).length
      light(n)
      if (n < groups) frame = requestAnimationFrame(tick)
    }
    frame = requestAnimationFrame(tick)
  }
  function togglePod() {
    help = true
    light(lit === groups ? 1 : lit + 1)
    if (lit === groups) {
      speak()
      $('hint').textContent = Array(groups).fill(each).join(' + ') + ' = ' + total
    } else if (!$('help')) $('hint').textContent = 'Tap any pod to light the next group.'
    $('readout').innerHTML =
      lit === groups
        ? `<b>${total} cells</b> · Pick that total below.`
        : `${lit * each} cells lit. Tap to add ${each} more.`
  }
  function showHint() {
    expression('support')
    if (build) {
      help = true
      $('hint').textContent = `Count by ${each}s. Each tap adds one whole pod.`
      if (!lit) change(1)
      speak(6)
    } else {
      help = true
      if (lit === groups) return
      speak(13)
      $('hint').textContent = 'Tap any pod to light the next group.'
      if (!lit) togglePod()
    }
  }
  function change(n: number) {
    light(n)
    const diff = total - lit * each
    $('readout').innerHTML =
      `<b>${lit} ${lit === 1 ? 'pod' : 'pods'} · ${lit * each} cells</b>${diff === 0 ? ' · Ready!' : diff < 0 ? ' · Take one off.' : ''}`
    $<HTMLButtonElement>('minus').disabled = lit === 0
    $<HTMLButtonElement>('plus').disabled = lit === 5
    $('charge').classList.toggle('ready', diff === 0)
    if (diff === 0) {
      speak()
      $('hint').textContent = 'Tap Charge to send the power!'
    } else if (!$('help'))
      $('hint').textContent = diff > 0 ? each + ' cells per pod · Tap + Pod.' : 'Tap minus to take a pod off.'
  }
  if (scene === 'charged') {
    success()
  } else if (demo) {
    $('readout').innerHTML = `<b>${Array(groups).fill(each).join(' + ')} = ${total}</b> cells`
    $('hint').textContent = dialogue[cue]
    advance()
    on('replay', countDemo)
    countDemo()
  } else {
    speak(cue)
    on('replay', () => speak(cue))
    $('hint').innerHTML = btn('help', icon('Lightbulb') + 'Help me', 'help')
    on('help', showHint)
    if (build) {
      $('actions').innerHTML =
        btn('minus', icon('Minus'), 'blue') +
        btn('plus', icon('Plus') + 'Pod', 'blue') +
        btn('charge', icon('Zap') + 'Charge', 'gold')
      $('minus').setAttribute('aria-label', 'Remove pod')
      $('plus').setAttribute('aria-label', 'Add pod')
      change(0)
      $('hint').insertAdjacentHTML('afterbegin', `<span>${each} cells per pod</span>`)
      for (let i = 0; i < 5; i++) on('pod' + i, () => change(i < lit ? lit - 1 : lit + 1))
      on('minus', () => change(lit - 1))
      on('plus', () => change(lit + 1))
      on('charge', () => {
        if (lit === groups) return success()
        miss = true
        $('readout').textContent =
          `${lit * each} cells. ${lit < groups ? 'Add' : 'Remove'} a pod to get closer to ${total}.`
        if (lit < groups) speak(6)
        else speak()
      })
    } else {
      $('readout').textContent = note
      for (let i = 0; i < groups; i++) on('pod' + i, togglePod)
      const choices = options(task)
      $('actions').innerHTML = choices.map((n) => btn('answer' + n, String(n), 'blue answer')).join('')
      choices.forEach((n) =>
        on('answer' + n, () => {
          if (solved) return
          if (n === total) return success()
          miss = true
          showHint()
          $('readout').innerHTML =
            lit === groups
              ? `<b>${total} cells</b> · Choose the matching number.`
              : `${n} is ${n > total ? 'too many' : 'too few'}. Count by ${each}s with Pip.`
          $('answer' + n).setAttribute('disabled', '')
        }),
      )
    }
  }
  return () => cancelAnimationFrame(frame)
}
