import { Mesh, PerspectiveCamera, Scene, Vector3 } from 'three'
import { reusableRenderer } from './flight/renderer'
import { boostShape, makeEffects, sparkShape } from './flight/effects'
import { clamp, paintShader, randomSequence, TAU } from './flight/geometry'
import { buildScenery, courseX } from './flight/scenery'
import { engineX, engineY, engineZ, makeShip } from './flight/ship'
import { paintSky } from './flight/sky'

export type FlightOptions = {
  adventure?: number
  world: number
  leg: number
  paint: number
  reduced: boolean
  magnet?: () => boolean
  onSpark: () => void
  onBoost: () => void
  onProgress: (fraction: number) => void
  onFinish: () => void
}

const getRenderer = reusableRenderer()
// Keep the measured scale between legs so a slow device only has to settle once.
let quality = 1
const distance = 378
const duration = 24
const rangeX = 5.2
const rangeY = 2.65
const mix = (a: number, b: number, t: number) => a + (b - a) * t

export function fly(host: HTMLElement, opts: FlightOptions) {
  const { world, leg, paint, reduced, adventure = 0 } = opts
  const scene = new Scene()
  const camera = new PerspectiveCamera(60, 1, 0.2, 182)
  const renderer = getRenderer()
  const canvas = renderer.domElement
  canvas.style.cssText = 'display:block;width:100%;height:100%;touch-action:none;user-select:none'
  canvas.setAttribute('aria-label', 'Fly with your mouse, touch, arrow keys or W A S D')
  host.appendChild(canvas)
  const sky = paintSky(world, leg, adventure, quality < 0.8 ? 0.5 : 1)
  scene.background = sky
  const ship = makeShip(paint)
  const shader = paintShader(world, 1, adventure)
  const highlight = paintShader(world, 0.32)
  const fx = makeEffects()
  const scenery = buildScenery(scene, shader, world, leg, distance, adventure)
  scene.add(ship, fx.mesh)
  const rand = randomSequence(41324 + 31 * world + leg)
  const spark = sparkShape()
  const hoop = boostShape()
  const route = (d: number) => courseX(d, leg)
  // The first spark is always straight ahead. Subsequent trails weave left
  // and right, with a second gentle vertical component on later routes.
  function path(d: number) {
    const t = Math.max(0, d - 38)
    const sign = leg === 1 ? -1 : 1
    if (adventure === 1)
      return {
        x: -sign * Math.sin(t / (23 - leg)) * 4.25,
        y: Math.sin(t / (13 + world)) * 1.47,
      }
    if (adventure === 2)
      return {
        x: sign * (Math.sin(t / (17 + leg)) * 3.64 + Math.sin(t / 36) * 0.81),
        y: -Math.sin(t / (24 - world)) * 1.8,
      }
    return {
      x: (leg === 1 ? -1 : 1) * Math.sin(t / (21.5 - leg)) * (4 + 0.25 * leg),
      y: Math.sin(t / (18 + 3 * leg)) * (1.36 + world * 0.23),
    }
  }
  const pickups = Array.from({ length: 21 }, (_, i) => {
    const d = 22 + i * 16.8
    const ring = i % 7 === 5
    const mesh = new Mesh(ring ? hoop : spark, highlight)
    scene.add(mesh)
    const { x, y } = path(d)
    return { d, ring, x, y, mesh, taken: false }
  })
  const particles: { p: Vector3; v: Vector3; life: number; color: number }[] = []
  const dust = Array.from({ length: 105 }, () => ({
    x: rand() * 36 - 18,
    y: rand() * 16 - 8,
    z: rand() * 48,
    size: 0.017 + rand() * 0.047,
  }))

  // Cap the drawing buffer on dense displays. Keep visual coordinates in CSS pixels.
  let aspect = 1
  let frameCount = 0
  let seconds = 0
  function resize() {
    const width = Math.max(host.clientWidth, 1)
    const height = Math.max(host.clientHeight, 1)
    aspect = camera.aspect = width / height
    const dpr = Math.min(window.devicePixelRatio || 1, 1.65, Math.sqrt(2_250_000 / (width * height)))
    // Scale below the pixel cap even on a 4K screen, down to roughly 640 × 360.
    const minimum = Math.min(dpr, Math.sqrt(230_400 / (width * height)))
    const scale = Math.max(minimum, dpr * quality)
    const w = Math.max(1, Math.round(width * scale))
    const h = Math.max(1, Math.round(height * scale))
    if (canvas.width !== w || canvas.height !== h) renderer.setSize(w, h, false)
    camera.updateProjectionMatrix()
    sky.repeat.set(Math.min(0.97, (aspect * 0.895) / 2.25), Math.min(0.895, (0.97 * 2.25) / aspect))
  }
  let sizeDirty = true
  const observer = new ResizeObserver(() => {
    sizeDirty = true
  })
  observer.observe(host)

  let x = 0,
    y = 0,
    vx = 0,
    vy = 0,
    targetX = 0,
    targetY = 0
  let elapsed = 0,
    travelled = 0,
    boost = 0,
    lastInput = 0,
    lastSpark = -4
  let magnetic = false,
    magneticStart = -1,
    charge = 0
  let end = 0,
    paused = false,
    disposed = false,
    done = false
  let touch: { id: number; x: number; y: number; tx: number; ty: number } | null = null
  const keys = new Set<string>()
  const controls = new Map<string, [number, number]>([
    ['ArrowLeft', [-1, 0]],
    ['ArrowRight', [1, 0]],
    ['ArrowDown', [0, -1]],
    ['ArrowUp', [0, 1]],
    ['KeyA', [-1, 0]],
    ['KeyD', [1, 0]],
    ['KeyS', [0, -1]],
    ['KeyW', [0, 1]],
  ])
  const inputs = new AbortController()
  const listen = { signal: inputs.signal }
  function pointer(e: PointerEvent) {
    if (paused || !e.isPrimary || end > 0) return
    const bounds = canvas.getBoundingClientRect()
    if (e.pointerType !== 'mouse') {
      if (e.type === 'pointerdown') {
        canvas.setPointerCapture(e.pointerId)
        touch = { id: e.pointerId, x: e.clientX, y: e.clientY, tx: targetX, ty: targetY }
      }
      if (!touch || touch.id !== e.pointerId) return
      const dx = (e.clientX - touch.x) / bounds.width
      const dy = (e.clientY - touch.y) / bounds.height
      if (e.type !== 'pointerup' || Math.hypot(dx, dy) > 0.018) {
        targetX = clamp(touch.tx + dx * rangeX * 4, -rangeX, rangeX)
        targetY = clamp(touch.ty - dy * rangeY * 4.5, -rangeY, rangeY)
        lastInput = elapsed
        if (e.type === 'pointerup') touch = null
        return
      }
      touch = null
    }
    // A direct tap on a spark or hoop aims for its position on the course.
    // Dragging still works anywhere on the screen, including below the ship.
    if (e.type !== 'pointermove') {
      const cursor = new Vector3()
      for (const item of pickups) {
        if (!item.mesh.visible || item.d < travelled || item.d > travelled + 38) continue
        cursor.copy(item.mesh.position).project(camera)
        const dx = ((cursor.x + 1) * bounds.width) / 2 + bounds.left - e.clientX
        const dy = ((1 - cursor.y) * bounds.height) / 2 + bounds.top - e.clientY
        const radius = Math.max(26, bounds.height * (item.ring ? 0.097 : 0.052))
        if (Math.hypot(dx, dy) < radius) {
          targetX = item.x
          targetY = item.y
          lastInput = elapsed
          return
        }
      }
    }
    targetX = clamp(((e.clientX - bounds.left) / bounds.width - 0.5) * 3.65, -1, 1) * rangeX
    targetY = clamp((0.57 - (e.clientY - bounds.top) / bounds.height) * 4.1, -1, 1) * rangeY
    lastInput = elapsed
  }
  canvas.addEventListener('pointermove', pointer, listen)
  canvas.addEventListener('pointerdown', pointer, listen)
  canvas.addEventListener('pointerup', pointer, listen)
  canvas.addEventListener(
    'pointercancel',
    () => {
      touch = null
    },
    listen,
  )
  function nudge(dx: number, dy: number) {
    targetX = clamp(targetX + dx * 10, -rangeX, rangeX)
    targetY = clamp(targetY + dy * 7, -rangeY, rangeY)
    lastInput = elapsed
  }
  window.addEventListener(
    'keydown',
    (e) => {
      const direction = controls.get(e.code)
      if (paused || e.defaultPrevented || e.ctrlKey || e.metaKey || e.altKey || !direction) return
      e.preventDefault()
      // Short taps, including those between animation frames, count as input.
      if (!keys.has(e.code)) {
        nudge(direction[0] * 0.067, direction[1] * 0.067)
      }
      keys.add(e.code)
    },
    listen,
  )
  window.addEventListener('keyup', (e) => keys.delete(e.code), listen)
  window.addEventListener('blur', () => keys.clear(), listen)

  function steer(dt: number) {
    let dx = 0,
      dy = 0
    for (const key of keys) {
      const [x, y] = controls.get(key)!
      dx += x
      dy += y
    }
    if (dx || dy) {
      nudge(Math.sign(dx) * dt, Math.sign(dy) * dt)
    } else if (elapsed - lastInput > 2.3) {
      // Soft autopilot nudges idle pilots back towards the trail.
      const next = path(travelled + 8)
      targetX = mix(targetX, next.x * 0.27, 1 - Math.exp(-dt * 2))
      targetY = mix(targetY, next.y * 0.37, 1 - Math.exp(-dt * 2))
    }
    // Damped springs for acceleration and banking. Integrate with bounded
    // substeps to keep steering stable at low frame rates.
    for (let t = dt; t > 0; t -= 1 / 120) {
      const h = Math.min(t, 1 / 120)
      vx += ((targetX - x) * 121 - 19 * vx) * h
      vy += ((targetY - y) * 121 - 19 * vy) * h
      x += vx * h
      y += vy * h
    }
  }

  function collect(ring: boolean) {
    if (ring) {
      boost = 1.16
      opts.onBoost()
    } else {
      lastSpark = elapsed
      opts.onSpark()
    }
    if (reduced) return
    for (let i = 0; i < (ring ? 34 : 18); i++) {
      const a = i * 2.4
      const speed = 3 + rand() * 7
      particles.push({
        p: ship.position.clone(),
        v: new Vector3(Math.sin(a) * speed, Math.cos(a) * speed, rand() * 6),
        life: 1,
        color: i % 2 ? 0xfffcf0 : ring ? 0x5dffff : 0xffd21d,
      })
    }
  }

  function movePickups(previous: number) {
    for (const item of pickups) {
      const { d, mesh, ring, taken } = item
      const dz = d - travelled
      // Include the interval just crossed, even during a boost at low FPS.
      mesh.visible = !taken && (dz > -1 || previous <= d) && dz < 95
      if (!mesh.visible) continue
      const gap = Math.hypot(x - item.x, y - item.y)
      const reach = ring ? 3.2 : elapsed - lastSpark > 4 ? 12 : 2.75
      const capture = gap < reach || (magnetic && !ring)
      if (dz < 0.62 && capture) {
        item.taken = true
        mesh.visible = false
        collect(ring)
        continue
      }
      const p = mesh.position
      // Ease into the long-range pull. The magnet never alters a turbo hoop.
      const pull = ring
        ? 0
        : mix(gap < reach ? clamp(1 - dz / 7, 0, 1) ** 2 : 0, clamp(1 - dz / 27, 0, 1) ** 1.4, charge)
      p.set(mix(route(d) + item.x, ship.position.x, pull), mix(item.y, ship.position.y, pull), -d)
      const fade = clamp((95 - dz) / 30, 0, 1) * clamp(dz + 1, 0, 1)
      if (ring) {
        mesh.scale.setScalar(fade)
        mesh.rotation.z = reduced ? 0 : 0.065 * Math.sin(elapsed * 3)
        for (let j = 0; j < 8; j++) {
          const a = (TAU * j) / 8 + (reduced ? 0 : elapsed)
          fx.sprite(
            'glow',
            p.x + 3.16 * Math.sin(a),
            p.y + 3.16 * Math.cos(a),
            p.z + 0.55,
            1.58,
            0x52ffec,
            0.8 * fade,
          )
        }
      } else {
        const s = fade * (0.74 + Math.max(0, dz) * 0.012)
        mesh.scale.setScalar(s)
        mesh.rotation.y = reduced ? 0 : Math.sin(elapsed * 3 + d) * 0.46
        mesh.rotation.z = reduced ? 0 : Math.cos(elapsed * 2.8 + d) * 0.14
        fx.sprite('glow', p.x, p.y, p.z - 0.23, 2.6 * s, 0xffd728, 0.92)
        fx.sprite('star', p.x + 0.46 * s, p.y + 0.54 * s, p.z + 0.13, 0.33 * s, 0xffffff, fade)
      }
    }
  }

  const a = new Vector3(),
    b = new Vector3(),
    axis = new Vector3(0, 0, 1)
  function spin(time: number) {
    const t = clamp((time - magneticStart) / 0.82, 0, 1)
    return reduced || magneticStart < 0 ? 0 : TAU * t * t * (3 - 2 * t)
  }

  function magneticFx() {
    const p = ship.position
    fx.sprite('glow', p.x, p.y, p.z - 0.4, 3.18, 0xffc820, 0.77 * charge)
    if (reduced) return
    const age = elapsed - magneticStart
    // Strands of stardust spiral in towards the wings. Only the ship rolls.
    for (let i = 0; i < 29; i++) {
      const t = (age * 0.83 + i * 0.38197) % 1
      const angle = i * 2.4 + t * 1.56
      const r = 1.43 + (1 - t) ** 2 * (1.3 + (i % 3) * 0.54)
      const px = p.x + Math.cos(angle) * r
      const py = p.y + Math.sin(angle) * r * 0.67
      const k = Math.sin(t * Math.PI) * charge
      fx.sprite('glow', px, py, p.z, 0.34, 0xffae0b, 0.8 * k)
      fx.sprite('star', px, py, p.z, 0.105 + (i % 4) * 0.061, i % 3 ? 0xffd433 : 0xffffe8, k)
    }
    for (const side of [-1, 1]) {
      // Sample the nozzle's earlier angles to draw continuous corkscrew trails
      // even on devices with uneven frame times.
      for (let i = 0; i < 28; i++) {
        const t = i / 28
        const lag = spin(elapsed - 0.235 * t) - spin(elapsed)
        a.set(side * engineX, engineY, engineZ).applyAxisAngle(axis, lag)
        a.applyQuaternion(ship.quaternion).add(p)
        a.x -= (vx * 0.06 - side * 0.52 * t) * t
        a.y -= (0.74 + vy * 0.044) * t
        a.z += t * (3.77 + boost)
        const alpha = (1 - t * t) * charge
        fx.sprite('glow', a.x, a.y, a.z, 0.46 - 0.23 * t, 0xff9f09, alpha)
        fx.sprite('glow', a.x, a.y, a.z, 0.24 - 0.14 * t, 0xfffb9b, alpha)
        if (!(i % 4)) fx.sprite('star', a.x + side * 0.16, a.y + 0.09, a.z, 0.138, 0xffffee, alpha)
      }
    }
  }

  function animateFx(dt: number) {
    for (let i = particles.length - 1; i >= 0; i--) {
      const { p, v, color } = particles[i]
      const life = (particles[i].life -= dt * 1.55)
      if (life <= 0) {
        particles.splice(i, 1)
        continue
      }
      p.addScaledVector(v, dt)
      p.z -= dt * 15
      fx.sprite('star', p.x, p.y, p.z, 0.41 * life, color, 1)
      fx.sprite('glow', p.x, p.y, p.z, 0.76 * life, color, 0.64)
    }
    if (charge > 0) magneticFx()
    for (const side of [-1, 1]) {
      a.set(side * engineX, engineY, engineZ)
        .applyQuaternion(ship.quaternion)
        .add(ship.position)
      const power = reduced ? 0 : boost + end * 2
      b.copy(a)
      b.z += 3.5 + power
      b.x -= vx * 0.061
      b.y -= 0.79 + vy * 0.046
      const trail = reduced ? 1 : 1 - charge
      fx.line(a, b, 0.34, 0.18, magnetic ? 0xffba24 : 0x03baff, 0.99 * trail)
      fx.line(a, b, 0.15, 0.043, 0xcaffff, 0.98 * trail)
      fx.sprite('glow', a.x, a.y, a.z + 0.18, 0.64 + power * 0.19, magnetic ? 0xffeb74 : 0x00eaff, 0.98)
      fx.sprite('dot', a.x, a.y, a.z + 0.1, 0.18, 0xffffff, 1)
    }
    for (const mote of dust) {
      const z = ((mote.z + travelled) % 48) - 42
      a.set(route(travelled) + mote.x, mote.y, z - travelled)
      const opacity = clamp(1 + z / 42, 0.12, 0.9)
      fx.sprite('dot', a.x, a.y, a.z, mote.size, 0xebffff, opacity)
      if (!reduced && z > -12 && Math.abs(mote.x - x) > 2.9) {
        b.copy(a)
        b.z += 1.3 + boost * 2.7
        fx.line(
          a,
          b,
          0.023,
          0.006,
          0xe9ffff,
          opacity,
          Math.atan2(a.y - camera.position.y, a.x - camera.position.x) + Math.PI / 2,
        )
      }
    }
    fx.update()
  }

  function placeCamera() {
    const yaw = -Math.atan((route(travelled + 16) - route(travelled)) / 16)
    const zoom = Math.max(1, 1 / aspect)
    const z = 7.68 * zoom
    const bob = reduced ? 0 : Math.sin(elapsed * 3.45) * 0.061
    const roll = reduced ? 0 : clamp(-vx * 0.046, -0.58, 0.58)
    const tilt = reduced ? 0 : clamp(vy * 0.021, -0.21, 0.29)
    const finish = reduced ? 0 : end ** 2
    const center = route(travelled)
    const barrel = spin(elapsed)
    ship.position.set(
      center + x,
      y + bob + finish * 5 + 0.74 * Math.sin(barrel / 2),
      -travelled - finish * 19,
    )
    ship.rotation.set(0.074 + tilt + finish * 0.22, yaw + roll * 0.4, roll + barrel, 'YXZ')
    const followX = mix(0.24, 0.69, clamp(1.34 - aspect, 0, 1))
    camera.position.set(
      center + x * followX + Math.sin(yaw) * z,
      2.63 * zoom + y * (y < 0 ? 0.57 : 0.45),
      -travelled + Math.cos(yaw) * z,
    )
    camera.rotation.set(-0.112, yaw, roll * 0.066, 'YXZ')
    camera.fov = 60 + (reduced ? 0 : 6 * boost + finish * 9)
    camera.updateProjectionMatrix()
    const portrait = clamp((1 - aspect) * 1.8, 0, 1)
    const pan = 0.5 - yaw * 0.13 + x * 0.002 + portrait * (leg === 1 ? -0.078 : 0.078)
    sky.offset.set((1 - sky.repeat.x) * pan, (1 - sky.repeat.y) * 0.5 + y * 0.002)
  }

  let raf = 0
  let lastTime = 0
  function tick(now: number) {
    if (disposed || paused || done) return
    const interval = lastTime && !document.hidden ? (now - lastTime) / 1000 : 0
    const dt = clamp(interval, 0, 0.14)
    lastTime = now
    if (sizeDirty) {
      resize()
      sizeDirty = false
    }
    const previous = travelled
    elapsed += dt
    const active = opts.magnet?.() ?? false
    if (active && !magnetic) magneticStart = elapsed
    magnetic = active
    charge = clamp(charge + (active ? 6 : -4) * dt, 0, 1)
    boost = Math.max(0, boost - dt)
    if (travelled >= distance) end += dt
    travelled += ((dt * distance) / duration) * (1 + boost * 0.48)
    steer(dt)
    placeCamera()
    scenery.update(travelled, quality)
    movePickups(previous)
    animateFx(dt)
    renderer.render(scene, camera)
    opts.onProgress(Math.min(1, travelled / distance))
    if (end > (reduced ? 0.31 : 1.05)) {
      done = true
      opts.onFinish()
      return
    }
    // Software WebGL benefits from trading a little resolution for smoother input.
    if (dt) {
      frameCount++
      seconds += interval
      if (seconds >= 0.75 && frameCount >= 4) {
        const fps = frameCount / seconds
        const before = quality
        if (fps < 27) quality = Math.max(0.35, quality * (fps < 18 ? 0.6 : 0.85))
        else if (fps > 52) quality = Math.min(1, quality + 0.1)
        if (before !== quality) sizeDirty = true
        frameCount = 0
        seconds = 0
      }
    }
    raf = requestAnimationFrame(tick)
  }
  raf = requestAnimationFrame(tick)

  return {
    pause(value: boolean) {
      if (disposed || paused === value || done) return
      paused = value
      lastTime = 0
      keys.clear()
      touch = null
      cancelAnimationFrame(raf)
      if (!paused) raf = requestAnimationFrame(tick)
    },
    destroy() {
      if (disposed) return
      disposed = true
      cancelAnimationFrame(raf)
      inputs.abort()
      observer.disconnect()
      const resources = new Set<{ dispose(): void }>([sky, shader, scenery])
      scene.traverse((obj) => {
        if (obj instanceof Mesh && obj.material !== shader) {
          resources.add(obj.geometry)
          resources.add(obj.material)
        }
      })
      resources.forEach((item) => item.dispose())
      // Three keeps the last background in its cached shader uniforms.
      sky.image.width = 0
      renderer.renderLists.dispose()
      canvas.remove()
    },
  }
}
