import {
  CylinderGeometry,
  IcosahedronGeometry,
  Mesh,
  Scene,
  ShaderMaterial,
  SphereGeometry,
  TorusGeometry,
} from 'three'
import { station, relay, mushrooms } from './landmarks'
import { Batch, box, pebble, post, randomSequence, TAU, tip } from './geometry'

const land = [
  {
    turf: 0x70de37,
    edge: 0x19895d,
    stone: 0x665090,
    dark: 0x492f76,
    sand: 0xe7be76,
    pine: 0x13875c,
    light: 0x48ce5c,
    gem: 0x1af4ea,
    frost: 0xb9fbff,
  },
  {
    turf: 0xffae25,
    edge: 0xee6341,
    stone: 0xc33544,
    dark: 0x852662,
    sand: 0xff9454,
    pine: 0xff5863,
    light: 0xff9556,
    gem: 0xffc735,
    frost: 0xffed92,
  },
  {
    turf: 0xecffff,
    edge: 0x80eaff,
    stone: 0x3e5dc0,
    dark: 0x35318b,
    sand: 0x728de0,
    pine: 0x3e71b7,
    light: 0x79c6e8,
    gem: 0xa79dff,
    frost: 0x77ffff,
  },
]

const signalLand = [
  {
    turf: 0x166c74,
    edge: 0x0d5257,
    stone: 0x293979,
    dark: 0x232351,
    sand: 0x31639c,
    pine: 0x115064,
    light: 0x0e9989,
    gem: 0xab55ff,
    frost: 0x74ffff,
  },
  {
    turf: 0x4841a2,
    edge: 0x21275c,
    stone: 0x402771,
    dark: 0x232353,
    sand: 0x6329c9,
    pine: 0x9146fb,
    light: 0xff61ee,
    gem: 0xb062ff,
    frost: 0xffc7ff,
  },
  { ...land[2], stone: 0x284591, dark: 0x1e2770, gem: 0xb257f1 },
]
const crag = new IcosahedronGeometry(1)
const puff = new SphereGeometry(1, 7, 5)
const trunk = new CylinderGeometry(0.7, 1, 1, 7)
const bush = new CylinderGeometry(0.18, 1, 1, 8)
const quartz = new CylinderGeometry(1, 0.7, 1, 7)
const pillar = new CylinderGeometry(0.82, 1, 1, 8)

function stoneBelt(top: number, bottom: number) {
  const geo = new CylinderGeometry(top, bottom, 1, 12, 1, false, 0)
  const pos = geo.attributes.position
  for (let i = 0; i < pos.count; i++) {
    const theta = Math.atan2(pos.getX(i), pos.getZ(i))
    const r = 1 + 0.071 * Math.sin(theta * 3) + 0.038 * Math.sin(theta * 5 + 2.13)
    pos.setXYZ(i, r * pos.getX(i), pos.getY(i), r * pos.getZ(i))
  }
  return geo
}
const rim = stoneBelt(0.91, 1)
const shelf = stoneBelt(1, 0.93)
const cliff = stoneBelt(1, 0.79)
const cone = stoneBelt(0.79, 0.29)
const point = stoneBelt(0.29, 0)

