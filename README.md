# Star Paws · The Lost Constellation

![Captain Lucian’s first flight](docs/screens/game/flight.jpg)

A comet sneezes and scatters three baby stars. Lucian can build the rescue ship, fly it, follow Bit to a station and help put the night sky back together. The game has no lost lives, timed answers or required flight score. The opening adventure uses small numbers. All six stories and the Clubhouse are available from the start.

## Play the Godot edition

| Device | On this local checkout |
| --- | --- |
| Windows x64 | Copy [StarPaws.exe](releases/windows/StarPaws.exe) into a Windows folder and open it. This is a self-contained, unsigned local build. |
| Linux x64 | Run [StarPaws.x86_64](releases/linux/StarPaws.x86_64) from the desktop or a terminal. |
| Desktop browser | Open the [local WebGL 2 preview](http://127.0.0.1:5189/index.html). To restart it after the server stops, use `npm run game:preview` in this directory. Allow time for the first load. The web build includes the offline voices and is about 299 MB uncompressed. |
| Godot editor | Import [godot/project.godot](godot/project.godot) in Godot 4.8 and press F5. |

The [gameplay preview](releases/Star-Paws-Preview.mp4) shows the voices, flying, two practice activities and a little performance. The [narration preview](releases/Narration.mp4) follows a spelling puzzle and a fraction model with the recorded voices. Local exports and the videos live outside Git. A new clone includes the source and assets. See [running and exporting](#running-and-exporting).

### A good first visit

Go to **Quick play → Build with Pip → Sound-alikes**. Choose **Sound it out** to hear how the sounds join. Press **Spell** by each picture to compare the letter names. Match the meaning, build the word and listen to the finished sentence. Try **Write both** for a fresh sentence. **Simplify fractions** starts with eighths. The [short demonstration](releases/Visual-Learning.mp4) shows both activities. The [teaching guide](docs/visual-learning.md) includes screenshots, examples to try, research links and limits of the simulated playtests.

To pick a challenge, use **Quick play → Choose a skill**, select a topic and cycle the purple **Level** button. **Start**, **Practise** and **Stretch** are suggestions within that topic. The same filter is available in **Grown-ups → Skills and answers**. Use the [portable question bank](question-bank/README.md) to change the groupings or use the questions in another game. The ZIP includes a [working browser example](question-bank/PLAYBACK.md) for a spelling turn with offline speech.

1. **More games → Make a play → Crumb** takes Lucian straight to a biscuit with a mind of its own. Let him audition both words with **Try**. Choose an ending, draw a trick, then show someone the result. **New ending** keeps the first two lines. **My plays** remembers up to eight scripts per puppet and a different trick for each.
2. **Build ship** makes his own craft flyable. **Pip’s locker** adds outfits, hats and a [badge he can draw himself](docs/screens/game/crew.jpg). He can save three badges.
3. **Play** starts Star Rescue. He can choose a magnet, Rainbow rush or Wing bots before take-off. Look for Sprig’s pink heart on the first island. Take a break after a station or stay for three and see the ship take off again.
4. To start with reading, choose **Adventures → The Ghost Signal**. For a single question, try **Quick play → Choose a skill**. Practice keeps the adventure bookmark. **Try another** brings back the same idea in a different problem.

![Pip on an island with Bit, Sprig and Mallow](docs/screens/game/island.jpg)

### Six stories

Each episode visits three locations. Each location has three trips of three stations. That makes 54 trips with 162 story jobs. The bank contains 3,219 maths variations across 96 jobs and 368 English variations across 66 jobs. Many maths replays change quantities, units or circumstances while keeping the reasoning familiar. The six other Clubhouse activities are separate.

| Adventure | A way in | Ideas in play |
| --- | --- | --- |
| Star Rescue | Power the rescue gear and bring the stars home | Equal groups, repeated addition, missing groups, doubles, fives and tens |
| Moon Market | Supply a festival, serve the café and catch a train | Place value, change in pence, fractions, clocks, measures and two-step word problems |
| The Ghost Signal | Decode a broken call and find Flick’s family | Finding details, inferring feelings, spelling, punctuation and building sentences |
| Clockwork Sea | Start the tide machines and follow a silver paper boat | Multiplication, division, equivalent fractions, elapsed time and length |
| The Living Library | Rescue flying books and investigate missing lights | Vocabulary, pronouns, comparing accounts, evidence, fact and opinion |
| Last Lantern | Build a gentle light for a flock of moths | Using what the crew knows to plan, calculate, sequence and explain |

![Six ways to play from the Clubhouse](docs/screens/game/clubhouse.jpg)

| More games | What Lucian can make or do |
| --- | --- |
| [Star Haven](godot/haven/README.md) | Build and visit a 3D village, arrange a dance and try eight optional construction projects. |
| [Word Works](godot/radio/README.md) | Repair Bit’s radio over six channels. There are 36 messages with a second set on replay. |
| [Star Freight](godot/courier/README.md) | Fly a magnetic crane through 24 deliveries, weigh hidden toys in 36 challenges and [tuck in Nori](docs/screens/game/balance.jpg). |
| [Cloudline Express](godot/rail/README.md) | Lay a railway, ride it with Flick and work out turns, coordinates and distances on 24 routes. |
| [Make a play](docs/screens/game/play.jpg) | Choose among 18 fully narrated miniatures with 144 combinations of action words and 36 staged endings. |
| [Sky mail](docs/screens/game/letter.jpg) | Help Mallow make a delivery in 18 linked letters. Both choices work. Collect [illustrated stamps](docs/screens/game/album.jpg) and change replies whenever you like. |

### Getting around

| Action | Mouse or touch | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Fly | Drag to steer, tap a power | Arrows or WASD, Space for power | Left stick or D-pad, A for power |
| Walk | Tap a place or the station | Arrows or WASD, E or Enter to guide and use | Left stick or D-pad, X to guide and use |
| Jump or glide | Tap or hold Jump | Tap or hold Space | Tap or hold A |
| Play catch with Bit | Tap a landmark | F | Y |
| Read sky mail | Tap the blue whale | M | Right bumper |
| Choose or go back | Select a button | Arrows and Enter, Escape to go back | D-pad and A, B to go back |
| Pause | Pause icon | Escape | Start |

**Settings** includes route help, less motion and separate controls for music, voices and effects. **Take me to the station** in the pause menu lets Lucian get straight to a job. **Guide me** is available on foot. The game uses [six pieces of original music](docs/music.md) and [recorded narration](docs/voice.md).

With **Crew voices** on, select **Read to me** to hear the full question. Press the same button to stop. Listening leaves independent credit intact. To hear each question as it opens, turn on **Settings → Automatic reading**. This option is off by default. The three timed counting tutorials keep their own narration.

## For a grown-up

Open **Grown-ups → Find a mission** before handing over the screen. The [search results](docs/screens/game/search.jpg) are safe to browse together. Selecting one opens the answer. Start a demo to model a mistake and a recovery. Demos leave the log, sparks and story alone. At the end, offer the same question or try a fresh example. That next turn counts.

| Try this | What to listen for |
| --- | --- |
| [Make a half](docs/screens/game/fractions.jpg) with the valve in Clockwork Sea. Try with Pip lets him light, undo and compare the two sets. | “Can every sun find a moon? Does the light Bit turned on count?” |
| [Match the broken name](docs/screens/game/reading.jpg) at Forest Radio. Mark words in gold. Pip’s clues appear in blue. An underline shows a shared clue. Hand over a [fresh map](docs/screens/game/transfer.jpg). | “Which two places fit that bit? What else do we need to know?” |

There are [guided models](godot/puzzles/pip/README.md) for 61 maths jobs and six spelling jobs, plus a maths workshop, drawing space and tappable reading props. **More help** can reveal an answer. The flight log reports attempts and tools used. A correct tap alone tells you very little. Listen for an explanation on a fresh problem.

One player profile is shared on each device or browser origin. The native file is `user://captain.json`, normally in `%APPDATA%\StarPaws` on Windows or `~/.local/share/StarPaws` on Linux. A previous valid save is kept as a backup. Browser progress needs persistent site storage. The native, Godot web and original portable editions have separate saves. Clearing browser data or changing the server address can start a new browser profile. No sign-in, tracking, live chat or cloud sync. Mallow’s mail stays in the game.

## Running and exporting

Use Godot 4.8 standard with the matching export templates, plus Node.js 24.2 or newer for project scripts. The runtime has no Node dependency. The scripts use `GODOT_EXE` when supplied, then the private Linux install at `~/.local/opt/star-paws/godot`, then `godot` on PATH.

```sh
npm ci
npm run game:play
```

```sh
npm run game:data
npm run bank:check
npm run game:maths
npm run game:check -- --full
npm run game:english
npm run game:export
npm run game:preview
```

Pass a target such as `npm run game:export -- windows` to build one version. For a shorter test, try `npm run game:check -- mail plays voices family finder`. The checks use a temporary profile. The [Godot design brief](docs/godot-brief.md), [play sessions](docs/godot-journeys.md), [teaching notes](docs/voyage-guide.md), [art ledger](src/data/artScenes.ts) and [licence notices](godot/assets/THIRD_PARTY_NOTICES.txt) are included. Development used [EL4CTEO’s Godot skills](https://github.com/EL4CTEO/godot-skills/tree/94f4bc909ae102d491c8e20521fccd480fdff365) for Godot-specific guidance and engine checks. Playing the game requires no agent tools.

See [maintaining Star Paws](docs/maintenance.md) to change a lesson, [updating recordings](game-tools/narration/README.md) to refresh a reading, and [the portable bank](question-bank/README.md) to build another game. With Python 3.9 or newer available as `python3`, `npm run bank:pack` builds [the question and audio ZIP](releases/Star-Paws-Questions.zip). The [release checks](docs/release-checks.md) and [Godot skills assessment](docs/skills-review.md) record the limits of testing.

## Original portable browser edition

![Star Rescue, Moon Market and The Ghost Signal](docs/screens/adventures.jpg)

Pilot Lucian, Pip the fox and Bit the robot have three jobs. Bring the baby stars home, get a festival ready and find the caller behind a mysterious radio signal. There are no lives to lose, timed questions or minimum flight scores.

### Play

Open **[dist/Star-Paws.html](dist/Star-Paws.html)** in a modern desktop browser. This single file includes the game, artwork, fonts, sound and music. It works offline. If you have only the Git checkout, build the file using the commands below.

**Play** opens all three adventures from the start. Choose **Missions** to switch on a later visit. **Continue** picks up the last adventure. Try **Hangar → Build a ship** first if Lucian would like to make something before he reads a question.

| Adventure | Story jobs | What Lucian does |
| --- | ---: | --- |
| [Star Rescue](docs/brief.md) | 9 | Count cells in equal groups, power the ship and work backwards to build the right number of pods. |
| [Moon Market](docs/maths.md) | 27 | Sort three-digit cargo labels, combine shipments, serve equal shares, work with fractions, read clocks, measure lengths and make change in pence. Later orders need two steps. |
| [The Ghost Signal](docs/english.md) | 27 | Find evidence, infer word meanings, choose spellings, repair sentences with word tiles and reunite a family. |

**Quick play** goes straight to a puzzle. Choose a chapter for a mix or **Pick a skill** for focused practice. Another gives a new example of that skill. The market changes quantities and details on replay. The mystery alternates two sets of clues. **Power lab** mixes ship repairs. Quick play keeps story checkpoints intact.

### Controls

- Fly by dragging or pointing, or use the arrow keys or WASD. Sparks unlock paint and blue rings give a boost. The ship helps steer. On later flights, tap **Magnet** or press Space to pull in nearby sparks.
- Use **Pause** or Escape to stop. **Skip flight** moves straight to the next story job. Settings let you reduce motion or adjust music, voices and effects separately.
- Tap pods to count or build. **Draw** opens a scratchpad. **Mark clues** lets you highlight words. Hints and retries keep all rewards. For a scrambled message, tap the tiles in order, undo a piece or check the whole sentence.
- In the Hangar, pick a paint and drag the 3D ship to turn it. **Build a ship** lets you place blocks in mirrored pairs or one at a time. **Wing puzzle** offers three reflection patterns. **Use ship** equips the design for flight. **Original ship** restores the classic ship and keeps the free-build draft.
- Tap **Lucian** to see badges. In **Settings → Grown-ups**, the flight log shows story answer keys, recent help and retries. Ask “How did you work it out?” A first pick can be a guess.

### Saving and sound

This is a single local profile with UK spelling and money. There are no accounts, trackers or network calls during play. The browser stores checkpoints, rewards, settings, story records and ship designs locally. Return in the same browser and at the same file location. Copying the file, clearing site data or changing browsers can give a fresh save. If storage is disabled, leave the tab open. In-progress flights and unfinished puzzles restart when reopened. Scratch marks are temporary.

There are [26 spoken cues](docs/voice.md) and [two original instrumental loops](docs/music.md). Six Moon Market story beats use on-screen messages. Individual questions are written and can be read together.

### Develop and verify

Use Node.js 24 or newer and npm. The code uses Vite, TypeScript, Three.js and a Canvas fallback.

```sh
npm ci
npm run dev
```

```sh
npm test
npm run build
npx playwright install chromium
npm run test:browser
```

The build produces a web version in `dist/` for `npm run preview` and the double-clickable `dist/Star-Paws.html`. Use `npm run portable` for the single file alone. The generated directory is ignored by Git. The browser tests target the portable build. Set `WEBGL=1` for Chromium software WebGL in the flight tests, or set `SHOTS` to an existing folder to capture screens. On a minimal Linux system, Chromium may also need its system libraries.

The [journey report](docs/playtests.md) records simulated play and technical checks. The [art ledger](src/data/artPrompts.ts) describes original image production. The [third-party notices](public/THIRD_PARTY_NOTICES.txt) cover Three.js, Lucide, Lilita One and Nunito.
