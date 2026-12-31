import { CanvasTexture, SRGBColorSpace } from 'three'
import { randomSequence, TAU } from './geometry'

const skies = [
  ['#151067', '#1a53c6', '#31bfe8', '#ffec9e', '#81dfff', '#2764b5'],
  ['#210e4e', '#831f99', '#ed526e', '#ffe8ad', '#fe926c', '#9d4aaa'],
  ['#070329', '#10115d', '#432aa3', '#5bcaff', '#7879ce', '#1d2366'],
]
const market = [
  ['#121254', '#3032a5', '#4576cc', '#feaeab', '#9498f1', '#3448a0'],
  ['#190735', '#411878', '#9833a7', '#ff858c', '#c267cc', '#4a1975'],
  ['#100529', '#280e5e', '#691a97', '#e478b6', '#714ad8', '#1f0a50'],
]
const signal = [
  ['#04082a', '#060e4b', '#13569f', '#239cba', '#1b4490', '#070d36'],
  ['#060218', '#1b0754', '#3b168d', '#903abe', '#363797', '#0e0641'],
  ['#070329', '#101157', '#3b31a6', '#a477ff', '#7474d1', '#18205c'],
]
const planets = [
  ['#ffe2a6', '#ffbc80', '#fc826f', '#ca5987', '#7554c4'],
  ['#ecffef', '#96fffb', '#60bfed', '#6485ef', '#7038a5'],
  ['#fff8dd', '#f7beff', '#e08dfb', '#9251d2', '#532e9e'],
]

