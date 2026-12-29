import { equipped } from '../blueprint'
import { voxelShip } from './voxel'
import {
  CylinderGeometry,
  ExtrudeGeometry,
  LatheGeometry,
  Mesh,
  Shape,
  SphereGeometry,
  TorusGeometry,
  Vector2,
} from 'three'
import { Batch, ball, box, paintShader, TAU } from './geometry'

const shell = new SphereGeometry(1, 16, 10)
const tube = new CylinderGeometry(1, 1, 1, 24)
const cowl = new CylinderGeometry(0.84, 1, 1, 24)
const exhaust = new TorusGeometry(0.169, 0.035, 8, 24)
const navy = 0x142351
const steel = 0x455b86
const ice = 0x9dffff
const white = 0xe9f0fd
const colors = [0xff6a0a, 0x05dcaf, 0x8e47f8, 0xff286b, 0xffb400]
const axis = Math.PI / 2

export const engineX = 0.79
export const engineY = -0.032
export const engineZ = 0.76

// Paint on adjacent patches of a single surface, following its curvature.
function sphereStrip(begin: number, end: number, segments: number) {
  return new SphereGeometry(1, 40, segments, 0, TAU, begin * Math.PI, (end - begin) * Math.PI)
}
function lathe(...points: [number, number][]) {
  return new LatheGeometry(
    points.map(([y, r]) => new Vector2(r, y)),
    24,
  )
}

