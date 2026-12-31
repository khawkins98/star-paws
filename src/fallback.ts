import { equipped } from './blueprint'
import { wingBlocks } from './flight/blocks'
import { asset } from './asset'
// Canvas flight for browsers that can't create a WebGL context.
import type { FlightOptions } from './flight'

const tau = 2 * Math.PI
const clamp = (x: number, lo = 0, hi = 1) => Math.min(hi, Math.max(lo, x))
type Pen = CanvasRenderingContext2D
type Fill = string | CanvasGradient

function oval(c: Pen, x: number, y: number, rx: number, ry: number, fill: Fill) {
  c.fillStyle = fill
  c.beginPath()
  c.ellipse(x, y, rx, ry, 0, 0, tau)
  c.fill()
}

/** Rear view, centred at (0,0). Matches the chase camera and the hangar preview. */
export function drawShip(c: Pen, paint: number) {
  const coat = ['#ff741b', '#18e7cf', '#af71ff', '#ff5d9f', '#ffcf27'][paint] ?? '#ff741b'
  const layout = equipped()
  if (layout) return drawBrickShip(c, layout, coat)
  const navy = '#102252'
  const line = (d: string, fill: Fill, outline = 0) => {
    const shape = new Path2D(d)
    if (outline) {
      c.strokeStyle = navy
      c.lineWidth = outline
      c.stroke(shape)
    }
    c.fillStyle = fill
    c.fill(shape)
  }
  const shade = (x1: number, y1: number, x2: number, y2: number, ...colors: string[]) => {
    const g = c.createLinearGradient(x1, y1, x2, y2)
    colors.forEach((v, i) => g.addColorStop(i / (colors.length - 1), v))
    return g
  }
  const glaze = (x: number, r: number) =>
    shade(x - r, 0, x + r, 0, '#2d285483', '#ffffff02', '#fffc', '#ffffff03', '#21215a87')
  const enamel = (x: number, r: number) =>
    shade(x - r, 0, x + r, 0, '#6582ba', '#d2efff', '#fff', '#fff', '#b3cde7', '#526ea2')
  c.save()
  c.lineJoin = 'round'
  for (const sign of [-1, 1]) {
    c.save()
    c.scale(sign, 1)
    // Swept foils, painted tips and navigation lights.
    line('M12 -22 L69 6 Q74 8 71 24 L12 14Z', navy, 3)
    line('M12 -24 L69 6 Q72 7 70 19 L12 10Z', shade(0, 0, -3, 15, '#fff', '#e4faff', '#7892bc'))
    line('M53 -2 L70 7 L70 19 L52 16Z', coat)
    line('M53 -2 L70 7 L70 19 L52 16Z', shade(0, 1, -3, 17, '#ffffffe0', '#ffffff08', '#2c215877'))
    line('M49 -4 L51 -3 L50 16 L48 16Z', coat)
    line('M66 21 Q63 -1 76 -14 L73 21Z', navy, 2)
    line('M67 11 Q67 0 75 -12 L72 13Z', coat)
    oval(c, 69, 18, 3.8, 3.5, '#4defff')
    oval(c, 69, 18, 2.4, 2, '#fff')
    // Engine nacelles with machined collars and glowing recessed turbines.
    oval(c, 36, -5, 15, 25, navy)
    oval(c, 36, -6, 14, 22, enamel(36, 14))
    for (let i = 0; i < 3; i++) oval(c, 36, -17 + i * 3.2, 4, 0.96, navy)
    for (const [y, hue] of [
      [-4, coat],
      [1, navy],
      [5, coat],
    ] as const) {
      const strip = 'M22 ' + y + ' q14 -5 28 0 v10 h-28Z'
      line(strip, hue)
      line(strip, glaze(36, 14))
    }
    oval(c, 36, 13, 14, 13, navy)
    oval(c, 36, 12, 13, 12, enamel(36, 13))
    oval(c, 36, 14, 11, 10, navy)
    oval(c, 36, 14, 8.5, 8, '#01ddff')
    oval(c, 36, 14, 6, 5.5, '#f3ffff')
    c.restore()
  }
  // Hull, glass canopy and a paw badge on the tail.
  oval(c, 0, 0, 25, 37, navy)
  oval(c, 0, -2, 24, 35, enamel(0, 24))
  oval(c, 0, -4, 20, 32, coat)
  oval(c, 0, -4, 20, 32, glaze(0, 20))
  oval(c, 0, -14, 17, 21, navy)
  oval(c, 0, -15, 15.5, 18.5, shade(-5, -33, 0, 1, '#daffff', '#33d6fb', '#06529d', '#071e5d'))
  line('M-12 -17 Q-10 -31 2 -30 Q-5 -27 -7 -20Z', '#fffe')
  oval(c, -10, -14, 2, 1.1, '#fff')
  oval(c, 0, 21, 16, 15, navy)
  oval(c, 0, 22, 15, 14, coat)
  oval(c, 0, 22, 15, 14, glaze(0, 15))
  oval(c, 0, 22, 11, 10, navy)
  oval(c, 0, 25, 4.7, 3.6, '#edffff')
  for (const side of [-1, 1]) {
    oval(c, side * 2.15, 17.6, 1.68, 2.2, '#edffff')
    oval(c, side * 6, 20.5, 1.55, 2, '#edffff')
  }
  c.restore()
}

