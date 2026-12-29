import { CylinderGeometry, ExtrudeGeometry, Mesh, Shape, ShapeGeometry } from 'three'
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js'
import { Batch, ball, box, paintShader } from './geometry'
import { wingBlocks } from './blocks'

const navy = 0x142455,
  steel = 0x526793,
  pearl = 0xeaf4ff,
  ice = 0x72ffff
const block = new RoundedBoxGeometry(1, 1, 1, 1, 0.111)
const octagon = new CylinderGeometry(1, 1, 1, 8, 1, false, Math.PI / 8)
const stud = new CylinderGeometry(0.112, 0.119, 0.052, 12)
const rim = new CylinderGeometry(0.101, 0.112, 0.014, 12)
const axis = Math.PI / 2
const sparklePath = new Shape()
sparklePath.moveTo(0, 0.098)
for (const [x, y] of [
  [0.027, 0.03],
  [0.096, 0],
  [0.027, -0.03],
  [0, -0.098],
  [-0.027, -0.03],
  [-0.096, 0],
  [-0.027, 0.03],
])
  sparklePath.lineTo(x, y)
sparklePath.closePath()
const sparkle = new ShapeGeometry(sparklePath)

/** Extrude the silhouette of a part across the centreline. Using the
 *  height as the vertical UV keeps the gradient continuous over bevels. */
function panel(points: [number, number][], width: number, bevel = 0.018) {
  const path = new Shape()
  points.forEach(([z, y], i) => (i ? path.lineTo(-z, y) : path.moveTo(-z, y)))
  path.closePath()
  const geo = new ExtrudeGeometry(path, {
    depth: width - 2 * bevel,
    bevelSize: bevel,
    bevelThickness: bevel,
    bevelSegments: 2,
  })
  geo.translate(0, 0, -width / 2 + bevel)
  geo.computeBoundingBox()
  const { min, max } = geo.boundingBox!
  const { position, uv } = geo.attributes
  for (let i = 0; i < position.count; i++) uv.setY(i, (position.getY(i) - min.y) / (max.y - min.y))
  return geo
}

const keel = panel(
  [
    [-1.42, 0.01],
    [-1.23, -0.17],
    [0.57, -0.2],
    [0.79, -0.08],
    [0.79, 0.15],
    [-1.27, 0.15],
  ],
  0.39,
)
const bonnet = panel(
  [
    [-1.4, 0.035],
    [-1.29, 0.17],
    [-0.7, 0.32],
    [0.36, 0.3],
    [0.75, 0.19],
    [0.75, 0.09],
    [-1.28, 0.067],
  ],
  0.383,
)
const frame = panel(
  [
    [-1.05, 0.212],
    [-0.58, 0.6],
    [-0.071, 0.61],
    [0.304, 0.249],
  ],
  0.511,
  0.044,
)
const windshield = panel(
  [
    [-1.047, 0.255],
    [-0.593, 0.642],
    [-0.068, 0.659],
    [0.295, 0.288],
  ],
  0.467,
  0.032,
)
const sideGlass = panel(
  [
    [-0.873, 0.292],
    [-0.56, 0.551],
    [-0.118, 0.553],
    [0.114, 0.306],
  ],
  0.532,
  0.008,
)
const fin = panel(
  [
    [0.062, 0.269],
    [0.594, 0.624],
    [0.754, 0.608],
    [0.682, 0.21],
  ],
  0.106,
  0.02,
)
const finCap = panel(
  [
    [0.444, 0.523],
    [0.601, 0.628],
    [0.751, 0.61],
    [0.724, 0.49],
  ],
  0.117,
  0.012,
)

function glass(y: number) {
  const colors = [0x0b2053, 0x0e3c85, 0x009de8, 0x53e8ff]
  const t = Math.max(0, Math.min(3, y * 3))
  const i = Math.min(2, Math.floor(t))
  const blend = (s: number) =>
    Math.round(((colors[i] >> s) & 255) * (1 - t + i) + ((colors[i + 1] >> s) & 255) * (t - i))
  return (blend(16) << 16) | (blend(8) << 8) | blend(0)
}

/** The thruster centres are the same world coordinates used by the
 *  flight effects. Even a completely bare layout can fly the same route. */
