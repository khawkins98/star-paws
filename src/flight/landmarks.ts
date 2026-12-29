import { CylinderGeometry, IcosahedronGeometry, SphereGeometry, TorusGeometry } from 'three'
import { Batch, box, post, tip, TAU } from './geometry'

const lamp = new IcosahedronGeometry(0.98)
const dome = new SphereGeometry(1, 10, 6)
const disk = new CylinderGeometry(1, 1, 1, 24)
const dish = new CylinderGeometry(1, 0.31, 1, 18)
const steel = 0x38467a,
  gold = 0xff9123,
  teal = 0x55fdff,
  white = 0xfff1de

/** The cargo harbour, night market and express platforms use the same
 *  station hulls. Everything on one island shares one draw call. */
export function station(b: Batch, world: number, variant: number, far: boolean) {
  b.add(disk, steel, 0, -0.7, 0, 5, 1.22, 5)
  b.add(disk, 0x8e77ae, 0, -0.07, 0, 5.08, 0.14, 5.08)
  b.add(disk, variant % 2 ? teal : 0xffbd5a, 0, -0.53, 0, 5.04, 0.17, 5.04, 0, 0, 0, 1)
  b.add(dish, 0x29284d, 0, -2.61, 0, 4.62, 2.7, 4.62)
  b.add(post, steel, 0, -4, 0, 1.58, 1.11, 1.58)
  b.add(post, teal, 0, -4.47, 0, 1.61, 0.12, 1.61, 0, 0, 0, 1)
  b.add(tip, steel, 0, -5.7, 0, 1.42, 2.4, 1.42, Math.PI)

  if (!far)
    for (let i = 0; i < 12; i++) {
      const a = (TAU * i) / 12
      b.add(box, 0xffbf57, 4.93 * Math.sin(a), -0.92, 4.93 * Math.cos(a), 0.89, 0.16, 0.17, 0, a, 0, 1)
    }

  function cargo(x: number, y: number, z: number) {
    b.add(box, white, x, y + 0.82, z, 1.78, 1.63, 1.78)
    for (const side of [-1, 1]) b.add(box, gold, x + side * 0.64, y + 0.82, z, 0.25, 1.69, 1.86)
    b.add(box, steel, x, y + 0.94, z + 0.903, 0.83, 0.43, 0.075)
    b.add(box, teal, x, y + 0.92, z + 0.945, 0.66, 0.17, 0.053, 0, 0, 0, 1)
  }
  function stall() {
    const fabric = [0xff3441, 0x1ba9c8, 0xe72071, 0xf13950][variant]
    b.add(box, 0xa34058, 0, 0.81, 0.24, 5.54, 1.62, 2.68)
    b.add(box, gold, 0, 1.69, 0.24, 5.9, 0.26, 2.98)
    for (const side of [-1, 1]) b.add(box, 0x96383b, side * 2.52, 2.4, 0, 0.23, 4.7, 0.26)
    for (let i = -3; i <= 3; i++) {
      const c = i % 2 ? fabric : white
      b.add(box, c, i * 0.88, 4.21, 0.23, 0.88, 0.34, 4.34, 0.235)
      b.add(box, c, i * 0.88, 3.54, 2.31, 0.88, 0.46, 0.21)
      b.add(lamp, i % 2 ? 0xffc521 : 0xff4376, i * 0.69, 2, 0.81, 0.39, 0.39, 0.39, 0, 0, 0, 0.35)
    }
  }
  function express() {
    b.add(box, steel, 0, 0.18, 0, 10.36, 0.41, 2.85)
    b.add(box, teal, 0, 0.2, 1.45, 10.31, 0.18, 0.13, 0, 0, 0, 1)
    for (const side of [-1, 1]) {
      const x = side * 1.98
      b.add(box, white, x, 1.56, 0, 3.81, 2.11, 2.44)
      b.add(box, gold, x, 1.13, 0, 3.83, 0.38, 2.49)
      b.add(box, 0x212056, x, 2.03, 0, 3.84, 0.96, 2.53)
      for (let i = -1; i <= 1; i++)
        b.add(box, 0xffcb76, x + i * 1.15, 2.04, 1.28, 0.97, 0.59, 0.07, 0, 0, 0, 1)
      b.add(dome, white, side * 3.76, 1.52, 0, 1.41, 1.06, 1.22)
      b.add(dome, 0x283470, side * 3.87, 1.88, 0, 1.26, 0.72, 1.18)
      b.add(dome, teal, side * 4.85, 1.54, 0.18, 0.34, 0.11, 0.73, 0, 0, 0, 1)
    }
  }
  function skyline() {
    for (let i = -1; i <= 1; i++) {
      const h = 4 + (i === 0 ? variant + 3 : 0)
      b.add(post, steel, i * 1.98, h / 2, -1, 0.87, h, 0.87)
      for (let j = 1; j < h; j += 1.2) b.add(post, 0xffca71, i * 1.98, j, -1, 0.896, 0.27, 0.896, 0, 0, 0, 1)
      b.add(tip, gold, i * 1.98, h + 0.91, -1, 0.86, 1.96, 0.86)
    }
  }
  if (world === 0 && variant !== 3) {
    for (let i = -1; i <= 1; i++) cargo(i * 1.93, 0, 0.68)
    cargo(0, 1.68, 0.68)
    cargo(variant % 2 ? -1.93 : 1.93, 1.68, 0.68)
    if (variant === 0) cargo(0, 3.36, 0.68)
  } else if (world === 1 && variant !== 3) stall()
  else if (world === 2 && variant % 2 === 0) express()
  else skyline()
  if (world !== 2) {
    for (const side of [-1, 1]) b.add(box, steel, side * 3.75, 3.57, 0, 0.17, 7.14, 0.17)
    for (let i = -3; i <= 3; i++) {
      const x = i * 0.99,
        y = 6 + 0.1 * i * i
      b.add(box, steel, x, y, 0, 1.32, 0.11, 0.11, 0, 0, 0.2 * i)
      b.add(lamp, i % 2 ? 0xff4169 : 0xffba24, x, y - 0.5, 0, 0.44, 0.55, 0.44, 0, 0, 0, 0.78)
      if (!far) b.add(box, 0xfff3a5, x, y - 0.49, 0, 0.73, 0.11, 0.74, 0, 0, 0, 1)
    }
  }
}