export function makeShip(paint: number) {
  const b = new Batch()
  const coat = colors[paint] ?? colors[0]
  const layout = equipped()
  if (layout) return voxelShip(layout, coat, engineX, engineY, engineZ)
  // Smoothly striped body, raised mounting ring and a curved reflective dome.
  const body = (from: number, to: number, n: number, color: number) =>
    b.add(sphereStrip(from, to, n), color, 0, 0, -0.155, 0.574, 0.451, 1.214)
  body(0, 0.35, 7, coat)
  body(0.35, 0.375, 1, navy)
  body(0.375, 0.555, 5, white)
  body(0.555, 0.596, 2, steel)
  body(0.596, 1, 8, navy)
  b.add(
    lathe([0.18, 0.79], [0.297, 1.015], [0.366, 1.02], [0.402, 0.98]),
    navy,
    0,
    0,
    -0.122,
    0.409,
    1,
    0.712,
  )
  b.add(lathe([0.318, 1.025], [0.336, 1.026]), steel, 0, 0, -0.122, 0.409, 1, 0.712)
  b.add(lathe([0.402, 0.98], [0.415, 0.954], [0.421, 0.87]), white, 0, 0, -0.122, 0.409, 1, 0.712)
  const glass = sphereStrip(0, 0.5, 18)
  b.add(
    glass,
    (v) => {
      const ramp = [0x0b1c47, 0x0b295b, 0x075097, 0x0792d0, 0x39d0fb, 0x80e7ff]
      const f = v * (ramp.length - 1)
      const i = Math.min(Math.floor(f), ramp.length - 2)
      const channel = (k: number) =>
        Math.round(((ramp[i] >> k) & 255) * (1 - (f - i)) + ((ramp[i + 1] >> k) & 255) * (f - i))
      return (channel(16) << 16) + (channel(8) << 8) + channel(0)
    },
    0,
    0.415,
    -0.122,
    0.373,
    0.345,
    0.661,
    0,
    0,
    0,
    0.22,
  )
  for (const a of [0.18, 3.32]) {
    const gleam = new SphereGeometry(1, 9, 3, a, 0.79, 0.655, 0.09)
    b.add(gleam, 0xc2ffff, 0, 0.415, -0.122, 0.377, 0.35, 0.667, 0, 0, 0, 0.91)
    b.add(
      new SphereGeometry(1, 4, 3, a + 0.93, 0.165, 0.62, 0.094),
      ice,
      0,
      0.415,
      -0.122,
      0.377,
      0.35,
      0.667,
      0,
      0,
      0,
      0.95,
    )
  }

  const paw = (z: number, s: number) => {
    const badge = (x: number, y: number, w: number, h: number, rz = 0) =>
      b.add(ball, white, x * s, y * s + 0.02, z, w * s, h * s, 0.013, 0, 0, rz, 1)
    badge(0, -0.064, 0.096, 0.075)
    for (const sign of [-1, 1]) {
      badge(0.048 * sign, 0.084, 0.036, 0.054, -sign * 0.14)
      badge(0.125 * sign, 0.011, 0.031, 0.046, -sign * 0.43)
    }
  }
  // Forward crest, tail shield and a luminous paw print.
  b.add(tube, navy, 0, 0.02, -1.346, 0.161, 0.058, 0.161, axis)
  b.add(tube, steel, 0, 0.02, -1.374, 0.137, 0.027, 0.137, axis)
  b.add(tube, navy, 0, 0.02, -1.387, 0.117, 0.012, 0.117, axis)
  paw(-1.394, 0.61)
  b.add(tube, navy, 0, 0.02, 0.89, 0.333, 0.201, 0.333, axis)
  b.add(cowl, coat, 0, 0.02, 1.024, 0.317, 0.14, 0.317, axis)
  b.add(tube, navy, 0, 0.02, 1.089, 0.211, 0.038, 0.211, axis)
  paw(1.11, 1)

  for (const side of [-1, 1]) {
    const x = side * engineX
    for (let i = 0; i < 3; i++) {
      const px = (0.189 + i * 0.061) * side
      const pz = -1.293 + i * 0.066
      b.add(ball, navy, px, 0.027, pz, 0.045, 0.059, 0.053, 0, -side * 0.74)
      b.add(ball, ice, px, 0.027, pz - 0.029, 0.026, 0.035, 0.041, 0, -side * 0.74, 0, 0.88)
    }
    // Swept wings. A bevel catches the light on both leading edges.
    function wing(color: number, points: number[][], thickness: number, y: number) {
      const shape = new Shape()
      points.forEach(([x, z], i) => {
        if (i) shape.lineTo(side * x, z)
        else shape.moveTo(side * x, z)
      })
      shape.closePath()
      const foil = new ExtrudeGeometry(shape, {
        depth: thickness,
        bevelThickness: 0.022,
        bevelSize: 0.022,
        bevelSegments: 2,
      })
      b.add(foil, color, 0, y, 0, 1, 1, 1, axis)
    }
    wing(
      navy,
      [
        [0.29, -0.74],
        [1.61, 0.426],
        [1.57, 0.79],
        [0.3, 0.486],
      ],
      0.092,
      0.04,
    )
    wing(
      white,
      [
        [0.29, -0.767],
        [1.59, 0.398],
        [1.55, 0.717],
        [0.3, 0.445],
      ],
      0.086,
      0.088,
    )
    wing(
      coat,
      [
        [1.184, 0.057],
        [1.583, 0.415],
        [1.552, 0.707],
        [1.208, 0.629],
      ],
      0.018,
      0.112,
    )
    b.add(shell, navy, side * 1.526, 0.123, 0.488, 0.114, 0.14, 0.459)
    b.add(shell, coat, side * 1.576, 0.344, 0.608, 0.072, 0.359, 0.25, 0.48, 0, -side * 0.29)
    b.add(ball, ice, side * 1.522, 0.137, 0.913, 0.064, 0.06, 0.053, 0, 0, 0, 1)
    // Intake fans and rounded cowling. Each adjacent colour uses a shared
    // radius at its seam, keeping the panels flush at all viewing angles.
    function band(color: number, ...profile: [number, number][]) {
      b.add(lathe(...profile), color, x, engineY, 0, 1, 1, 1, axis)
    }
    band(steel, [-0.682, 0.173], [-0.81, 0.184], [-0.848, 0.209], [-0.844, 0.228])
    band(coat, [-0.844, 0.228], [-0.809, 0.253], [-0.737, 0.27], [-0.65, 0.282])
    band(navy, [-0.65, 0.282], [-0.608, 0.285])
    band(white, [-0.608, 0.285], [-0.341, 0.312], [-0.164, 0.322], [0.103, 0.322])
    band(coat, [0.103, 0.322], [0.244, 0.316])
    band(white, [0.244, 0.316], [0.363, 0.294])
    band(navy, [0.363, 0.294], [0.438, 0.294])
    b.add(tube, navy, x, engineY, -0.686, 0.18, 0.018, 0.18, axis)
    for (let i = 0; i < 10; i++) {
      const a = (i * TAU) / 10
      b.add(
        box,
        steel,
        x + Math.cos(a) * 0.116,
        engineY + Math.sin(a) * 0.116,
        -0.718,
        0.112,
        0.029,
        0.052,
        0,
        0,
        a + 0.33,
      )
    }
    b.add(exhaust, 0x60e5ff, x, engineY, -0.779, 0.975, 0.975, 0.484, 0, 0, 0, 0.78)
    b.add(ball, ice, x, engineY, -0.741, 0.062, 0.062, 0.071, 0, 0, 0, 0.85)
    b.add(cowl, coat, x, engineY, 0.519, 0.316, 0.19, 0.316, axis)
    b.add(cowl, steel, x, engineY, 0.659, 0.26, 0.156, 0.26, axis)
    b.add(tube, navy, x, engineY, 0.718, 0.211, 0.094, 0.211, axis)
    b.add(exhaust, 0x27daff, x, engineY, engineZ)
    b.add(ball, 0xf2ffff, x, engineY, engineZ, 0.159, 0.159, 0.064, 0, 0, 0, 1)
    for (let i = 0; i < 3; i++) {
      b.add(box, navy, x, 0.286, 0.043 - 0.079 * i, 0.147, 0.021, 0.04)
    }
  }
  return new Mesh(b.finish(), paintShader(0))
}
