// Build everything from the same fresh questions. A missing recording should
// leave both the last playable atlas and the portable package intact.
import { copyFileSync, mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { letters, stepKeys } from './narration/segments.mjs'
import { exportAudio } from './narration/library.mjs'
import { editions } from './editions.mjs'
import { publish } from './publish.mjs'

const { atlas, bank } = editions()
publish('.', (stage) => {
  const folder = join(stage, 'questions')
  mkdirSync(folder)
  exportAudio(bank, folder)
  writeFileSync(join(folder, 'bank.json'), JSON.stringify(bank, null, 2) + '\n')
  for (const name of ['practice.mjs', 'playback.mjs', 'example.html', 'README.md', 'PLAYBACK.md']) {
    copyFileSync('question-bank/' + name, join(folder, name))
  }
  const outputs = [['questions', 'releases/questions']]
  for (const [file, value] of Object.entries({ mail: letters, steps: stepKeys, atlas })) {
    const name = file + '.json'
    writeFileSync(join(stage, name), JSON.stringify(value) + '\n')
    outputs.push([name, 'godot/data/' + name])
  }
  return outputs
})
console.log('Portable bank content version', bank.contentVersion)