/** Listening posts above the forest, echo caverns and frozen summits. */
export function relay(b: Batch, world: number, far: boolean) {
  b.add(post, steel, 0, 1.15, 0, 2.53, 2.3, 2.53)
  b.add(post, 0x112651, 0, 1.56, 0, 2.64, 0.92, 2.64)
  for (let i = 0; i < 9; i++) {
    const a = (TAU * i) / 9
    b.add(box, 0xffd571, 2.54 * Math.sin(a), 1.52, 2.54 * Math.cos(a), 1.17, 0.54, 0.11, 0, a, 0, 1)
  }
  b.add(post, world === 2 ? white : 0x74a7c7, 0, 2.37, 0, 2.7, 0.23, 2.7)
  for (const s of [-1, 1]) {
    b.add(box, steel, s * 0.69, 4.64, 0, 0.31, 4.56, 0.36, 0, 0, s * 0.14)
    b.add(box, teal, s * 0.69, 4.64, 0.19, 0.075, 4.56, 0.06, 0, 0, s * 0.14, 0.8)
    if (!far) b.add(box, steel, 0, 4.31, 0, 0.17, 3.72, 0.23, 0, 0, s * 0.44)
  }
  b.add(dish, 0x5b6eb6, 0, 7.03, 0, 2.53, 1.29, 2.53, 0.61, 0, 0.36)
  b.add(
    new TorusGeometry(2.53, 0.11, 5, 24).rotateX(-Math.PI / 2),
    teal,
    -0.23,
    7.53,
    0.35,
    1,
    1,
    1,
    0.61,
    0,
    0.36,
    1,
  )
  b.add(post, steel, -0.6, 8.36, 0.95, 0.1, 2.51, 0.1, 0.61, 0, 0.36)
  b.add(lamp, 0xff337e, -1.05, 9.52, 1.73, 0.34, 0.34, 0.34, 0, 0, 0, 1)
}

export function mushrooms(b: Batch, x: number, z: number, s: number) {
  b.add(post, 0xab77ed, x, 0.64 * s, z, 0.17 * s, 1.3 * s, 0.17 * s)
  b.add(dome, 0x7642fa, x, 1.38 * s, z, 1.01 * s, 0.69 * s, 1.01 * s)
  b.add(dome, 0xff81ef, x, 1.18 * s, z, 1.04 * s, 0.21 * s, 1.04 * s, 0, 0, 0, 0.91)
  for (let i = 0; i < 5; i++) {
    const a = (i * TAU) / 5
    b.add(
      lamp,
      teal,
      x + 0.69 * s * Math.sin(a),
      1.86 * s,
      z + 0.69 * s * Math.cos(a),
      0.16 * s,
      0.12 * s,
      0.16 * s,
      0,
      0,
      0,
      1,
    )
  }
}
