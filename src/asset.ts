// The portable build supplies local object URLs, the dev server uses static paths.
declare global {
  interface Window {
    starPawsAssets?: Record<string, string>
  }
}
export function asset(path: string) {
  return window.starPawsAssets?.[path] ?? path
}
