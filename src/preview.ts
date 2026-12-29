import { PerspectiveCamera, Scene, WebGLRenderer } from 'three'
import { makeShip } from './flight/ship'
export function preview(host: HTMLElement, paint: number, reduced: boolean) {
  const scene = new Scene(),
    camera = new PerspectiveCamera(38, 1, 0.1, 20)
  const renderer = new WebGLRenderer({ alpha: true, antialias: true })
  const canvas = renderer.domElement
  renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2))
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
    renderer.setSize(w, h)
    camera.aspect = w / h
    camera.zoom = Math.min(1.35, camera.aspect * 0.79)
    camera.updateProjectionMatrix()
  })
  resize.observe(host)
  canvas.onpointerdown = (e) => {
    drag = e.clientX
    canvas.setPointerCapture(e.pointerId)
  }
  canvas.onpointermove = (e) => {
    if (drag !== undefined) {
      angle += (e.clientX - drag) * 0.011
      drag = e.clientX
    }
  }
  canvas.onlostpointercapture = () => {
    drag = undefined
  }
  function draw(t: number) {
    frame = requestAnimationFrame(draw)
    if (!reduced && drag === undefined) {
      angle += Math.min(50, t - last) * 0.00031
      ship.position.y = Math.sin(t * 0.0024) * 0.06
    }
    last = t
    ship.rotation.y = angle
    renderer.render(scene, camera)
  }
  draw(0)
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
    },
    dispose: () => {
      cancelAnimationFrame(frame)
      resize.disconnect()
      remove()
      renderer.dispose()
      renderer.forceContextLoss()
    },
  }
}