function island(world: number, variant: number, seed: number, adventure: number, far = false) {
  const rand = randomSequence(seed)
  const detail = randomSequence(seed + 274)
  const b = new Batch()
  if (adventure === 1) {
    station(b, world, variant, far)
    return b.finish()
  }
  const signal = adventure === 2
  const t = (signal ? signalLand : land)[world]
  // Shoreline, layers of soil, and a suspended rocky keel.
  b.add(rim, t.turf, 0, -0.26, 0, 5, 0.52, 5)
  b.add(shelf, t.edge, 0, -0.8, 0, 5, 0.56, 5)
  b.add(cliff, t.sand, 0, -1.32, 0, 4.65, 0.48, 4.65)
  b.add(cone, t.stone, 0, -3.1, 0, 4.65, 3.08, 4.65)
  b.add(point, t.dark, 0, -5.76, 0, 4.65, 2.24, 4.65)
  for (let i = 0; i < 11; i++) {
    const a = (i * TAU) / 11
    const x = Math.sin(a),
      z = Math.cos(a)
    const s = 0.81 + rand() * 0.86
    const height = 1.49 + rand() * 1.26
    b.add(crag, i % 2 ? t.stone : t.dark, 2.64 * x, -2.47, 2.64 * z, s, height, s, -0.29 * z, a, 0.31 * x)
    if (!far || i % 2)
      b.add(crag, t.turf, 4.29 * x, -0.24, 4.29 * z, 1.31, 0.54 + detail() * 0.29, 1.21, 0, a)
    if (i % 3 === 0) {
      b.add(crag, t.dark, 4.5 * x, -5 - rand() * 2, 4.5 * z, 0.45, 0.6, 0.38, a)
      b.add(tip, t.gem, 2.68 * x, -3.58, 2.68 * z, 0.74, 3.64, 0.74, Math.PI + 0.14 * z, a, -0.14 * x, 0.27)
      if (!far) {
        b.add(
          tip,
          t.frost,
          2.73 * x + 0.42,
          -3.24,
          2.73 * z + 0.39,
          0.37,
          2.77,
          0.37,
          Math.PI + 0.21 * z,
          a,
          -0.22 * x,
          0.34,
        )
        b.add(crag, t.gem, 4.48 * x + 0.63, -5.76 - detail() * 1.7, 4.59 * z, 0.26, 0.37, 0.26, a)
      }
    }
  }

  function crystal(x: number, z: number, s: number, angle: number, color: number) {
    b.add(quartz, color, x, 0.43 * s, z, 0.24 * s, 1.1 * s, 0.24 * s, 0, 0, angle, 0.17)
    b.add(
      tip,
      t.frost,
      x - Math.sin(angle) * 0.7 * s,
      0.43 * s + Math.cos(angle) * 0.7 * s,
      z,
      0.24 * s,
      0.31 * s,
      0.24 * s,
      0,
      0,
      angle,
      0.4,
    )
  }
  function tree(x: number, z: number, s: number) {
    b.add(post, t.edge, x - 0.19 * s, 0.013, z, 0.95 * s, 0.025, 0.79 * s)
    b.add(trunk, 0x8e5446, x, 0.6 * s, z, 0.23 * s, 1.43 * s, 0.23 * s)
    if (world === 1) {
      // Wild alien parasol mushrooms in Ember Canyon.
      b.add(puff, t.pine, x, 1.73 * s, z, 1.16 * s, 0.72 * s, 1.16 * s)
      b.add(puff, 0xffedaa, x, 1.47 * s, z, 1.2 * s, 0.23 * s, 1.2 * s)
      if (!far)
        for (let i = 0; i < 5; i++) {
          const a = (i * TAU) / 5
          b.add(pebble, 0xfff0a2, x + 0.77 * s * Math.sin(a), 2.22 * s, z + 0.77 * s * Math.cos(a), 0.18 * s)
        }
    } else {
      b.add(bush, t.pine, x, 1.62 * s, z, 1.12 * s, 1.95 * s, 1.12 * s)
      b.add(bush, t.light, x, 2.36 * s, z, 0.92 * s, 1.74 * s, 0.92 * s)
      b.add(
        tip,
        world === 2 ? t.turf : signal ? 0x25d1ba : 0x67d537,
        x,
        3.2 * s,
        z,
        0.72 * s,
        1.79 * s,
        0.72 * s,
      )
      if (world === 2) {
        b.add(pebble, 0xffee8b, x, 4.1 * s, z, 0.16 * s, 0.22 * s, 0.16 * s, 0, 0, 0, 1)
      }
    }
  }

  if (signal && variant === 1) {
    relay(b, world, far)
    crystal(-2.95, 0.36, 2.4, 0.28, t.gem)
  } else if (signal && variant === 0 && world !== 2) {
    mushrooms(b, -2.16, -0.43, 1.96)
    mushrooms(b, 1.53, 1.08, 1.52)
    mushrooms(b, -0.88, 2.5, 0.87)
    crystal(1.7, -1.7, 4.62, -0.13, t.gem)
  } else if (variant === 0) {
    // Cascades always flow towards local +z.
    b.add(post, 0x50edff, 0, 0.03, 1.8, 2.24, 0.12, 2.4)
    for (let i = 0; i < 7; i++) {
      const x = (i - 3) * 0.38
      const length = rand() * 3 + 14
      b.add(
        box,
        i % 2 ? 0x57ccff : 0x42c5f9,
        x,
        -length / 2 + 0.03,
        5.19,
        0.41,
        length,
        0.21,
        -0.05,
        0,
        0,
        0.44,
      )
      b.add(box, 0x56e5ff, x, 0, 4.05, 0.41, 0.15, 1.8, 0, 0, 0, 0.44)
      if (!far) b.add(puff, 0xd4fffe, x, 0.06, 4.85, 0.3, 0.18 + detail() * 0.21, 0.3)
      if (!far) b.add(box, 0x9fffff, x, -1 - detail() * 3, 5.29, 0.12, 2 + detail(), 0.39, -0.05, 0, 0, 0.7)
    }
    for (let i = 0; i < 5; i++) {
      b.add(puff, 0xbaf5ff, (i - 2) * 1.12, -14.77 + rand() * 0.8, 5.85, 1.62, 0.83 + rand(), 1.49)
    }
    tree(-2.41, -0.7, 1.5)
    tree(2.4, -0.92, 1.2)
    crystal(0, -2.4, 3, 0, t.gem)
  } else if (variant === 1) {
    // Tall broken columns give the landscapes different silhouettes.
    for (let i = 0; i < 5; i++) {
      const a = (i * TAU) / 5
      const x = Math.sin(a) * 1.67
      const z = Math.cos(a) * 1.67
      const h = (2 + rand() * 4.5) * (world === 1 ? 1.62 : 1)
      b.add(pillar, t.stone, x, h * 0.49, z, 1.46, h, 1.46)
      b.add(post, t.sand, x, h * 0.78, z, 1.32, h * 0.11, 1.32)
      b.add(post, t.turf, x, h, z, 1.44, 0.47, 1.44)
    }
  } else if (variant === 2) {
    tree(0.6, -1.6, 2.24)
    tree(2.5, 1, 1.55)
    tree(-2.4, 0.63, 1.8)
    tree(0.45, 2.6, 0.9)
  } else {
    crystal(0, -1, 5.5, 0.15, t.gem)
    crystal(-1.72, 0.57, 3.3, 0.39, t.frost)
    crystal(1.91, 0.21, 3.7, -0.52, t.gem)
    crystal(0.82, 1.56, 1.63, -0.32, 0xff80bd)
  }

  if (!far)
    for (let i = 0; i < 11; i++) {
      const a = (i * TAU) / 11
      const x = Math.sin(a) * 3.69
      const z = Math.cos(a) * 3.69
      if (variant === 0 && z > 2.5) continue
      const s = 0.42 + rand() * 0.5
      b.add(pebble, t.edge, x, 0.16, z, s, s * 0.78, s, 0, a)
      if (i % 3 === 0) {
        crystal(x + 0.24, z, s * 2.12, -0.3, t.gem)
      } else {
        for (let j = 0; j < 3; j++) {
          b.add(
            pebble,
            i % 2 ? 0xff649d : 0xffe655,
            x + 0.36 * Math.sin(j * 2),
            s * 0.83,
            z + 0.36 * Math.cos(j * 2),
            0.21,
            0.24,
            0.21,
          )
        }
      }
    }
  return b.finish()
}

