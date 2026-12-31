# Star Paws · The Lost Constellation

A comet sneezes and scatters three baby stars. Lucian builds a rescue ship, flies to their islands and solves maths and English puzzles with Pip the fox and Bit the robot.

Star Paws was made for a nine-year-old who loves building and exploring. All six adventures and the Clubhouse are open from the start. There are no lost lives, timed answers or minimum flight scores.

![Captain Lucian’s first flight](docs/screens/game/flight.jpg)

## Play the Godot edition

**[Play Star Paws in a desktop browser](https://khawkins98.github.io/star-paws/)** with WebGL 2. The first load includes about 300 MB of game files and recorded voices.

**From a Git checkout**, open Godot 4.8 standard, import [godot/project.godot](godot/project.godot) and press **F5**. The artwork, questions and recorded voices are included.

**Already have a build?** On Windows x64, copy the unsigned `StarPaws.exe` to a Windows folder and open it. On Linux x64, run `./StarPaws.x86_64` from its folder. To make a build or play in a desktop browser, see [running and exporting](#running-and-exporting).

### Try one puzzle

1. Choose **Quick play → Build with Pip → Sound-alikes**. Press **Sound it out**, then **Spell** beside each picture.
2. Listen for S E E and S E A. Which spelling belongs in “Can I ___ your wing?” Pick the picture, fill in the ending and choose **Read it back**.
3. Choose **Show puzzle** to try the question. Quick play keeps your place in the adventure.

For a spoken question, choose **Read to me**. To hear questions as they open, turn on **Settings → Automatic reading** with **Crew voices** enabled. Replaying a question doesn’t count as asking for help.

The [family guide](docs/playing.md) covers the stories, [controls](docs/playing.md#getting-around), levels and ways to help. In **Grown-ups → Find a mission**, selecting a result shows the answer. You can run a demo without changing progress.

Progress stays on the device. Each edition has its own local save. In a browser, use the same profile and address each time. Clearing site data can erase progress. See [save locations and backups](docs/playing.md#keep-a-save).

## Running and exporting

Use Node.js 24.2 or newer and npm for the project scripts. From the repository root, run

```sh
npm ci
npm run game:play
```

If the script cannot find Godot, set `GODOT_EXE` to the full executable path. The [launcher](game-tools/engine.mjs) checks that variable, then `~/.local/opt/star-paws/godot`, then `godot` on your PATH.

To export, install the matching Godot 4.8 export templates. Run `npm run game:export` for all three builds or choose one target.

| Target | Command | Output |
| --- | --- | --- |
| Windows x64 | `npm run game:export -- windows` | `releases/windows/StarPaws.exe` |
| Linux x64 | `npm run game:export -- linux` | `releases/linux/StarPaws.x86_64` |
| Desktop WebGL 2 | `npm run game:export -- web` | `releases/web/` |

After exporting the web build, run `npm run game:preview` and open [the local game](http://127.0.0.1:5189/index.html). Keep the server running while you play. The game loads its offline voices at startup. The [tested web build](docs/release-checks.md) was about 299 MB uncompressed.

GitHub Actions builds and tests all three targets on each published release and tag push. You can [run the checks early](docs/maintenance.md#check-a-release), download a build or [publish the web game from a tag](docs/maintenance.md#publish-the-web-game-from-a-tag).

## Original portable browser edition

For a single HTML file that opens offline, follow the [three-adventure browser guide](docs/browser-edition.md). This earlier edition has story voices and written questions. It uses a separate save.

## Change a lesson or reuse the questions

- [Maintain Star Paws](docs/maintenance.md) to edit a lesson, check an answer or [prepare a commit](docs/maintenance.md#before-committing).
- [Build the standalone question bank](docs/maintenance.md#starting-a-different-game) to use the questions, recordings and [working spelling example](question-bank/PLAYBACK.md) in another game.
- [Explore the illustrated lessons](docs/visual-learning.md) for teaching decisions, research and what the simulated playthroughs changed.

## Credits

Open **Settings → Credits** for the [production credits](godot/ui/credits.gd) and software licences. The [Godot notices](godot/assets/THIRD_PARTY_NOTICES.txt) and [browser notices](public/THIRD_PARTY_NOTICES.txt) are also in the repository. See the [art records](src/data/artScenes.ts), [music](docs/music.md) and [voice recordings](docs/voice.md) for how the assets were made.
