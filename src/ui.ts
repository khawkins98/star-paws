import { asset } from './asset'
import {
  createElement,
  ArrowLeft,
  FlipHorizontal,
  ArrowRight,
  Check,
  ChevronRight,
  Pencil,
  Highlighter,
  House,
  Lightbulb,
  LockKeyhole,
  Map,
  Minus,
  Music2,
  Paintbrush,
  Pause,
  PawPrint,
  Play,
  Plus,
  Rocket,
  RotateCcw,
  Settings,
  Sparkles,
  Volume2,
  VolumeX,
  X,
  Zap,
  AudioLines,
  Hand,
  Award,
  Wrench,
  Magnet,
  Orbit,
  Wind,
  Gamepad2,
} from 'lucide'
import { state } from './save'
const icons = {
  ArrowLeft,
  FlipHorizontal,
  ArrowRight,
  Check,
  ChevronRight,
  Pencil,
  Highlighter,
  House,
  Lightbulb,
  LockKeyhole,
  Map,
  Minus,
  Music2,
  Paintbrush,
  Pause,
  PawPrint,
  Play,
  Plus,
  Rocket,
  RotateCcw,
  Settings,
  Sparkles,
  Volume2,
  VolumeX,
  X,
  Zap,
  AudioLines,
  Hand,
  Award,
  Wrench,
  Magnet,
  Orbit,
  Wind,
  Gamepad2,
}
export type Icon = keyof typeof icons
const markup: Partial<Record<Icon, string>> = {}
export const icon = (name: Icon) =>
  (markup[name] ??= createElement(icons[name], { 'aria-hidden': 'true', 'stroke-width': 2.65 }).outerHTML)
export const img = (name: string, cls = name, alt = '') =>
  `<img draggable="false" class="${cls}" src="${asset('/art/' + name + '.webp')}" alt="${alt}">`
export const btn = (id: string, label: string, cls = 'blue') =>
  `<button id="${id}" class="${cls}">${label}</button>`
export const round = (id: string, name: Icon, label: string) =>
  `<button class="round" title="${label}" aria-label="${label}" id="${id}">${icon(name)}</button>`
export const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T
export const on = (id: string, action: () => void) => {
  $(id).onclick = () => action()
}
export const game = $('game')
export const panel = $<HTMLDialogElement>('panel')
export const counter = (amount: number) =>
  `<span class="counter">${img('spark', 'spark', 'Sparks')}<span id="amount">${amount}</span></span>`
export const replayBtn = () => round('replay', 'AudioLines', 'Hear again')
export function sky() {
  return (
    '<div class="sky" aria-hidden="true">' +
    Array.from(
      { length: 44 },
      () =>
        `<i style="left:${Math.random() * 100}%;top:${Math.random() * 100}%;animation-delay:${-Math.random() * 5}s"></i>`,
    ).join('') +
    '<b></b><b></b></div>'
  )
}
export function burst(x = innerWidth * 0.5, y = innerHeight * 0.45, amount = 48) {
  if (state.reduced) return
  const effects = $('effects')
  for (let i = 0; i < amount; i++) {
    const bit = document.createElement('i')
    const angle = Math.random() * 2 * Math.PI
    const dist = (0.08 + Math.random() * 0.32) * Math.min(innerWidth, innerHeight) * (amount < 15 ? 0.36 : 1)
    bit.style.cssText = `left:${x}px;top:${y}px;background:${['#ffb400', '#ffed57', '#51fffb', '#fff', '#ff8b38'][i % 5]}`
    effects.append(bit)
    const dx = Math.cos(angle) * dist,
      dy = Math.sin(angle) * dist
    bit.animate(
      [
        { transform: 'scale(0)' },
        { transform: `translate(${dx * 0.7}px,${dy * 0.7}px) rotate(72deg)`, opacity: 1, offset: 0.35 },
        { transform: `translate(${dx}px,${dy + dist * 0.56}px) rotate(213deg) scale(0)`, opacity: 0 },
      ],
      { duration: 540 + Math.random() * 800, easing: 'ease-out' },
    ).onfinish = () => bit.remove()
  }
}