/** Painted once, on a wider canvas than the screen to allow camera movement. */
export function paintSky(world: number, leg: number, adventure = 0, scale = 1) {
  const rand = randomSequence(world * 2026 + leg)
  const canvas = document.createElement('canvas')
  const w = 2880,
    h = 1280
  canvas.width = w * scale
  canvas.height = h * scale
  const c = canvas.getContext('2d')!
  c.scale(scale, scale)
  const sky = (adventure === 1 ? market : adventure === 2 ? signal : skies)[world]
  const peach = ['#fff2c0', '#ffe7b0', '#94ffdd'][world]
  const bg = c.createLinearGradient(0, 0, 0, h)
  sky.forEach((color, i) => bg.addColorStop([0, 0.17, 0.34, 0.47, 0.61, 1][i], color))
  c.fillStyle = bg
  c.fillRect(0, 0, w, h)

  function halo(x: number, y: number, r: number, color: string) {
    const glow = c.createRadialGradient(x, y, 0, x, y, r)
    glow.addColorStop(0, color)
    glow.addColorStop(0.4, color + '63')
    glow.addColorStop(1, color + '00')
    c.fillStyle = glow
    c.fillRect(x - r, y - r, r * 2, r * 2)
  }
  halo(w * 0.61, h * 0.41, h * 0.36, adventure ? sky[3] : peach)
  if (adventure === 2 || (!adventure && world === 2)) {
    // Aurora curtains. Their upper edges dissolve into the star field.
    for (let i = 0; i < 3; i++) {
      const color = (
        adventure === 2 && world === 1 ? ['#ffcaff', '#935fff', '#8be7ff'] : ['#30ffcf', '#579fff', '#a597ff']
      )[i]
      const grad = c.createLinearGradient(0, 0, 0, 480)
      grad.addColorStop(0, color + '00')
      grad.addColorStop(0.6, color + '56')
      grad.addColorStop(1, color + '00')
      c.fillStyle = grad
      for (let x = 0; x < w; x += 2) {
        const y = 260 + Math.sin(x * 0.004 + i) * 90 + Math.sin(0.012 * x) * 15 + i * 58
        c.globalAlpha = 0.32 + rand() * 0.39
        c.fillRect(x, 0, 2, y)
        c.fillRect(x, 0, 2, y - 35)
      }
    }
  }

  for (let i = 0; i < 950; i++) {
    const x = rand() * w
    const y = rand() * 500
    const s = 0.25 + rand() ** 3 * 2.2
    c.fillStyle = '#ffffff'
    c.globalAlpha = rand() * (1 - y / 630)
    c.beginPath()
    c.arc(x, y, s, 0, TAU)
    c.fill()
    if (s > 2.25) {
      c.fillRect(x - 0.8, y - 10, 1.6, 20)
      c.fillRect(x - 7, y - 0.8, 14, 1.6)
      halo(x, y, 21, peach)
    }
  }
  c.globalAlpha = 1

  function planet(x: number, y: number, r: number, rings: boolean) {
    const palette = planets[(world + adventure + (rings ? 0 : 1)) % 3]
    c.save()
    c.translate(x, y)
    c.rotate((leg === 1 ? 1 : -1) * (0.28 + world * 0.07))
    halo(0, 0, r * 1.53, palette[0])
    function band(front: boolean) {
      for (const [radius, width, opacity] of [
        [1.87, 0.012, 0.7],
        [1.76, 0.14, 0.92],
        [1.63, 0.045, 0.58],
        [1.55, 0.03, 0.47],
        [1.47, 0.07, 0.38],
      ]) {
        c.beginPath()
        c.ellipse(0, 0, radius * r, radius * r * 0.19, 0, front ? 0 : Math.PI, front ? Math.PI : TAU)
        c.strokeStyle = palette[0]
        c.globalAlpha = opacity
        c.lineWidth = r * width
        c.stroke()
      }
      c.globalAlpha = 1
    }
    if (rings) band(false)
    c.save()
    c.beginPath()
    c.arc(0, 0, r, 0, TAU)
    c.clip()
    const shade = c.createRadialGradient(0.5 * r, -0.65 * r, r * 0.04, 0.35 * r, -0.59 * r, r * 1.75)
    palette.forEach((color, i) => shade.addColorStop(i / 4, color))
    c.fillStyle = shade
    c.fillRect(-r, -r, 2 * r, 2 * r)
    for (let i = 0; i < 52; i++) {
      c.beginPath()
      const a = rand() * 2 - 1
      c.moveTo(-r, a * r)
      c.bezierCurveTo(-0.45 * r, (a + 0.11) * r, 0.45 * r, (a + 0.28) * r, r, a * r)
      c.globalAlpha = 0.04 + rand() * 0.15
      c.strokeStyle = rand() < 0.6 ? palette[0] : palette[4]
      c.lineWidth = rand() ** 3 * 0.13 * r
      c.stroke()
    }
    c.globalAlpha = 1
    const rim = c.createRadialGradient(0, 0, r * 0.82, 0, 0, r)
    rim.addColorStop(0, '#fffdee00')
    rim.addColorStop(0.87, '#fff5cb44')
    rim.addColorStop(1, '#ffffec')
    c.fillStyle = rim
    c.fillRect(-r, -r, 2 * r, 2 * r)
    c.restore()
    if (rings) band(true)
    c.restore()
  }

  const dir = leg === 1 ? -1 : 1
  planet(w / 2 + dir * 313, 315, adventure === 1 ? 185 : adventure === 2 ? 93 : 148, true)
  planet(w / 2 - dir * 468, 312, 51, false)
  planet(w / 2 - dir * 559, 245, 19, false)
  for (let i = 0; i < 6; i++) {
    const x = rand() * w
    const y = 100 + rand() * 290
    const streak = c.createLinearGradient(x, y, x + 215, y - 81)
    streak.addColorStop(0, '#ffffee')
    streak.addColorStop(1, '#ffffff00')
    c.fillStyle = streak
    c.beginPath()
    c.moveTo(x, y - 1.8)
    c.lineTo(x + 215, y - 81)
    c.lineTo(x, y + 1.8)
    c.fill()
    halo(x, y, 16, '#ffffff')
  }
  for (let layer = 0; layer < 5; layer++) {
    const y = 556 + layer * 46
    const shade = c.createLinearGradient(0, y - 150, 0, y + 90)
    shade.addColorStop(0, adventure ? sky[2] : world === 2 ? '#6d7cd2' : '#fffbdd')
    shade.addColorStop(0.43, layer % 2 ? sky[2] : sky[3])
    shade.addColorStop(1, sky[4] + '00')
    c.fillStyle = shade
    c.globalAlpha = 0.48
    for (let x = -100; x < w + 110;) {
      const r = 30 + rand() ** 2 * 122
      const center = y + Math.sin(x * 0.01 + layer) * 21 - Math.abs(x - w / 2) * 0.056
      c.beginPath()
      c.arc(x, center, r, Math.PI, TAU)
      c.lineTo(x + r, y + 95)
      c.lineTo(x - r, y + 95)
      c.fill()
      x += r * (0.5 + rand() * 0.5)
    }
  }
  const map = new CanvasTexture(canvas)
  map.colorSpace = SRGBColorSpace
  return map
}