/** Rear three-quarter projection of the same seven-column ship as WebGL.
 *  Work in the same 160 × 80 frame as the standard sprite so the exhaust
 *  trails meet the engine sockets at (-36, 14) and (36, 14). */
function drawBrickShip(c: Pen, layout: string, coat: string) {
  const navy = '#0e1d4d',
    steel = '#45628e',
    ice = '#6afcff'
  c.save()
  function panel(x: number, y: number, w: number, h: number, r: number, fill: Fill) {
    c.fillStyle = fill
    c.beginPath()
    c.roundRect(x - w / 2, y - h / 2, w, h, r)
    c.fill()
  }
  function shade(a: number, b: number, ...stops: string[]) {
    const grad = c.createLinearGradient(0, a, 0, b)
    stops.forEach((v, i) => grad.addColorStop(i / (stops.length - 1), v))
    return grad
  }
  function octagon(x: number, y: number, r: number, color: Fill) {
    c.beginPath()
    for (let i = 0; i < 8; i++) {
      const angle = (tau * (i + 0.5)) / 8
      c.lineTo(x + r * Math.sin(angle), y + r * Math.cos(angle))
    }
    c.fillStyle = color
    c.fill()
  }
  panel(0, 15, 73, 6, 1, steel)
  panel(0, 14, 73, 1.3, 0, ice)
  // Paint from nose to tail so a closer tile neatly covers the seam.
  for (const { column, row, color, luminous } of wingBlocks(layout, parseInt(coat.slice(1), 16))) {
    const size = 0.84 + row * 0.032
    const x = column * 18 * size,
      y = -25 + row * 8.15
    const ink = '#' + color.toString(16).padStart(6, '0')
    panel(x, y + 3, 18.3 * size, 15, 1.6, navy)
    panel(x, y + 1.4, 17.1 * size, 12.9, 1.1, ink)
    panel(x, y + 1.4, 17.1 * size, 12.9, 1.1, shade(y - 5, y + 7, '#ffffff8e', '#ffffff03', '#0b21567e'))
    panel(x, y - 0.8, 16.3 * size, 7.8, 0.85, ink)
    oval(c, x, y - 0.8, 4.87 * size, 2.52, '#1720566b')
    oval(c, x, y - 1.6, 4.7 * size, 2.41, luminous ? ice : ink)
    oval(c, x, y - 2.56, 3.8 * size, 0.84, '#ffffff99')
    if (color === 0xffc20a) {
      c.save()
      c.translate(x, y - 1.6)
      c.scale(size, 0.54)
      c.fillStyle = '#fffbda'
      c.fill(new Path2D('M0 -4 L1 -1 L4 0 L1 1 L0 4 L-1 1 L-4 0 L-1 -1Z'))
      c.restore()
    }
    if (luminous) panel(x, y + 5, 9, 1.45, 0.3, ice)
  }
  for (const side of [-1, 1]) {
    const x = side * 36
    panel(x, 13, 19.5, 23, 3, navy)
    panel(x, 12, 17.8, 20.9, 2, shade(1, 19, '#fff', '#b7d6ff', '#3566a0'))
    panel(x, 7, 17.8, 6, 1, coat)
    for (let j = 0; j < 3; j++) panel(x, 3 + j * 1.6, 10, 1, 0, navy)
    octagon(x, 14, 9.3, navy)
    octagon(x, 14, 7.34, '#00dcff')
    octagon(x, 14, 5.48, '#ecffff')
  }
  panel(0, -2, 19, 66, 2.7, navy)
  panel(0, -3, 17.3, 61, 2.7, coat)
  panel(0, -6, 16.7, 55, 2.7, shade(-35, 18, '#fff9', '#fff1', '#13134f47'))
  panel(0, -15, 23, 35, 3.2, navy)
  panel(0, -15.8, 20.7, 30, 2.6, shade(-31, -1, '#73ffff', '#1396d4', '#102565'))
  panel(-5, -25, 3, 7, 1, '#e1ffff')
  panel(-5, -19, 2.6, 2.4, 0.8, ice)
  panel(0, 4, 6.1, 24, 1.3, navy)
  panel(0, 4, 4.35, 22, 0.86, coat)
  panel(0, -6, 5.1, 4, 1, '#fff')
  panel(0, -3, 4, 1.3, 0.54, ice)
  octagon(0, 21, 10.36, navy)
  octagon(0, 21, 9.19, coat)
  octagon(0, 21, 7.53, navy)
  oval(c, 0, 23, 3.4, 2.51, '#fff')
  for (const side of [-1, 1]) {
    oval(c, side * 1.65, 18, 1.25, 1.63, '#fff')
    oval(c, side * 4.29, 20.22, 0.96, 1.44, '#fff')
  }
  c.restore()
}

