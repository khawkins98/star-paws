import { asset } from './asset'
import './base.css'
import './scenes.css'
import { $, btn, burst, counter, game, icon, img, on, panel, replayBtn, round, sky } from './ui'
import { state as s, save, canSave, type Scene } from './save'
import { dialogue, missions, paints, stars, zones, practice, type Task } from './data/missions'
import { boost, chirp, music, pauseAudio, refreshAudio, replay, speak, unlock } from './sound'
import { challenge } from './challenge'
import { books, tracks, keep, checkpoint, type Phase } from './tracks'
import { repair } from './repair'
import { shipyard } from './shipyard'
import { equipped, remember } from './blueprint'
let cleanup = () => {}
let skipFlight: (() => void) | undefined
let suspend = (_paused: boolean) => {}
let world = 0
let playing = false
let returning: () => void
const resume = () => (s.active === -1 ? adventures() : s.active === 0 ? story(s.scene) : quest(s.active - 1))
const fresh = () =>
  s.active === -1 || (s.active === 0 ? s.scene === 'medal' : tracks[s.active - 1].phase === 'badge')
const header = (left: string = '', buttons: string = round('pause', 'Pause', 'Pause')) =>
  `<header><div class="row">${left}</div><div class="right">${buttons}</div></header>`
const homeButton = () => round('home', 'House', 'Home')
const muteButton = () =>
  round('sound', s.sound ? 'Volume2' : 'VolumeX', s.sound ? 'Mute sound' : 'Turn on sound')
const art = (name: string) => `<div class="bg" style="--art:url(${asset('/art/' + name + '.webp')})"></div>`
const tag = () => `<span class="location">${zones[world]}<i></i>${(s.step % 3) + 1} / 3</span>`

function page(cls: string, html: string, track = false) {
  if (panel.open) close()
  skipFlight = undefined
  cleanup()
  cleanup = () => {}
  suspend = () => {}
  speak()
  music(track)
  game.className = cls
  game.innerHTML = html
  game.scrollTop = 0
  $('effects').replaceChildren()
  if ($('home')) on('home', home)
  if ($('pause')) on('pause', pause)
  if ($('replay')) on('replay', replay)
  if ($('sound')) on('sound', toggle)
  playing = !!$('pause')
  if (document.activeElement !== document.body) (document.activeElement as HTMLElement)?.blur()
}
function toggle() {
  s.sound = !s.sound
  save()
  refreshAudio()
  $('sound').outerHTML = muteButton()
  on('sound', toggle)
  if (s.sound) unlock()
}
function home() {
  page(
    'title',
    `<div class="bg"></div>${sky()}${header(`<button class="pilot" id="profile" title="My badges"><i>${icon('PawPrint')}</i>Lucian</button>`, muteButton() + round('settings', 'Settings', 'Settings'))}
    <div class="titlebox">
    ${img('logo', 'logo', 'Star Paws')}
    ${btn('play', icon('Play') + (fresh() ? 'PLAY' : 'CONTINUE'), 'gold')}
    <div class="row ${fresh() ? '' : 'returning'}">${btn('hangar', icon('Rocket') + 'Hangar', 'glass')}${btn('shortcuts', icon('Zap') + 'Quick play', 'glass')}${fresh() ? '' : btn('map', icon('Map') + 'Missions', 'glass')}</div>
    </div>`,
  )
  on('profile', profile)
  on('settings', () => settings(home))
  on('play', () => (fresh() ? adventures() : resume()))
  on('shortcuts', quick)
  if (!fresh()) on('map', adventures)
  on('hangar', hangar)
}
document.addEventListener(
  'click',
  (e) => {
    if ((e.target as Element).closest('button')) {
      unlock()
      chirp(460, 700, 0.09, 0.047)
    }
  },
  true,
)
home()

