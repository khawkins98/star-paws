# Original Star Paws browser edition

![Star Rescue, Moon Market and The Ghost Signal](screens/adventures.jpg)

Pilot Lucian, Pip the fox and Bit the robot have three jobs. Bring the baby stars home, get a festival ready and find the caller behind a mysterious radio signal. There are no lives to lose, timed questions or minimum flight scores.

## Open the game

If you have `Star-Paws.html`, open it in a modern desktop browser. The file includes the game, artwork, fonts, sound and music. It works offline. This edition has three adventures and its own save. For all six adventures and recorded question readings, use [the Godot edition](../README.md#play-the-godot-edition).

To make the file from a Git checkout, use Node.js 24.2 or newer and npm. From the repository root, run

```sh
npm ci
npm run portable
```

Open `dist/Star-Paws.html`. This is the only file you need to copy to another computer.

## Choose an adventure

**Play** opens all three adventures from the start. Choose **Missions** to switch on a later visit. **Continue** picks up the last adventure. Try **Hangar → Build a ship** first if Lucian would like to make something before he reads a question.

| Adventure | Story jobs | What Lucian does |
| --- | ---: | --- |
| [Star Rescue](brief.md) | 9 | Count cells in equal groups, power the ship and work backwards to build the right number of pods. |
| [Moon Market](maths.md) | 27 | Sort three-digit cargo labels, combine shipments, serve equal shares, work with fractions, read clocks, measure lengths and make change in pence. Later orders need two steps. |
| [The Ghost Signal](english.md) | 27 | Find evidence, infer word meanings, choose spellings, repair sentences with word tiles and reunite a family. |

**Quick play** goes straight to a puzzle. Choose a chapter for a mix or **Pick a skill** for focused practice. Choose **Another** for a new example of that skill. The market changes quantities and details on replay. The mystery alternates two sets of clues. **Power lab** mixes ship repairs. Quick play keeps story checkpoints intact.

## Controls

- Fly by dragging or pointing, or use the arrow keys or WASD. Sparks unlock paint and blue rings give a boost. The ship helps steer. On later flights, tap **Magnet** or press Space to pull in nearby sparks.
- Use **Pause** or Escape to stop. **Skip flight** moves straight to the next story job. Settings let you reduce motion or adjust music, voices and effects separately.
- Tap pods to count or build. **Draw** opens a scratchpad. **Mark clues** lets you highlight words. Hints and retries keep all rewards. For a scrambled message, tap the tiles in order, undo a piece or check the whole sentence.
- In the Hangar, pick a paint and drag the 3D ship to turn it. **Build a ship** lets you place blocks in mirrored pairs or one at a time. **Wing puzzle** offers three reflection patterns. **Use ship** equips the design for flight. **Original ship** restores the classic ship and keeps the free-build draft.
- Tap **Lucian** to see badges. In **Settings → Grown-ups**, the flight log shows story answer keys, recent help and retries. Ask “How did you work it out?” A first pick can be a guess.

## Saving and sound

This is a single local profile with UK spelling and money. There are no accounts, trackers or network calls during play. The browser stores checkpoints, rewards, settings, story records and ship designs locally. Return in the same browser and at the same file location. Copying the file, clearing site data or changing browsers can give a fresh save. If storage is disabled, leave the tab open. In-progress flights and unfinished puzzles restart when reopened. Scratch marks are temporary.

There are [26 spoken cues](voice.md) and [two original instrumental loops](music.md). Six Moon Market story beats use on-screen messages. Individual questions are written and can be read together.

## Develop and verify

The browser game uses Vite, TypeScript, Three.js and a Canvas fallback. After installing dependencies with `npm ci`, run `npm run dev` for local development. To test and build the game, run

```sh
npm test
npm run build
npx playwright install chromium
npm run test:browser
```

The build produces a web version in `dist/` for `npm run preview` and the double-clickable `dist/Star-Paws.html`. The generated directory is ignored by Git. The browser tests target the portable build. Set `WEBGL=1` for Chromium software WebGL in the flight tests, or set `SHOTS` to an existing folder to capture screens. On a minimal Linux system, Chromium may also need its system libraries.

The [journey report](playtests.md) records simulated play and technical checks. The [art ledger](../src/data/artPrompts.ts) describes original image production. The [third-party notices](../public/THIRD_PARTY_NOTICES.txt) cover Three.js, Lucide, Lilita One and Nunito.
