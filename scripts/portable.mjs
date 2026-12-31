// Bundle local art, sounds, fonts and the WebGL renderer in a double-clickable file.
// Each resource is stored once and decoded to a blob URL on first use.
import { build } from 'vite'
import { readFile, readdir, writeFile, mkdir } from 'node:fs/promises'
import { extname } from 'node:path'

const { output } = await build({
  build: { write: false, cssCodeSplit: false, rolldownOptions: { output: { codeSplitting: false } } },
})
const sources = {}
const mime = { '.webp': 'image/webp', '.mp3': 'audio/mpeg', '.woff2': 'font/woff2' }
function include(file, data) {
  const type = mime[extname(file)]
  if (!type) throw Error('Unknown file ' + file)
  sources['/' + file] = [type, Buffer.from(data).toString('base64')]
}
for (const file of await readdir('public', { recursive: true })) {
  if (file === 'THIRD_PARTY_NOTICES.txt') continue
  if (extname(file)) include(file.replaceAll('\\', '/'), await readFile('public/' + file))
}
let css = '',
  js = ''
for (const entry of output) {
  if (entry.type === 'chunk') js += entry.code
  else if (entry.fileName.endsWith('.css')) css += entry.source
  else if (!entry.fileName.endsWith('.html')) include(entry.fileName, entry.source)
}
const notices = await readFile('public/THIRD_PARTY_NOTICES.txt', 'utf8')
const html = (await readFile('index.html', 'utf8')).replace(/<link[^>]+>/g, '').replace(
  /<script[^>]+><\/script>/,
  () => `<script>
window.starPawsAssets={}
function decode(b64){
 if(Uint8Array.fromBase64) return Uint8Array.fromBase64(b64)
 const bytes=atob(b64)
 const data=new Uint8Array(bytes.length)
 for(let i=0;i<bytes.length;i++) data[i]=bytes.charCodeAt(i)
 return data
}
for(const [file,[type,b64]] of Object.entries(${JSON.stringify(sources)})){
 Object.defineProperty(window.starPawsAssets,file,{
  configurable:true,enumerable:true,
  get(){
   const value=URL.createObjectURL(new Blob([decode(b64)],{type}))
   Object.defineProperty(this,file,{value})
   return value
  }
 })
}
const style=document.createElement('style')
style.textContent=${JSON.stringify(css)}.replace(/\\/(?:art|assets)\\/[\\w.-]+/g,p=>window.starPawsAssets[p]??p)
document.head.append(style)
</script>
<script type="module">${js.replace(/<\/script/gi, '<\\/script')}</script>`,
)
await mkdir('dist', { recursive: true })
await writeFile(
  'dist/Star-Paws.html',
  html.replace('</body>', () => '<!--\n' + notices.replaceAll('-->', '-- >') + '-->\n</body>'),
)
console.log('Portable game saved to dist/Star-Paws.html')