function modal(title: string, html: string, back = close) {
  pauseAudio(true)
  suspend(true)
  returning = back
  panel.innerHTML = `${round('close', 'X', 'Close')}<h2 id="heading">${title}</h2>${html}`
  if (!panel.open) panel.showModal()
  else $('close').focus()
  panel.scrollTop = 0
  on('close', back)
}
function close() {
  panel.close()
  panel.replaceChildren()
  suspend(false)
  pauseAudio(false)
  refreshAudio()
}
function pause() {
  modal(
    'Paused',
    `<div class="stack">${btn('resume', icon('Play') + 'Resume', 'gold')}${btn('settings', icon('Settings') + 'Settings')}${skipFlight ? btn('skip', 'Skip flight', 'glass') : ''}${btn('toHangar', icon('Rocket') + 'Hangar', 'glass')}${btn('exit', icon('House') + 'Home', 'glass')}</div><p class="note">${canSave ? ($('air') ? 'Sparks saved. Come back to restart this flight.' : $('next') ? 'Progress saved. Come back here any time.' : 'Progress saved. This puzzle restarts if you leave.') : 'Keep this tab open. Browser saving is off.'}</p>`,
  )
  on('resume', close)
  on('settings', () => settings(pause))
  on('exit', home)
  on('toHangar', hangar)
  if (skipFlight) on('skip', skipFlight)
}
function settings(back: () => void) {
  const switches = {
    sound: 'All sound',
    music: 'Music',
    voice: 'Voices',
    effects: 'Sound effects',
    reduced: 'Less motion',
  } as const
  const keys = Object.keys(switches) as (keyof typeof switches)[]
  modal(
    'Settings',
    keys
      .map(
        (k) =>
          `<button id="s-${k}" role="switch" class="setting" aria-checked="${s[k]}">${switches[k]}<i></i></button>`,
      )
      .join('') +
      `<div class="stack">${btn('guide', 'Grown-ups', 'glass')}${btn('done', 'Done', 'gold')}</div>`,
    back,
  )
  for (const k of keys)
    on('s-' + k, () => {
      s[k] = !s[k]
      if (s[k] && ['music', 'voice', 'effects'].includes(k)) s.sound = true
      for (const key of keys) $('s-' + key).setAttribute('aria-checked', String(s[key]))
      save()
      refreshAudio()
    })
  on('guide', () => guide(() => settings(back)))
  on('done', back)
}
function guide(back: () => void) {
  modal(
    'Flight log',
    `<p>Each pod holds an equal group. Ask “How many pods? How many in each? Can you check by counting?”</p>
  <ol>${missions.map(({ groups, each, build }, i) => `<li>${build ? `${groups * each} ÷ ${each} = ${groups} pods` : `${groups} × ${each} = ${groups * each} cells`} <b>${s.records[i] || '—'}</b></li>`).join('')}</ol>
  ${books
    .map(
      (book, k) =>
        `<details><summary>${book.name} · ${tracks[k].records.filter(Boolean).length}/27</summary><ol>${Array.from(
          { length: 27 },
          (_, i) => {
            const q = book.get(i, tracks[k].seed)
            return `<li>${q.skill} · ${q.order ? q.choices.join(' ') : q.choices[0]} <b>${tracks[k].records[i] || '—'}</b></li>`
          },
        ).join('')}</ol>${book.strategies[tracks[k].reflection] || ''}</details>`,
    )
    .join('')}
  <p>These are the last ways Lucian solved each repair. A first pick may be a guess. Try another example in Quick play.</p>
  ${s.strategy ? `<p class="note">Lucian chose “${['I counted cells', 'I counted in groups', 'I knew it'].includes(s.strategy) ? s.strategy : ''}”.</p>` : ''}
  <p class="note">${canSave ? 'Progress stays in this browser on this device.' : 'Browser saving is unavailable.'} Less motion reduces effects on the next flight. Flying is always optional.</p>
  <div class="stack">${btn('done', 'Back')}</div>`,
    back,
  )
  on('done', back)
}
panel.oncancel = (e) => {
  e.preventDefault()
  returning()
}
window.addEventListener('keydown', (e) => {
  if (panel.open || e.repeat) return
  if (e.code === 'Space' && $('magnet') && document.activeElement === document.body) {
    e.preventDefault()
    $('magnet').click()
  }
  if (e.key === 'Escape') {
    if (playing) pause()
    else if ($('home')) $('home').click()
  }
})
document.addEventListener('visibilitychange', () => {
  if (document.hidden && playing && !panel.open) pause()
  refreshAudio()
})
function restart() {
  s.step = 0
  story('intro')
}
function story(scene: Scene) {
  s.active = 0
  s.scene = scene
  world = Math.floor(s.step / 3)
  save()
  switch (scene) {
    case 'intro':
      return cutscene(1, 'intro', 'Next', () => story('briefing'))
    case 'briefing':
      return cutscene(2, 'intro', 'Let’s fly!', () => story('flight'))
    case 'flight':
      return flight(false)
    case 'demo':
    case 'puzzle':
    case 'charged':
      return puzzle()
    case 'rescue':
      return rescue()
    case 'ending':
      return cutscene(12, 'end', 'My badge', () => story('medal'))
    case 'medal':
      return medal()
  }
}
function voiced(line: number) {
  return line <= 18 || line >= 25
}
function speech(line: number, label: string) {
  return `<div class="speech">${img([1, 25, 28].includes(line) ? 'surprise' : line === 2 || (line >= 19 && line % 2 === 1) ? 'pip' : [12, 24, 30].includes(line) ? 'wink' : 'cheer', 'pip')}<div><div class="who">Pip ${voiced(line) ? replayBtn() : '<small>Text message</small>'}</div><p>${dialogue[line]}</p></div>${btn('next', label + icon('ChevronRight'), 'gold')}</div>`
}
function cutscene(line: number, picture: string, label: string, next: () => void) {
  page('movie ' + picture, art(picture) + sky() + header() + speech(line, label))
  on('next', next)
  if (voiced(line)) speak(line)
  if ([12, 24, 30].includes(line)) burst()
  if ([1, 19, 25].includes(line)) void import('./flight').catch(() => {})
}
function rescue() {
  const last = world === 2
  page(
    'movie rescue',
    art('zone' + world) +
      sky() +
      header(counter(s.sparks)) +
      `<div class="rescued"><div class="ray"></div>${img('star', 'baby star' + world)}<h1>${stars[world]} is safe!</h1></div>` +
      (last
        ? btn('next', 'Take them home' + icon('PawPrint'), 'gold')
        : speech(world === 0 ? 7 : 9, 'Next flight')),
  )
  const appear = () => {
    burst(innerWidth * 0.5, innerHeight * 0.32, 68)
    chirp(330, 1200, 0.6)
  }
  const timer = setTimeout(appear, s.reduced ? 0 : 580)
  cleanup = () => clearTimeout(timer)
  if (!last) speak(world === 0 ? 7 : 9)
  on('next', () => {
    if (last) {
      s.completed = true
      story('ending')
    } else {
      s.step++
      story('flight')
    }
  })
}
function medal() {
  s.badges |= 1
  save()
  page(
    'medal centered',
    art('end') +
      sky() +
      header(homeButton(), counter(s.sparks)) +
      `
  <div class="card">${img('medal0', 'earned')}
  <small>Star Paws · Rescue crew</small><h1>Captain Lucian</h1>
  <div class="row">${stars.map((n, i) => img('star', 'star' + i, n)).join('')}</div>
  <h3>What helped with the pods?</h3>
  <div class="row answers">${['I counted cells', 'I counted in groups', 'I knew it'].map((t, i) => btn('method' + i, t, 'glass')).join('')}</div>
  <div class="row">${btn('map', icon('Map') + 'Missions')}${btn('hangar', icon('Rocket') + 'Hangar', 'gold')}</div></div>`,
  )
  for (let i = 0; i < 3; i++)
    on('method' + i, () => {
      s.strategy = $('method' + i).textContent || ''
      save()
      burst()
      game.querySelector('.answers')!.innerHTML = '<p>Thanks, Captain! Ready for another flight?</p>'
    })
  on('map', adventures)
  on('hangar', hangar)
  burst()
}
function mapScreen(freeOnly = false) {
  const current = Math.floor(s.step / 3)
  page(
    'missions centered',
    art('zone2') +
      sky() +
      header(homeButton(), counter(s.sparks)) +
      `
   <section><small>Star map</small><h1>${freeOnly ? 'Free flight' : 'Star Rescue'}</h1>
   <div class="routes">${zones
     .map((name, i) => {
       const saved = s.completed || s.unlocked > i
       const open = freeOnly || i <= s.unlocked || s.completed
       return `<button id="mission${i}" class="card route ${open ? '' : 'locked'}" ${open ? '' : 'disabled'} style="--art:url(${asset('/art/zone' + i + '.webp')})">
     <div>${img('star', 'star' + i)}<span>${i + 1}</span></div>
     <section><h2>${name}</h2><p>${freeOnly ? 'Best · ' + s.best[i] + ' sparks' : saved ? icon('Check') + stars[i] + ' rescued' : !open ? icon('LockKeyhole') + 'Rescue ' + stars[i - 1] : 'Find ' + stars[i]}</p>
     ${open ? `<strong>${!freeOnly && i === current && s.scene !== 'medal' ? (s.scene === 'intro' ? 'Play' : 'Continue') : 'Free flight'} ${icon('ChevronRight')}</strong>` : ''}</section></button>`
     })
     .join('')}</div>
   <div class="row">${s.completed ? btn('replayStory', icon('RotateCcw') + 'Replay story', 'gold') : ''}${btn('hangar', icon('Rocket') + 'Hangar', 'glass')}</div></section>`,
  )
  zones.forEach((_, i) =>
    on('mission' + i, () => {
      if (!freeOnly && i === current && s.scene !== 'medal') story(s.scene)
      else {
        world = i
        flight(true)
      }
    }),
  )
  on('hangar', hangar)
  if (s.completed) on('replayStory', restart)
}