function drawGate(c: Pen, r: number, phase: number) {
  c.save()
  c.scale(r, r)
  c.lineCap = 'round'
  for (const [width, color] of [
    [0.19, '#123878'],
    [0.122, '#01defa'],
    [0.055, '#d7ffff'],
  ] as const) {
    c.strokeStyle = color
    c.lineWidth = width
    c.beginPath()
    c.arc(0, 0, 1, 0, tau)
    c.stroke()
  }
  for (let n = 0; n < 8; n++) {
    c.strokeStyle = '#cfffff'
    c.lineWidth = 0.043
    c.beginPath()
    c.arc(0, 0, 1.084, phase + (n * tau) / 8, phase + (n * tau) / 8 + 0.32)
    c.stroke()
  }
  c.beginPath()
  for (const y of [0.68, 0.48]) {
    c.moveTo(-0.21, y)
    c.lineTo(0, y - 0.12)
    c.lineTo(0.21, y)
  }
  c.lineWidth = 0.085
  c.stroke()
  c.restore()
}

export function fly(host: HTMLElement, opts: FlightOptions) {
  const canvas = document.createElement('canvas')
  canvas.style.cssText = 'display:block;width:100%;height:100%;touch-action:none'
  canvas.setAttribute('aria-label', 'Fly with your mouse, touch, arrow keys or W A S D')
  host.append(canvas)
  const c = canvas.getContext('2d', { alpha: false })!
  const bg = new Image(),
    spark = new Image()
  const adventure = opts.adventure ?? 0
  // Use the scenic part of each story illustration to keep the route clear.
  const scenes = [
    [
      ['zone0', 0, 1],
      ['zone1', 0, 1],
      ['zone2', 0, 1],
    ],
    [
      ['docks', 0.53, 0.45],
      ['market', 0.59, 0.58],
      ['express', 0, 1],
    ],
    [
      ['signal', 0.48, 0.49],
      ['caves', 0.54, 0.61],
      ['zone2', 0, 1],
    ],
  ] as const
  const [backdrop, left, height] = (scenes[adventure] ?? scenes[0])[opts.world]
  bg.src = asset('/art/' + backdrop + '.webp')
  spark.src = asset('/art/spark.webp')

  // Keep the bevels and paint reflections off the animation path on slower devices.
  const ship = document.createElement('canvas')
  ship.width = 640
  ship.height = 320
  const pen = ship.getContext('2d')!
  pen.setTransform(4, 0, 0, 4, 320, 160)
  drawShip(pen, opts.paint)

  let w = 1,
    h = 1,
    scale = 1,
    paused = false,
    done = false
  function resize() {
    if (paused || done) return
    w = host.clientWidth || 1
    h = host.clientHeight || 1
    const ratio = Math.min(devicePixelRatio, 1.5, Math.sqrt(2400000 / (w * h)))
    const width = Math.round(w * ratio),
      height = Math.round(h * ratio)
    if (canvas.width !== width) canvas.width = width
    if (canvas.height !== height) canvas.height = height
    c.setTransform(ratio, 0, 0, ratio, 0, 0)
    scale = clamp(Math.min(w / 560, h / 510), 0.54, 1.74)
  }
  const observer = new ResizeObserver(resize)
  observer.observe(host)
  resize()

  let x = 0.5,
    y = 0.69,
    tx = x,
    ty = y,
    bank = 0
  let time = 0,
    distance = 0,
    boost = 0,
    lastInput = -5
  const keys = new Set<string>()
  const actions = new AbortController()
  const listen = { signal: actions.signal }
  function steer(e: PointerEvent) {
    if (paused || !e.isPrimary) return
    const box = canvas.getBoundingClientRect()
    tx = clamp((e.clientX - box.left) / w, 0.14, 0.86)
    ty = clamp((e.clientY - box.top) / h, 0.23, 0.82)
    lastInput = time
    // A tap on an approaching pickup steers to the intercept, even on a wide screen.
    if (e.type === 'pointerdown') {
      for (const target of targets) {
        const { until, px, py, radius } = project(target)
        if (target.caught || until > 2.65 || until < -0.3) continue
        if (Math.hypot(tx * w - px, ty * h - py) < radius + 20) {
          tx = target.x
          ty = target.y
          break
        }
      }
    }
  }
  canvas.addEventListener(
    'pointerdown',
    (e) => {
      if (e.isPrimary) canvas.setPointerCapture(e.pointerId)
      steer(e)
    },
    listen,
  )
  canvas.addEventListener('pointermove', steer, listen)
  window.addEventListener(
    'keydown',
    (e) => {
      if (
        paused ||
        e.metaKey ||
        e.ctrlKey ||
        e.altKey ||
        !/^(Arrow(Left|Right|Up|Down)|Key[WASD])$/.test(e.code)
      )
        return
      e.preventDefault()
      if (!keys.size) {
        tx = x
        ty = y
      }
      keys.add(e.code)
    },
    listen,
  )
  window.addEventListener('keyup', (e) => keys.delete(e.code), listen)
  window.addEventListener('blur', () => keys.clear(), listen)

  const moving = !opts.reduced
  const direction = (opts.world + opts.leg) % 2 ? 1 : -1
  // Sixteen sparks. Return to the centre between bends so a resting pilot can still collect.
  const trails = [
    [0, 0, 0.5, 1, 1, 0.6, 0, -0.55, -1, -1, -0.44, 0, 0.63, 0.95, 0.93, 0.35, 0, -0.65, 0],
    [0, 0, -0.62, -0.93, -0.56, 0, 0.7, 0.85, 0.45, 0, -0.57, -1, -0.62, 0, 0.45, 0.92, 0.74, 0.33, 0],
    [0, 0, 0.54, 0.74, 0, -0.77, -0.91, -0.44, 0, 0.55, 0.91, 0.54, 0, -0.57, -0.78, 0, 0.68, 0.47, 0],
  ]
  const targets = (trails[adventure] ?? trails[0]).map((lane, i) => ({
    x: 0.5 + lane * direction * 0.277,
    y: 0.66 + (lane === 0 ? 0.025 : 0.112 * Math.sin(i * 0.65 + opts.world + opts.leg * 2)),
    due: 1.9 + i * 1.21,
    hoop: i === 3 || i === 9 || i === 14,
    caught: false,
  }))
  const stars = Array.from({ length: 110 }, () => ({
    phase: Math.random(),
    speed: 0.3 + Math.random() * 0.55,
    angle: tau * Math.random(),
  }))
  const bursts: { x: number; y: number; t: number; hoop: boolean }[] = []

  function sky() {
    if (bg.naturalWidth) {
      const sw = bg.naturalWidth * (1 - left),
        sh = bg.naturalHeight * height
      const drift = adventure && moving ? 0.055 : 0
      const cover = Math.max(w / sw, h / sh) * (1 + drift)
      const bw = sw * cover,
        bh = sh * cover
      c.drawImage(
        bg,
        bg.naturalWidth * left,
        0,
        sw,
        sh,
        (w - bw) / 2 + (0.5 - x) * w * drift,
        (h - bh) / 2 + (0.6 - y) * h * drift,
        bw,
        bh,
      )
      c.fillStyle = adventure ? '#0b124c75' : '#06174b45'
    } else c.fillStyle = '#06174b'
    c.fillRect(0, 0, w, h)
    if (!moving) return
    c.strokeStyle = boost > 0 ? '#abffff' : '#fff'
    c.lineCap = 'round'
    for (const s of stars) {
      const a = (s.phase + distance * s.speed) % 1
      const z = a * a
      const dx = Math.cos(s.angle) * w * 0.77
      const dy = Math.sin(s.angle) * h * 0.9
      const u = w * 0.5 + dx * z,
        v = h * 0.38 + dy * z
      c.globalAlpha = z * 0.86
      c.lineWidth = 1 + z * 2
      c.beginPath()
      c.moveTo(u, v)
      c.lineTo(u + dx * z * (0.036 + boost * 0.18), v + dy * z * (0.036 + boost * 0.18))
      c.stroke()
    }
    c.globalAlpha = 1
  }

  function project(target: (typeof targets)[number]) {
    const until = target.due - time
    const z = Math.pow(Math.max(0, 1 - until / 4), 1.65)
    const px = (0.5 + (target.x - 0.5) * z) * w,
      py = (0.38 + (target.y - 0.38) * z) * h
    return { until, z, px, py, radius: scale * (target.hoop ? 97 : 48) * z }
  }

  function collect() {
    // Project the same points for drawing and hit detection. Leave a generous window
    // around the contact plane, especially when tapping an approaching spark.
    for (let i = targets.length - 1; i >= 0; i--) {
      const target = targets[i]
      if (target.caught || target.due > time + 4 || target.due < time - 0.5) continue
      let { until, z, px, py, radius } = project(target)
      if (!target.hoop && opts.magnet?.()) {
        const pull = clamp(1.3 - until)
        px += (w * x - px) * pull
        py += (h * y - py) * pull
      }
      if (until < 0.75 && Math.hypot(px - w * x, py - h * y) < radius + 45 * scale) {
        target.caught = true
        bursts.push({ x: px / w, y: py / h, t: time, hoop: target.hoop })
        if (target.hoop) {
          boost = 1
          opts.onBoost()
        } else opts.onSpark()
        continue
      }
      c.save()
      c.translate(px, py)
      c.globalAlpha = clamp((until + 0.5) * 3) * clamp(z * 4)
      if (target.hoop) drawGate(c, radius, moving ? time : 0)
      else {
        const glow = c.createRadialGradient(0, 0, 0, 0, 0, radius)
        glow.addColorStop(0, '#ffffa7')
        glow.addColorStop(0.5, '#ffb10099')
        glow.addColorStop(1, '#ff9b0000')
        oval(c, 0, 0, radius, radius, glow)
        if (spark.naturalWidth) c.drawImage(spark, -radius, -radius, 2 * radius, 2 * radius)
        else oval(c, 0, 0, radius * 0.58, radius * 0.58, '#ffca28')
      }
      c.restore()
    }
  }

  function player() {
    c.save()
    c.translate(x * w, y * h)
    if (opts.magnet?.()) {
      c.strokeStyle = '#ffde48'
      c.lineWidth = 4
      c.beginPath()
      c.arc(0, 0, (96 + 8 * Math.sin(time * 8)) * scale, 0, tau)
      c.stroke()
    }
    c.rotate(bank)
    c.scale(scale, scale)
    const length = moving ? 130 + boost * 130 + 8 * Math.sin(time * 28) : 95
    for (const side of [-36, 36]) {
      const tail = c.createLinearGradient(0, 14, 0, length)
      tail.addColorStop(0, '#eaffff')
      tail.addColorStop(0.16, '#3efdff')
      tail.addColorStop(0.55, '#1089ff93')
      tail.addColorStop(1, '#0380ff00')
      c.fillStyle = tail
      c.beginPath()
      c.moveTo(side - 9, 14)
      c.lineTo(side - 23, length)
      c.lineTo(side + 23, length)
      c.lineTo(side + 9, 14)
      c.fill()
      c.save()
      c.translate(side, 14)
      c.scale(1, length / 26)
      const beam = c.createRadialGradient(0, 0, 0, 0, 0, 24)
      beam.addColorStop(0, '#ffffff')
      beam.addColorStop(0.24, '#aefffee0')
      beam.addColorStop(0.55, '#1decff55')
      beam.addColorStop(1, '#1089ff00')
      c.fillStyle = beam
      c.fillRect(-24, 0, 48, 24)
      c.restore()
    }
    c.drawImage(ship, -80, -40, 160, 80)
    c.restore()
    for (let i = bursts.length - 1; i >= 0; i--) {
      const b = bursts[i],
        age = (time - b.t) / 0.62
      if (age >= 1) {
        bursts.splice(i, 1)
        continue
      }
      c.save()
      c.translate(b.x * w, b.y * h)
      c.globalAlpha = 1 - age
      const r = scale * ((b.hoop ? 85 : 29) + (moving ? 100 * age : 0))
      if (b.hoop) drawGate(c, r, 0)
      else
        for (let j = 0; j < 12; j++) {
          c.rotate(tau / 12)
          oval(c, 0, r * (j % 2 ? 0.74 : 1), 4 * scale, 8 * scale, j % 2 ? '#fff' : '#ffe02d')
        }
      c.restore()
    }
  }

  let previous = 0,
    frame = 0
  function tick(now: number) {
    if (paused || done) return
    const dt = previous ? clamp((now - previous) / 1000, 0, 0.1) : 0
    previous = now
    time += dt
    boost = Math.max(0, boost - dt * 0.72)
    distance += dt * (1 + boost * 2)
    if (keys.size) {
      const pressed = (a: string, b: string) => Number(keys.has(a) || keys.has(b))
      tx = clamp(tx + (pressed('ArrowRight', 'KeyD') - pressed('ArrowLeft', 'KeyA')) * dt * 0.69, 0.14, 0.86)
      ty = clamp(ty + (pressed('ArrowDown', 'KeyS') - pressed('ArrowUp', 'KeyW')) * dt * 0.69, 0.23, 0.82)
      lastInput = time
    } else if (time - lastInput > 3.5) {
      tx = 0.5
      ty = 0.69
    }
    const follow = 1 - Math.exp(-dt * 11)
    bank += ((moving ? clamp((tx - x) * 2.6, -0.38, 0.38) : 0) - bank) * follow
    x += (tx - x) * follow
    y += (ty - y) * follow
    sky()
    collect()
    player()
    opts.onProgress(clamp(time / 25))
    if (time >= 25) {
      done = true
      opts.onFinish()
    } else frame = requestAnimationFrame(tick)
  }
  frame = requestAnimationFrame(tick)
  return {
    pause(value: boolean) {
      if (done || paused === value) return
      paused = value
      keys.clear()
      if (value) cancelAnimationFrame(frame)
      else {
        resize()
        previous = 0
        frame = requestAnimationFrame(tick)
      }
    },
    destroy() {
      done = true
      cancelAnimationFrame(frame)
      actions.abort()
      observer.disconnect()
      canvas.remove()
    },
  }
}
