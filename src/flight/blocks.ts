import { fixed } from '../blueprint'

/** Editor columns run from port to starboard, viewed from the tail. The
 *  fixed cells are sockets for the cockpit assembly and twin boosters. */
export function wingBlocks(layout: string, coat: number) {
  const colors = [0, coat, 0xeff7ff, 0x00e4ff, 0xffc20a]
  const parts: { column: number; row: number; color: number; luminous: boolean }[] = []
  for (let i = 0; i < layout.length; i++) {
    const code = +layout[i]
    if (code && !fixed(i))
      parts.push({ column: (i % 7) - 3, row: Math.floor(i / 7), color: colors[code], luminous: code === 3 })
  }
  return parts
}