function yard() {
  page(
    'yard centered',
    art('hangar') +
      header(round('home', 'ArrowLeft', 'Back to Hangar'), counter(s.sparks)) +
      '<section class="card" id="builder"></section>',
  )
  on('home', hangar)
  shipyard(hangar, () => {
    award(5)
    $('amount').textContent = String(s.sparks)
  })
}
async function hangar() {
  page(
    'hangar',
    art('hangar') +
      header(homeButton(), counter(s.sparks)) +
      `
    <h1>Hangar</h1><div id="preview"></div>${equipped() ? btn('classic', icon('RotateCcw') + 'Original ship', 'glass') : ''}
    <section><div id="paintInfo" aria-live="polite"></div>
    <div class="row paint">${paints.map(({ name, color }, i) => `<button class="${s.sparks >= paints[i].cost ? 'equipped' : ''}" id="paint${i}" style="--paint:${color}" aria-label="${name}">${s.sparks < paints[i].cost ? icon('LockKeyhole') : icon('Check')}</button>`).join('')}</div>
    <div class="row">${btn('build', icon('Wrench') + 'Build a ship', 'blue')}${btn('launch', icon('Play') + (fresh() ? 'Play' : 'Continue'), 'gold')}</div>
    </section>`,
  )
  const host = $('preview')
  let selected = s.paint
  let show = (_n: number) => {}
  function select(i: number) {
    selected = i
    const paint = paints[i],
      locked = paint.cost > s.sparks
    if (!locked) {
      s.paint = i
      save()
    }
    $('paintInfo').innerHTML = locked
      ? `${paint.name} · ${paint.cost - s.sparks} more ${img('spark')} to unlock`
      : paint.name + ' equipped'
    paints.forEach((_, j) => $('paint' + j).setAttribute('aria-pressed', String(j === s.paint)))
    show(i)
  }
  select(s.paint)
  paints.forEach((_, i) => on('paint' + i, () => select(i)))
  on('launch', () => (fresh() ? adventures() : resume()))
  on('build', yard)
  if (equipped())
    on('classic', () => {
      remember({ ship: null })
      hangar()
    })
  try {
    const { preview } = await import('./preview')
    if (!host.isConnected) return
    const model = preview(host, selected, s.reduced)
    show = model.paint
    cleanup = model.dispose
  } catch {
    const { drawShip } = await import('./fallback')
    if (!host.isConnected) return
    const canvas = document.createElement('canvas')
    canvas.width = 500
    canvas.height = 500
    host.replaceChildren(canvas)
    const ctx = canvas.getContext('2d')!
    ctx.translate(250, 250)
    ctx.scale(2.7, 2.7)
    show = (i) => {
      ctx.clearRect(-250, -250, 500, 500)
      drawShip(ctx, i)
    }
    show(selected)
  }
}
function lab(task: Task) {
  page(
    'workshop centered',
    art('hangar') +
      header(round('home', 'ArrowLeft', 'Back to quick play'), counter(s.sparks)) +
      '<section id="repair"></section>',
  )
  on('home', quick)
  cleanup = repair(task, 'puzzle', -1, (method) => {
    award()
    $('amount').textContent = String(s.sparks)
    return { text: 'Next charge', go: () => lab(practice(task, method === 'With help')) }
  })
}
function puzzle() {
  const task = missions[s.step]
  page('workshop centered', art('zone' + world) + header(tag()) + '<section id="repair"></section>')
  cleanup = repair(task, s.scene, s.step, (method) => {
    if (s.scene === 'demo') return { text: 'My turn', go: () => story('puzzle') }
    if (s.scene !== 'charged') {
      s.scene = 'charged'
      s.records[s.step] = method
      save()
    }
    const rescue = s.step % 3 === 2
    return {
      text: rescue ? 'Rescue ' + stars[world] : 'Fly on',
      go: () => {
        if (rescue) {
          s.unlocked = Math.max(s.unlocked, world + 1)
          story('rescue')
        } else {
          s.step++
          story('flight')
        }
      },
    }
  })
}
function flightEnd(free: boolean, earned: number) {
  s.best[world] = Math.max(earned, s.best[world])
  save()
  if (!free) return story(s.step % 3 === 0 ? 'demo' : 'puzzle')
  page(
    'centered recap',
    art('zone' + world) +
      sky() +
      header(homeButton(), counter(s.sparks)) +
      `
  <div class="card"><small>${zones[world]}</small><h1>Flight complete!</h1>
  <h2 class="row">${img('spark')} +${earned}</h2>
  <p>Your best here · ${s.best[world]} sparks</p>
  <div class="row">${btn('map', 'Missions')}${btn('again', 'Fly again', 'gold')}</div></div>`,
  )
  on('map', () => mapScreen(true))
  on('again', () => flight(true))
  burst()
}
async function flight(free: boolean, side?: number) {
  const route = side === undefined ? s.step : Math.floor(tracks[side].index / 3)
  const packed = free || route > 0
  const pods = free ? 5 : side !== undefined ? 4 : missions[Math.max(0, s.step - 1)].groups
  page(
    'flight',
    art('zone' + world) +
      `<div id="air"></div><div id="loading">${img('bit')}Starting engines…</div>
    ${header(counter(s.sparks) + `<div class="distance"><b>${side === undefined ? zones[world] : books[side].chapters[world]} · ${free ? 'Free flight' : (route % 3) + 1 + ' / 3'}</b><div><i id="progress"></i></div></div>`)}
    ${packed ? btn('magnet', icon('Magnet') + 'Magnet', 'gold') : ''}
    <div id="turbo">Turbo!</div>
    <div id="flightTip">${img('bit')}<div>${dialogue[3]} <b>Drag or use arrow keys</b></div></div>`,
    true,
  )
  const host = $('air')
  const bar = $('progress')
  const magnet = $('magnet')
  const tip = $('flightTip')
  let earned = 0,
    ended = false
  const finish = () => {
    if (ended || !host.isConnected) return
    ended = true
    if (side === undefined) flightEnd(free, earned)
    else quest(side, 'challenge')
  }
  if (!free) skipFlight = finish
  let progress = 0,
    magnetUntil = 0
  const opts = {
    adventure: side === undefined ? 0 : side + 1,
    magnet: () => progress < magnetUntil,
    world,
    leg: free ? Math.floor(Math.random() * 3) : route % 3,
    paint: s.paint,
    reduced: s.reduced,
    onSpark: () => {
      chirp(840 + (earned % 4) * 80, 1610, 0.22)
      earned++
      award(1)
      $('amount').textContent = String(s.sparks)
      if (!s.reduced)
        $('amount').animate([{ scale: 1.55, color: '#ffdf44' }, { scale: 1 }], { duration: 270 })
    },
    onBoost: () => {
      boost()
      $('turbo').animate(
        [
          { opacity: 0, scale: 0.9 },
          { opacity: 1, scale: 1, offset: 0.2 },
          { opacity: 1, offset: 0.65 },
          { opacity: 0, scale: s.reduced ? 1 : 1.15 },
        ],
        { duration: 1050 },
      )
    },
    onProgress: (fraction: number) => {
      progress = fraction
      if (magnetUntil && progress >= magnetUntil) {
        magnet.remove()
        magnetUntil = 0
      } else if (magnetUntil)
        magnet.style.setProperty('--time', Math.round(((magnetUntil - progress) * 2500) / pods) + '%')
      bar.style.transform = `scaleX(${progress})`
      if (progress > 0.29 && tip.isConnected) tip.remove()
    },
    onFinish: finish,
  }
  if (packed)
    on('magnet', () => {
      if (magnetUntil) return
      magnetUntil = progress + pods / 25
      const btn = $<HTMLButtonElement>('magnet')
      btn.disabled = true
      btn.innerHTML = icon('Magnet') + 'Active!'
      chirp(120, 1230, 0.55, 0.09)
    })
  let run
  try {
    const { fly } = await import('./flight')
    if (!host.isConnected) return
    run = fly(host, opts)
  } catch {
    const { fly } = await import('./fallback')
    if (!host.isConnected) return
    host.replaceChildren()
    run = fly(host, opts)
  }
  $('loading').remove()
  cleanup = run.destroy
  suspend = run.pause
  if (panel.open) suspend(true)
  if (!free && route === 0) speak(3)
  else if (side === undefined && !free && route === 8) {
    $('flightTip').innerHTML = img('pip') + dialogue[11]
    speak(11)
  } else {
    $('flightTip').remove()
    if (!free && route === 4) speak(17)
  }
  boost()
}

