// Bundle scalable Lucide art at build time. Godot can import the project without npm.
import * as glyphs from 'lucide'
import { mkdir, writeFile } from 'node:fs/promises'
const names =
  `Rocket Play PawPrint House Settings Cog Volume2 VolumeX Music2 AudioLines X Sparkles Star Lightbulb Check
Pencil Highlighter RotateCcw Trash2 ArrowRight ArrowLeft Pause CirclePause ChevronLeft ChevronRight BookOpen
GraduationCap ArrowUp ArrowDown Orbit Gamepad2 Map MapPin Compass Telescope Navigation Globe
StarHalf Puzzle Asterisk Plus Minus Equal Divide Calculator NotebookPen Flag School Shapes Triangle Ruler
Clock3 Clock4 Watch Bookmark Eye Search MessageCircle Library BookOpenText ShieldCheck CircleHelp Waves
Magnet Wind Tornado Radio Trophy Crown Medal Award BadgeCheck Feather Sun Moon Snowflake Zap Bolt Lamp
Paintbrush Palette Wrench Hammer Blocks Box Unlock LockKeyhole RefreshCw Repeat Shuffle ListRestart
FlipHorizontal Maximize Minimize Laptop Mouse Keyboard MousePointer2 Move MoveUp Footprints Hand ArrowUpFromDot
Heart UserRound Bell ChevronDown ChevronUp PencilLine Eraser ToyBrick Flower2 Gem Sparkle WandSparkles
CheckCheck Volume1 AudioWaveform Target Crosshair Leaf BookMarked Bird TimerOff Clock Settings2 KeyRound
Cloud Stars Sunrise CirclePlay Info CircleCheck SquarePen ClipboardList BookText Route Flame Milestone
Bot Navigation2 ArrowBigUp ArrowBigDown ArrowBigLeft ArrowBigRight PlusCircle Store SunMedium MessageSquareText
Download Upload LifeBuoy IceCream2 Ticket Satellite BatteryCharging Component ScrollText Landmark Languages`.split(
    /\s+/,
  )
await mkdir('godot/assets/icons', { recursive: true })
for (const name of new Set(names)) {
  const icon = glyphs[name]
  if (!icon) {
    console.error(name)
    continue
  }
  const lines = icon.map(
    ([tag, params]) =>
      '<' +
      tag +
      ' ' +
      Object.entries(params)
        .map(([k, v]) => k + '="' + v + '"')
        .join(' ') +
      '/>',
  )
  const fill = [
    'Pause',
    'Play',
    'PawPrint',
    'Star',
    'Heart',
    'Sparkle',
    'ArrowBigUp',
    'ArrowBigDown',
    'ArrowBigRight',
    'ArrowBigLeft',
  ].includes(name)
  const svg =
    '<svg width="96" height="96" viewBox="0 0 24 24" fill="' +
    (fill ? '#ffffff' : 'none') +
    '" stroke="#ffffff" stroke-width="2.45" stroke-linecap="round" stroke-linejoin="round" xmlns="http://www.w3.org/2000/svg">' +
    lines.join('') +
    '</svg>\n'
  await writeFile('godot/assets/icons/' + name + '.svg', svg)
}
