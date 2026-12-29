import {
  BufferGeometry,
  DoubleSide,
  DynamicDrawUsage,
  ExtrudeGeometry,
  Float32BufferAttribute,
  Mesh,
  ShaderMaterial,
  Shape,
  TorusGeometry,
  Vector3,
} from 'three'
import { ball, Batch, box, TAU } from './geometry'

export function sparkShape() {
  const b = new Batch()
  const shape = new Shape()
  shape.moveTo(0, 0.92)
  shape.bezierCurveTo(0.29, 0.31, 0.23, 0.29, 0.83, 0)
  shape.bezierCurveTo(0.23, -0.29, 0.29, -0.31, 0, -0.92)
  shape.bezierCurveTo(-0.29, -0.31, -0.23, -0.29, -0.83, 0)
  shape.bezierCurveTo(-0.23, 0.29, -0.29, 0.31, 0, 0.92)
  const star = new ExtrudeGeometry(shape, {
    depth: 0.1,
    bevelThickness: 0.1,
    bevelSize: 0.071,
    bevelSegments: 2,
    curveSegments: 3,
  })
  b.add(star, 0xff8304, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0.74)
  b.add(star, 0xffdb13, 0, 0, 0.102, 0.83, 0.83, 0.73, 0, 0, 0, 0.77)
  b.add(star, 0xfffcec, 0, 0, 0.214, 0.51, 0.51, 0.35, 0, 0, 0, 1)
  return b.finish()
}

export function boostShape() {
  const b = new Batch()
  b.add(new TorusGeometry(3.2, 0.28, 8, 48), 0x126198, 0, 0, 0)
  b.add(new TorusGeometry(3.2, 0.182, 8, 48), 0x2bf7dc, 0, 0, 0.24, 1, 1, 1, 0, 0, 0, 0.91)
  b.add(new TorusGeometry(3.2, 0.066, 6, 48), 0xf2ffff, 0, 0, 0.418, 1, 1, 1, 0, 0, 0, 1)
  const section = new TorusGeometry(3.43, 0.14, 7, 6, 0.39)
  for (let i = 0; i < 8; i++) {
    const a = (i * TAU) / 8
    b.add(section, 0xf8ffff, 0, 0, 0.26, 1, 1, 1, 0, 0, a + 0.2)
    b.add(ball, 0x00dfe6, 3.42 * Math.cos(a), 3.42 * Math.sin(a), 0.25, 0.26, 0.21, 0.22, 0, 0, a, 0.79)
  }
  for (const sign of [-1, 1]) {
    for (let i = 0; i < 2; i++) {
      b.add(box, 0xd1ffff, sign * 0.33, -2.57 + i * 0.53, 0.34, 0.84, 0.23, 0.11, 0, 0, -sign * 0.54, 0.92)
    }
  }
  return b.finish()
}

type FxKind = 'glow' | 'star' | 'line' | 'dot'
const modes = { glow: 0, star: 1, line: 2, dot: 3 }

/** Screen-facing flashes and pickup trails, all drawn with a single material.
 *  Vertices carry a local offset, so a streak can also join two world points. */
export function makeEffects() {
  const limit = 640
  const geometry = new BufferGeometry()
  const position = new Float32BufferAttribute(new Float32Array(limit * 12), 3).setUsage(DynamicDrawUsage)
  const local = new Float32BufferAttribute(new Float32Array(limit * 8), 2).setUsage(DynamicDrawUsage)
  const uv = new Float32BufferAttribute(new Float32Array(limit * 12), 3).setUsage(DynamicDrawUsage)
  const ink = new Float32BufferAttribute(new Float32Array(limit * 16), 4).setUsage(DynamicDrawUsage)
  geometry.setAttribute('position', position)
  geometry.setAttribute('offsetXY', local)
  geometry.setAttribute('info', uv)
  geometry.setAttribute('ink', ink)
  const indices = []
  for (let i = 0; i < limit; i++) indices.push(4 * i, 4 * i + 1, 4 * i + 2, 4 * i, 4 * i + 2, 4 * i + 3)
  geometry.setIndex(indices)
  const material = new ShaderMaterial({
    transparent: true,
    depthWrite: false,
    side: DoubleSide,
    vertexShader: `
      attribute vec2 offsetXY;
      attribute vec3 info;
      attribute vec4 ink;
      varying vec3 vInfo;
      varying vec4 vInk;
      void main() {
        vec4 mv = modelViewMatrix * vec4(position, 1.);
        mv.xy += offsetXY;
        gl_Position = projectionMatrix * mv;
        vInfo = info;
        vInk = ink;
      }
    `,
    fragmentShader: `
      varying vec3 vInfo;
      varying vec4 vInk;
      void main() {
        vec2 v = abs(vInfo.xy);
        float alpha;
        if (vInfo.z < .5) {
          alpha = pow(max(0., 1. - length(v)), 2.);
        } else if (vInfo.z < 1.5) {
          alpha = 1. - smoothstep(.7, 1., sqrt(v.x) + sqrt(v.y));
        } else if (vInfo.z < 2.5) {
          alpha = 1. - smoothstep(.12, 1., v.x);
        } else {
          alpha = 1. - smoothstep(.45, .97, length(v));
        }
        gl_FragColor = vec4(vInk.rgb, vInk.a * alpha);
      }
    `,
  })
  material.forceSinglePass = true
  const mesh = new Mesh(geometry, material)
  mesh.frustumCulled = false
  let count = 0

  function sprite(
    kind: FxKind,
    x: number,
    y: number,
    z: number,
    radius: number,
    color: number,
    alpha: number,
  ) {
    if (count >= limit) return
    const base = count++ * 4
    for (let i = 0; i < 4; i++) {
      const u = i === 1 || i === 2 ? 1 : -1
      const v = i > 1 ? 1 : -1
      position.setXYZ(base + i, x, y, z)
      local.setXY(base + i, u * radius, v * radius)
      uv.setXYZ(base + i, u, v, modes[kind])
      ink.setXYZW(base + i, (color >> 16) / 255, ((color >> 8) & 255) / 255, (color & 255) / 255, alpha)
    }
  }

  function line(a: Vector3, b: Vector3, w1: number, w2: number, color: number, alpha: number, tilt = 0) {
    if (count >= limit) return
    const base = count++ * 4
    for (let i = 0; i < 4; i++) {
      const u = i === 1 || i === 2 ? 1 : -1
      const point = i > 1 ? b : a
      const width = (i > 1 ? w2 : w1) * u
      position.setXYZ(base + i, point.x, point.y, point.z)
      local.setXY(base + i, Math.cos(tilt) * width, Math.sin(tilt) * width)
      uv.setXYZ(base + i, u, i > 1 ? 1 : -1, modes.line)
      ink.setXYZW(
        base + i,
        (color >> 16) / 255,
        ((color >> 8) & 255) / 255,
        (color & 255) / 255,
        i > 1 ? 0 : alpha,
      )
    }
  }

  function update() {
    geometry.setDrawRange(0, count * 6)
    for (const attr of [position, uv, local, ink]) {
      attr.clearUpdateRanges()
      attr.addUpdateRange(0, count * 4 * attr.itemSize)
      attr.needsUpdate = true
    }
    count = 0
  }
  return { mesh, sprite, line, update }
}