function adventures() {
  const titles = ['Star Rescue', ...books.map((b) => b.name)]
  const info = ['Power a ship with equal groups.', ...books.map((b) => b.focus)]
  const subjects = ['Maths · First mission', 'Maths · Word problems', 'English · Mystery']
  const pics = ['intro', 'market', 'signal']
  const solved = [s.records.filter(Boolean).length, ...tracks.map((t) => t.records.filter(Boolean).length)]
  page(
    'missions hub centered',
    art('zone2') +
      sky() +
      header(homeButton(), counter(s.sparks)) +
      `
    <section><small>Star Paws</small><h1>Choose an adventure</h1>
    <div class="routes">${titles
      .map((title, i) => {
        const done = i === 0 ? s.scene === 'medal' : tracks[i - 1].phase === 'badge'
        const underway =
          i === 0 ? s.scene !== 'intro' : tracks[i - 1].phase !== 'opening' || tracks[i - 1].index !== 0
        return `<button id="book${i}" class="card route" style="--art:url(${asset('/art/' + pics[i] + '.webp')})">
      <div></div><section>
      <small>${subjects[i]}</small>
      <h2>${title}</h2><p>${info[i]}</p>
      <strong>${done ? 'Replay' : underway ? 'Continue' : 'Play'} ${icon('ChevronRight')}</strong>
      ${solved[i] ? `<span class="done">${icon('Check')} ${solved[i]} / ${i ? 27 : 9}</span>` : ''}</section></button>`
      })
      .join('')}</div>
    <div class="row">${btn('quick', icon('Zap') + 'Quick play', 'glass')}${btn('routes', icon('Map') + 'Star map', 'glass')}</div></section>`,
  )
  on('book0', () => (s.scene === 'medal' ? restart() : story(s.scene)))
  for (let i = 0; i < 2; i++)
    on('book' + (i + 1), () => {
      if (tracks[i].phase === 'badge') tracks[i] = { ...checkpoint(), seed: tracks[i].seed + 1 }
      quest(i)
    })
  on('quick', quick)
  on('routes', mapScreen)
}
function quick() {
  page(
    'centered quick',
    art('hangar') +
      header(homeButton() + btn('skills', 'Pick a skill', 'glass'), counter(s.sparks)) +
      `
   <section><small>One puzzle at a time</small><h1>Quick play</h1>
   <div class="paths">${books
     .map(
       (book, i) => `<div class="card"><h2>${book.subject}</h2>
   ${book.chapters.map((chapter, j) => `<button class="path" id="path${i}${j}">${img(book.scenes[2 * j], 'thumb')}<div>${chapter}<p>${book.topics[j]}</p></div>${icon('ChevronRight')}</button>`).join('')}</div>`,
     )
     .join('')}</div>
   <div class="row">${btn('lab', icon('Wrench') + 'Power lab')}${btn('routes', icon('Rocket') + 'Free flight', 'gold')}</div>
   </section>`,
  )
  on('skills', skillMenu)
  on('lab', () => lab(missions[0]))
  on('routes', () => mapScreen(true))
  for (let i = 0; i < 2; i++)
    for (let j = 0; j < 3; j++)
      on('path' + i + j, () =>
        quickTask(i, j * 9 + Math.floor(Math.random() * 9), Math.floor(Math.random() * 10000)),
      )
}
function skillMenu() {
  modal(
    'Pick a skill',
    `<div class="skills">${books
      .map(
        (book, i) => `<h3>${book.subject}</h3>
    ${book.chapters
      .map(
        (chapter, j) => `<details name="skills"><summary>${chapter}<span>${book.topics[j]}</span></summary>
    ${Array.from({ length: 9 }, (_, k) => {
      const index = j * 9 + k
      return btn('skill-' + i + '-' + index, book.get(index, 0).skill + icon('ChevronRight'), '')
    }).join('')}</details>`,
      )
      .join('')}`,
      )
      .join('')}</div>`,
  )
  books.forEach((_, i) => {
    for (let n = 0; n < 27; n++)
      on('skill-' + i + '-' + n, () => quickTask(i, n, Math.floor(Math.random() * 10000), true))
  })
}
function quickTask(i: number, n: number, seed: number, focus = false) {
  const book = books[i],
    chapter = Math.floor(n / 9)
  page(
    'workshop centered',
    art(book.scenes[chapter * 2]) +
      header(round('home', 'ArrowLeft', 'Quick play'), counter(s.sparks)) +
      '<section class="console" id="challenge"></section>',
  )
  on('home', quick)
  let redo = focus
  challenge(
    book.get(n, seed),
    i === 1,
    book.chapters[chapter],
    'Another',
    false,
    (result) => {
      redo = focus || result === 'Retry'
      award()
      $('amount').textContent = String(s.sparks)
    },
    () => {
      // Advance the seed once per lap so variants with three possible values all appear.
      const following = redo ? n : chapter * 9 + ((n + 1) % 9)
      quickTask(i, following, seed + Number(following <= n), focus)
    },
  )
}

