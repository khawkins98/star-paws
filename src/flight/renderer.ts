import { WebGLRenderer } from 'three'

// Flights and the transparent, antialiased hangar have different context attributes.
// Reuse each canvas across visits. Each scene still owns and disposes its resources.
export function reusableRenderer(preview = false) {
  let cached: WebGLRenderer | undefined
  return () => {
    if (cached?.getContext().isContextLost()) {
      cached.dispose()
      cached = undefined
    }
    return (cached ??= new WebGLRenderer(
      preview ? { alpha: true, antialias: true } : { powerPreference: 'high-performance' },
    ))
  }
}
