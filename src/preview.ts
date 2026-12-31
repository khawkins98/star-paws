import { PerspectiveCamera, Scene } from 'three'
import { reusableRenderer } from './flight/renderer'
import { makeShip } from './flight/ship'

const getRenderer = reusableRenderer(true)

export function preview(host: HTMLElement, paint: number, reduced: boolean) {
  const scene = new Scene(),
    camera = new PerspectiveCamera(38, 1, 0.1, 20)
  const renderer = getRenderer()
  const canvas = renderer.domElement
  canvas.style.width = canvas.style.height = '100%'
  host.append(canvas)
  camera.position.set(0, 2.1, 4.6)
  camera.lookAt(0, 0, 0)
  let ship = makeShip(paint)
  scene.add(ship)
  let angle = 2.4,
    frame = 0,
    last = 0,
    drag: number | undefined
  const resize = new ResizeObserver(() => {
    const { clientWidth: w, clientHeight: h } = host
    if (!w || !h) return
    const ratio = Math.min(window.devicePixelRatio, 2, Math.sqrt(1_000_000 / (w * h)))
    renderer.setSize(Math.round(w * ratio), Math.round(h * ratio), false)
    camera.aspect = w / h
    camera.zoom = Math.min(1.35, camera.aspect * 0.79)
    camera.updateProjectionMatrix()
    schedule()
  })
  resize.observe(host)
  canvas.addEventListener('webglcontextrestored', schedule)
  canvas.onpointerdown = (e) => {
    drag = e.clientX
    canvas.setPointerCapture(e.pointerId)
  }
  canvas.onpointermove = (e) => {
    if (drag !== undefined) {
      angle += (e.clientX - drag) * 0.011
      drag = e.clientX
      schedule()
    }
  }
  canvas.onlostpointercapture = () => {
    drag = undefined
    schedule()
  }
  function schedule() {
    if (!frame) frame = requestAnimationFrame(draw)
  }
  function draw(t: number) {
    frame = 0
    if (!reduced && drag === undefined) {
      schedule()
      angle += Math.min(50, t - last) * 0.00031
      ship.position.y = Math.sin(t * 0.0024) * 0.06
    }
    last = t
    ship.rotation.y = angle
    renderer.render(scene, camera)
  }
  function remove() {
    scene.remove(ship)
    ship.geometry.dispose()
    ship.material.dispose()
  }
  return {
    paint: (i: number) => {
      remove()
      ship = makeShip(i)
      scene.add(ship)
      schedule()
    },
    dispose: () => {
      cancelAnimationFrame(frame)
      resize.disconnect()
      canvas.removeEventListener('webglcontextrestored', schedule)
      remove()
      canvas.onpointerdown = canvas.onpointermove = canvas.onlostpointercapture = null
      renderer.renderLists.dispose()
      canvas.remove()
    },
  }
}