function quest(i: number, phase = tracks[i].phase) {
  const book = books[i],
    t = tracks[i],
    n = t.index,
    chapter = Math.floor(n / 9)
  world = chapter
  s.active = i + 1
  t.phase = phase
  save()
  keep(i)
  const cue = 19 + 6 * i + chapter * 2
  const label = book.chapters[chapter]
  const scene = book.scenes[2 * chapter]
  if (phase === 'opening') return cutscene(cue, scene, 'Let’s fly!', () => quest(i, 'flight'))
  if (phase === 'flight') return flight(false, i)
  if (phase === 'outro')
    return cutscene(cue + 1, book.scenes[2 * chapter + 1], chapter === 2 ? 'My badge' : 'Next stop', () => {
      if (chapter === 2) return quest(i, 'badge')
      t.index++
      quest(i, 'opening')
    })
  if (phase === 'badge') {
    s.badges |= 1 << (i + 1)
    save()
    page(
      'medal centered',
      art(book.scenes[5]) +
        sky() +
        header(homeButton(), counter(s.sparks)) +
        `
      <div class="card">${img('medal' + (i + 1), 'earned')}
      <small>${book.name} · Lucian</small><h1>${book.medal}</h1>
      <h3>What helped on this trip?</h3>
      <div class="row answers">${book.strategies.map((a, j) => btn('method' + j, a, 'glass')).join('')}</div>
      <div class="row">${btn('again', 'Replay')}${btn('map', 'Adventures', 'gold')}</div></div>`,
    )
    book.strategies.forEach((_, j) =>
      on('method' + j, () => {
        t.reflection = j
        keep(i)
        burst()
        game.querySelector('.answers')!.innerHTML = '<p>Thanks, Captain!</p>'
      }),
    )
    on('again', () => {
      tracks[i] = { ...checkpoint(), seed: t.seed + 1 }
      quest(i)
    })
    on('map', adventures)
    burst()
    return
  }
  page(
    'workshop centered',
    art(scene) +
      header(`<span class="location">${label}<i></i>${(n % 9) + 1} / 9</span>`) +
      '<section class="console" id="challenge"></section>',
  )
  const depart = n % 3 === 2,
    end = n % 9 === 8
  challenge(
    book.get(n, t.seed),
    i === 1,
    book.name,
    end ? 'See what happens' : depart ? 'Fly on' : 'Next',
    phase === 'solved',
    (result) => {
      t.records[n] = result
      t.phase = 'solved'
      award()
      keep(i)
    },
    () => {
      if (end) return quest(i, 'outro')
      t.index++
      quest(i, depart ? 'flight' : 'challenge')
    },
  )
}

function award(amount = 3) {
  s.sparks += amount
  save()
  const reward = paints.find((p) => p.cost > s.sparks - amount && p.cost <= s.sparks)
  if (reward) {
    const note = document.createElement('div')
    note.className = 'reward'
    note.innerHTML = icon('Paintbrush') + reward.name + ' paint · Try it in the Hangar!'
    game.append(note)
    setTimeout(() => note.remove(), 2600)
  }
}
function profile() {
  page(
    'collection centered',
    art('zone0') +
      sky() +
      header(homeButton(), counter(s.sparks)) +
      `
    <div class="card">
    <small>Lucian’s flight log</small>
    <h1>My badges</h1>
    <div class="row">${['Star Rescue', ...books.map((b) => b.name)]
      .map((name, i) => {
        const got = s.badges & (1 << i)
        return `<div class="prize ${got ? '' : 'waiting'}">${img('medal' + i, 'pin')}<p>${name}</p><small>${got ? 'Earned' : 'Finish story'}</small></div>`
      })
      .join('')}</div>
    <div class="row">${btn('hangar', 'Hangar')}${btn('pick', 'Adventures', 'gold')}</div>
    </div>`,
  )
  on('pick', adventures)
  on('hangar', hangar)
}