function cloud(world: number, adventure: number) {
  const b = new Batch()
  const rand = randomSequence(499)
  for (let i = 0; i < 7; i++) {
    const x = -6 + rand() * 12
    const s = 1.2 + rand() * 2.1
    b.add(
      puff,
      (adventure === 1
        ? [0x6a76bc, 0xb14893, 0x522889]
        : adventure === 2
          ? [0x18448b, 0x341e81, 0x485199]
          : [0xc1dbff, 0xffb49d, 0x717ed0])[world],
      x,
      rand() * 2 - Math.abs(x) * 0.24,
      rand() * 4,
      s * 1.41,
      s,
      s,
      0,
      0,
      0,
      0.32,
    )
  }
  return b.finish()
}

function gate() {
  const b = new Batch()
  b.add(new TorusGeometry(11, 0.59, 8, 48), 0x43548b, 0, 0, 0)
  b.add(new TorusGeometry(10.43, 0.14, 6, 48), 0xffd065, 0, 0, 0, 1, 1, 1, 0, 0, 0, 1)
  for (let i = 0; i < 12; i++) {
    const a = (TAU * i) / 12
    b.add(new TorusGeometry(11, 0.76, 8, 5, 0.39), 0xe2f3ff, 0, 0, 0, 1, 1, 1, 0, 0, a + 0.067)
    b.add(post, 0xffa82a, 11 * Math.cos(a), 11 * Math.sin(a), 0, 0.81, 0.93, 0.81, 0, 0, a)
    b.add(puff, 0xffd588, 11 * Math.cos(a), 11 * Math.sin(a), 0.71, 0.37, 0.22, 0.22, 0, 0, a, 1)
  }
  return b.finish()
}

/** Offset of the course centre at distance d. Flight, camera and level
 *  geometry all share this curve, so a bend never blocks the way. */
export function courseX(d: number, leg: number) {
  return Math.sin(d / 32) * 4.23 + Math.sin(d / 22 + leg * 2) * 2.72
}

