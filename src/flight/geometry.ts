import {
  BoxGeometry,
  BufferAttribute,
  BufferGeometry,
  CylinderGeometry,
  DodecahedronGeometry,
  Euler,
  Matrix3,
  Matrix4,
  Quaternion,
  ShaderMaterial,
  SphereGeometry,
  Vector3,
  Vector4,
} from 'three'

export const TAU = Math.PI * 2
export const clamp = (x: number, min: number, max: number) => Math.min(max, Math.max(min, x))

/** Reproducible courses, even on a replay. */
export function randomSequence(seed: number) {
  return () => {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0
    return seed / 4294967296
  }
}

// CPU templates. Only batched geometry is uploaded to the GPU.
export const box = new BoxGeometry()
export const ball = new SphereGeometry(1, 10, 7)
export const pebble = new DodecahedronGeometry(1)
export const post = new CylinderGeometry(1, 1, 1, 9)
export const tip = new CylinderGeometry(0, 1, 1, 7)

const matrix = new Matrix4()
const normalMatrix = new Matrix3()
const rotation = new Euler()
const q = new Quaternion()
const p = new Vector3()
const scale = new Vector3()

/** One indexed draw per object, including its ornaments and emissive parts.
 *  Art colours are entered in sRGB and kept in that space in our toon shader. */
export class Batch {
  private positions: number[] = []
  private normals: number[] = []
  private colors: number[] = []
  private indices: number[] = []

  add(
    shape: BufferGeometry,
    ink: number | ((v: number) => number),
    x: number,
    y: number,
    z: number,
    width = 1,
    height = width,
    depth = width,
    rx = 0,
    ry = 0,
    rz = 0,
    emission = 0,
  ) {
    const { position, normal } = shape.attributes
    q.setFromEuler(rotation.set(rx, ry, rz))
    matrix.compose(p.set(x, y, z), q, scale.set(width, height, depth))
    normalMatrix.getNormalMatrix(matrix)
    const start = this.positions.length / 3
    for (let i = 0; i < position.count; i++) {
      p.fromBufferAttribute(position, i).applyMatrix4(matrix)
      this.positions.push(p.x, p.y, p.z)
      p.fromBufferAttribute(normal, i).applyNormalMatrix(normalMatrix)
      this.normals.push(p.x * 127, p.y * 127, p.z * 127)
      const color = typeof ink === 'number' ? ink : ink(shape.attributes.uv.getY(i))
      this.colors.push(color >> 16, (color >> 8) & 255, color & 255, emission * 255)
    }
    const idx = shape.index
    if (idx) {
      for (let i = 0; i < idx.count; i++) this.indices.push(idx.getX(i) + start)
    } else {
      for (let i = 0; i < position.count; i++) this.indices.push(start + i)
    }
  }

  finish() {
    const geo = new BufferGeometry()
    geo.setIndex(this.indices)
    geo.setAttribute('position', new BufferAttribute(new Float32Array(this.positions), 3))
    geo.setAttribute('normal', new BufferAttribute(new Int8Array(this.normals), 3, true))
    geo.setAttribute('paint', new BufferAttribute(new Uint8Array(this.colors), 4, true))
    return geo
  }
}

export function paintShader(world: number, fogScale = 1, adventure = 0) {
  return new ShaderMaterial({
    uniforms: {
      fogScale: { value: fogScale },
      haze: {
        value:
          adventure === 1
            ? [
                new Vector4(0.49, 0.57, 0.97, 0.15),
                new Vector4(0.71, 0.32, 0.72, 0.15),
                new Vector4(0.41, 0.21, 0.76, 0.32),
              ][world]
            : adventure === 2
              ? [
                  new Vector4(0.14, 0.37, 0.66, 0.86),
                  new Vector4(0.22, 0.15, 0.65, 0.9),
                  new Vector4(0.23, 0.36, 0.78, 0.85),
                ][world]
              : [
                  new Vector4(0.61, 0.86, 1.0, 0),
                  new Vector4(1, 0.6, 0.54, 0.35),
                  new Vector4(0.24, 0.45, 0.87, 0.8),
                ][world],
      },
    },
    vertexShader: `
      attribute vec4 paint;
      uniform vec4 haze;
      uniform float fogScale;
      varying vec3 vColor;

      void main() {
        vec4 mv = modelViewMatrix * vec4(position, 1.);
        gl_Position = projectionMatrix * mv;
        vec3 n = normalize(normalMatrix * normal);
        vec3 eye = normalize(-mv.xyz);
        vec3 key = normalize(vec3(0.68, 0.9, 0.18));
        float diffuse = dot(n, key);
        float sky = clamp(n.y * .5 + .5, 0., 1.);
        float rim = 1. - max(0., dot(n, eye));
        float gloss = pow(max(0., dot(normalize(key + eye), n)), 30.);
        vec3 ambient = mix(vec3(.27, .28, .53), vec3(.68, .80, 1.08), sky);
        vec3 warm = mix(vec3(1., .86, .57), vec3(.46, .74, 1.), haze.w);
        vec3 light = ambient + warm * smoothstep(-.18, .66, diffuse) * .59;
        vec3 lit = paint.rgb * light + warm * gloss * .18
                 + vec3(.13, .15, .31) * rim * rim;
        lit = (lit - .42) * 1.09 + .42;
        vec3 color = mix(lit, paint.rgb, paint.a);
        float fog = smoothstep(4., 150., length(mv.xyz) * fogScale);
        vColor = mix(color, haze.rgb, pow(fog, .74));
      }
    `,
    fragmentShader: `
      varying vec3 vColor;
      void main() { gl_FragColor = vec4(vColor, 1.); }
    `,
  })
}