export function voxelShip(layout: string, coat: number, engineX: number, engineY: number, engineZ: number) {
  const b = new Batch()
  const pitch = engineX / 2
  const depth = 0.348
  const tail = engineZ - depth / 2
  // Each occupied cell has a distinct dark underside and a bevelled cap.
  // Bright blocks get a luminous core visible from above and from the rear.
  for (const { column, row, color, luminous } of wingBlocks(layout, coat)) {
    const x = column * pitch,
      z = tail + (row - 5) * depth
    const y = 0.015 * (5 - row) + 0.009 * (Math.abs(column) - 1)
    b.add(block, navy, x, y - 0.082, z, pitch - 0.006, 0.103, depth - 0.006)
    b.add(block, color, x, y + 0.015, z, pitch - 0.012, 0.16, depth - 0.012, 0, 0, 0, luminous ? 0.63 : 0)
    b.add(stud, color, x, y + 0.115, z, 1, 1, 1, 0, 0, 0, luminous ? 0.8 : 0.1)
    b.add(rim, luminous ? ice : color, x, y + 0.147, z, 1, 1, 1, 0, 0, 0, luminous ? 1 : 0)
    if (color === 0xffc20a) b.add(sparkle, 0xfffcdd, x, y + 0.155, z, 1, 1, 1, -axis, 0, 0, 1)
    if (luminous) {
      b.add(box, ice, x, y + 0.028, z + 0.17, 0.219, 0.056, 0.011, 0, 0, 0, 1)
      b.add(box, ice, x, y + 0.028, z - 0.17, 0.219, 0.056, 0.011, 0, 0, 0, 1)
    }
  }

  // White armour, tinted cockpit, spine fin and lights.
  b.add(keel, navy, 0, 0, 0, 1, 1, 1, 0, axis)
  b.add(bonnet, coat, 0, 0, 0, 1, 1, 1, 0, axis)
  b.add(frame, navy, 0, 0, 0, 1, 1, 1, 0, axis)
  b.add(windshield, glass, 0, 0, 0, 1, 1, 1, 0, axis, 0, 0.24)
  b.add(sideGlass, glass, 0, 0, 0, 1, 1, 1, 0, axis, 0, 0.33)
  b.add(fin, coat, 0, 0, 0, 1, 1, 1, 0, axis)
  b.add(finCap, pearl, 0, 0, 0, 1, 1, 1, 0, axis)
  b.add(block, ice, 0, 0.561, 0.753, 0.1, 0.047, 0.034, 0, 0, 0, 1)
  b.add(block, pearl, 0, 0.044, -1.34, 0.414, 0.18, 0.17)
  b.add(block, navy, 0, 0.056, -1.435, 0.302, 0.109, 0.04)
  for (const sign of [-1, 1]) {
    b.add(block, navy, 0.269 * sign, 0.421, -0.278, 0.011, 0.284, 0.037, 0.27)
    b.add(block, ice, 0.269 * sign, 0.489, -0.506, 0.009, 0.023, 0.139, 0, 0, 0, 0.83)
    b.add(box, ice, 0.079 * sign, 0.056, -1.456, 0.081, 0.049, 0.015, 0, 0, 0, 1)
    b.add(block, pearl, 0.18 * sign, 0.107, -0.561, 0.11, 0.14, 1.42, -0.036)
    b.add(block, ice, 0.235 * sign, 0.114, -0.71, 0.018, 0.037, 0.52, -0.036, 0, 0, 0.92)
    b.add(block, steel, 0.196 * sign, 0.106, 0.484, 0.063, 0.17, 0.415, 0.14)
  }
  // Sunlight on the windscreen, with a matching reflection facing the pilot.
  b.add(block, 0xcdffff, 0.096, 0.545, -0.768, 0.052, 0.016, 0.21, -0.706, 0, 0, 0.91)
  b.add(block, ice, 0.096, 0.431, -0.902, 0.053, 0.015, 0.05, -0.706, 0, 0, 0.86)
  b.add(block, 0xdfffff, -0.104, 0.562, 0.076, 0.057, 0.013, 0.172, 0.812, 0, 0, 0.96)
  b.add(block, navy, 0, 0.009, 0.787, 0.376, 0.28, 0.052)
  b.add(octagon, coat, 0, 0.005, 0.824, 0.169, 0.04, 0.169, axis)
  b.add(octagon, navy, 0, 0.005, 0.848, 0.134, 0.034, 0.134, axis)
  b.add(ball, pearl, 0, -0.031, 0.868, 0.061, 0.041, 0.013, 0, 0, 0, 1)
  for (const s of [-1, 1]) {
    b.add(ball, pearl, s * 0.032, 0.053, 0.868, 0.024, 0.034, 0.015, 0, 0, -s * 0.13, 1)
    b.add(ball, pearl, s * 0.083, 0.014, 0.868, 0.021, 0.029, 0.015, 0, 0, -s * 0.37, 1)
  }

  b.add(block, steel, 0, -0.078, tail, 2 * engineX, 0.125, 0.159)
  b.add(box, ice, 0, -0.072, tail + 0.081, 2 * engineX, 0.03, 0.008, 0, 0, 0, 1)
  for (const sign of [-1, 1]) {
    const x = sign * engineX
    b.add(block, pearl, x, engineY, tail, 0.393, 0.507, depth - 0.025)
    b.add(block, coat, x, engineY, tail, 0.398, 0.518, 0.135)
    b.add(block, navy, x, engineY + 0.232, tail, 0.21, 0.076, 0.22)
    for (let i = -1; i <= 1; i++) b.add(box, steel, x, engineY + 0.27, tail + i * 0.061, 0.148, 0.018, 0.03)
    b.add(octagon, steel, x, engineY, tail - 0.162, 0.181, 0.045, 0.181, axis)
    b.add(octagon, navy, x, engineY, tail - 0.191, 0.142, 0.019, 0.142, axis)
    b.add(octagon, ice, x, engineY, tail - 0.201, 0.084, 0.013, 0.084, axis, 0, 0, 0.9)
    b.add(octagon, navy, x, engineY, engineZ - 0.018, 0.211, 0.064, 0.211, axis)
    b.add(octagon, 0x13dfff, x, engineY, engineZ + 0.013, 0.163, 0.019, 0.163, axis, 0, 0, 0.95)
    b.add(octagon, 0xf3ffff, x, engineY, engineZ + 0.028, 0.123, 0.02, 0.123, axis, 0, 0, 1)
  }
  return new Mesh(b.finish(), paintShader(0))
}