export function buildScenery(
  scene: Scene,
  shader: ShaderMaterial,
  world: number,
  leg: number,
  distance: number,
  adventure = 0,
) {
  const r = randomSequence(8142 + world * 318 + leg * 915 + adventure * 4325)
  const islands = [0, 1, 2, 3].map((i) => island(world, i, 78232 + i * 33 + leg, adventure))
  const distant = [0, 1, 2, 3].map((i) => island(world, i, 78232 + i * 33 + leg, adventure, true))
  const clouds = cloud(world, adventure)
  const gates = gate()
  const shapes = [...islands, ...distant, clouds, gates]
  if ((adventure === 1 && world === 2) || (adventure === 2 && world === 1)) {
    // The railway follows the bends of the route below the flight corridor.
    // In Echo Caves the same curve positions an overhead crystal ceiling.
    const scenery = new Batch()
    for (let d = 0; d < distance + 140; d += 9) {
      const x = courseX(d, leg),
        delta = courseX(d + 9, leg) - x
      if (adventure === 1) {
        const angle = -Math.atan2(delta, 9)
        const length = Math.hypot(delta, 9) + 0.16
        for (const side of [-1, 1]) {
          const center = x + delta * 0.5 + side * 2.7
          scenery.add(box, 0x263e82, center, -6.84, -d - 4.5, 0.57, 0.45, length, 0, angle)
          scenery.add(box, 0x3cecff, center, -6.58, -d - 4.5, 0.32, 0.113, length, 0, angle, 0, 1)
        }
        scenery.add(box, 0x544282, x, -7.16, -d, 6.45, 0.31, 0.81)
        if (d % 36 === 0) scenery.add(post, 0x304682, x, -12, -d, 0.96, 10, 0.96)
      } else {
        if (d % 81 >= 54) continue
        const y = 13.7 + Math.sin(d * 0.08)
        scenery.add(crag, 0x291e60, x, y, -d, 23, 3.8, 10)
        for (let i = -1; i <= 1; i++) {
          const h = 5.8 + 1.25 * Math.sin(d + i)
          scenery.add(
            tip,
            i === 0 ? 0xc579ff : 0x996afa,
            x + i * 5 + Math.sin(d * 0.31),
            y - h * 0.5,
            -d + 3 * i,
            2.1,
            h,
            2.1,
            Math.PI,
            0,
            i * 0.22,
            0.43,
          )
        }
      }
    }
    const geo = scenery.finish()
    shapes.push(geo)
    scene.add(new Mesh(geo, shader))
  }
  const instances: { mesh: Mesh; full: typeof clouds; far: typeof clouds; background: boolean }[] = []
  function put(
    shape: typeof clouds,
    d: number,
    x: number,
    y: number,
    scale: number,
    angle = 0,
    background = false,
  ) {
    const mesh = new Mesh(shape, shader)
    mesh.position.set(courseX(d, leg) + x, y, -d)
    mesh.scale.setScalar(scale)
    mesh.rotation.y = angle
    mesh.updateMatrix()
    mesh.matrixAutoUpdate = false
    scene.add(mesh)
    instances.push({ mesh, full: shape, far: distant[islands.indexOf(shape)] ?? shape, background })
  }
  for (let d = 0; d < distance + 156; d += 18) {
    for (const side of [-1, 1]) {
      const s = 0.9 + r() * 0.74
      const v = (Math.floor(d / 18) + leg + (side < 0 ? 1 : 0)) % 4
      put(
        islands[v],
        d + r() * 10,
        side * ((d % 108 === 36 ? 13 : 8.5) + s * 5 + r() * 2),
        r() * 9 - (adventure ? 6.5 : 5),
        s,
        -side * ((adventure ? 0.49 : 0.78) + r() * 0.38),
      )
      put(
        islands[Math.floor(r() * 4)],
        d + r() * 8,
        side * (28 + r() * 30),
        r() * 29 - 14,
        1 + r() * 2,
        r() * TAU,
        true,
      )
      put(clouds, d, side * (8 + r() * 36), -9 - r() * 8, 1.05 + r(), 0, true)
    }
    put(clouds, d + 6, r() * 7 - 3.5, -12 - r() * 4, 1.12 + r() * 0.36)
    if (d % 108 === 0) put(gates, d + 38, 0, -0.22, 0.91, 0)
  }
  // Draw only the main silhouettes on remote islands. Near the player
  // switch to the detailed model, with the same trees and crystal clusters.
  const update = (progress: number, quality: number) => {
    const low = quality < 0.8
    // At the lowest scales keep the trail, gates and both banks of the course.
    // Omit the second row of islands and clouds beyond them.
    const sparse = quality < 0.55
    for (const { mesh, full, far, background } of instances) {
      const z = -mesh.position.z - progress
      const range = low ? (full === clouds ? 52 : 98) : 144
      mesh.visible = !(sparse && background) && z > -19 && z < range
      if (!mesh.visible) continue
      mesh.geometry = Math.hypot(z, mesh.position.x) > (sparse ? 20 : low ? 29 : 64) ? far : full
    }
  }
  const dispose = () => shapes.forEach((shape) => shape.dispose())
  return { update, dispose }
}
