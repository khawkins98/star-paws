# Playing a question in a browser game

The ZIP includes [a working spelling practice page](example.html) with no dependencies. Extract it, open a terminal in the folder containing `bank.json` and run the following command.

```sh
python3 -m http.server 8000 --bind 127.0.0.1
```

Open [the example](http://127.0.0.1:8000/example.html) in a browser. The server works offline. Opening the HTML file directly can prevent module and JSON loading. If you're working in the source repository, run `npm run game:data` first and serve `releases/questions`.

Select **Read to me**, then **Stop**. Try a different spelling and listen to the hint. A miss keeps the same choices in the same positions. After solving, the explanation plays and **Read it back** speaks the filled sentence. **Another question** stops the previous line and draws a different example. No scores or personal data are saved.

## Using the player in your own game

Keep the extracted files together in a `questions/` folder beside your page. The audio player resolves MP3 paths from its own module by default.

```js
import { draw, present, accepts } from './questions/practice.mjs'
import { createReader } from './questions/playback.mjs'

const bank = await (await fetch('./questions/bank.json')).json()
const reader = createReader(bank)
const [q] = draw(bank, { topic: 'spelling', kind: 'choice', count: 1 })
const card = present(q)

// Connect these functions to your buttons after rendering the card.
const listen = () => reader.play(q, 'read')
const stop = () => reader.stop()
const giveFeedback = option => reader.play(q, accepts(q, option) ? 'why' : 'hint')
const readBack = () => reader.play(q, 'completed') // Offer only after solving.
```

Create one reader for the game. Each `reader.play(q, role)` call stops the previous playlist immediately. The returned promise resolves to `ended`, `stopped`, `blocked`, `error` or `unavailable`. Only `ended` means every clip finished. An absent optional role gives `unavailable`. A broken file or reference gives `error`. Call `reader.stop()` when switching cards, muting voices or leaving the screen. Keep the written question available throughout. Replaying a prompt should preserve independent credit.

Use the [role table](README.md#playing-the-recordings) to decide when to offer each recording. Keep the original question with the host for marking and playing audio. Pass only `present(q)` to the puzzle renderer. Load the bank before enabling the buttons so the click can start playback immediately.

If a bundler moves the module, set `createReader(bank, { base: new URL('./questions/', document.baseURI) })`. The trailing slash matters. Use a separate directory per `bank.contentVersion` if you cache multiple editions. For tests, `createAudio` can supply a fresh object with `src`, `onended`, `onerror`, `play()` and `pause()`.
