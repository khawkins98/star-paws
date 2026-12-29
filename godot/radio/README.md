# Word Works

## A repair adventure for Captain Lucian

A small job on Bit’s radio turns into a mystery. At the end of every flight Bit reads the crew’s thank-you messages aloud. Tonight six stations are trying to send the same message, but every word breaks up. All Bit can hear is “FOR B…” Nobody knows who it’s for. Captain Lucian can put the messages back together, track the sender to the Sky Festival and give the crew a way to thank Bit himself. Completing the signal unlocks a playable sky celebration.

## Learning promise

Lucian has just turned nine, enjoys games and can find mistakes frustrating. Start with spoken, familiar words and assume he can read a short instruction. Model an unfamiliar change before asking him to apply it. The goal is to notice how a small change in spelling, punctuation or position changes a message. The evidence is a working radio instruction in context. There are no timers, lost lives, compulsory typing or streaks to protect.

| Channel | What the crew needs | How to make it work | Signal recovered |
| --- | --- | --- | --- |
| 1 · Cargo Docks | Unpack the spare radio | Join a prefix to a root. Contrast doing something again with undoing it. | An empty parcel |
| 2 · Gear Reef | Start the radio motor | Build a new word with an ending. Change its job or time. | A tiny bell |
| 3 · Ink River | Repair the paper roll | Work on the base before adding an ending. Drop a final e, double a consonant or change y to i in these examples. | A picture of two ears |
| 4 · Echo Caves | Separate two tangled voices | Put both words of a homophone pair in the right places. Use the meaning of the whole line. | A picture of a metal paw |
| 5 · Cloud Pier | Work out who is invited | Mend the capital, comma, apostrophe or end mark on actual radio copy. | A portrait of Bit |
| 6 · Sky Festival | Put the show on air | Arrange connected phrases and retrieve earlier skills to put the last message together. | A thank-you for Bit and the fireworks controls |

Each channel has six jobs and a second set of transmissions on replay. A worked example stays on the console. The child can tap pieces into open spaces, move them to specific spaces, swap, remove, undo, ask for a clue or transmit. The preview changes on every move. Sending an unfinished or mixed-up message keeps the useful work and gives a concrete next step. A second request offers to put one piece in place. Every solution shows the completed language and an immediate world consequence.

## Review and verification plan

- Teaching review prioritises one meaning per gap, fully supported changes and visible examples. Use UK spelling and avoid universal rules based on one example.
- Simulated child review prioritises a quick first action, immediate feedback, short reading loads and the ability to change a guess without losing the rest. No testing with real children is implied.
- The six stations use existing scene paintings for location, a live waveform for received fragments and a physical radio panel for controls. Keep the clue and edited message legible at the same time. Use icons alongside words, visible focus, generous touch targets and a reduced-motion mode.
- Save the partial message locally. Never reward the same send twice on a reload. Test both trips against a separate answer key, check malformed and resumed saves, and inspect rendering and input in Godot 4.8.

## Built version

There are 36 repairs in a trip and 72 written transmissions. Choose **New transmissions** to start the other set. The previous celebration stays accessible through the sparkle button. Completing a repair reveals one of six strips of a picture, with a different clue on each channel. Solving the last repair puts Bit’s thank-you on air. The player chooses the shape and location of the fireworks. Reduced motion keeps the shapes visible without a launch animation.

Use the large pieces, numbered gaps or sockets. Tap to fit a piece, drag to choose a socket, drag between sockets to swap, or tap a fitted piece to remove it. Select Clue for teaching support, then Fit one to let Bit fit one part. Send checks a complete message and keeps every correct part. Undo also reverses an attempted repair. Keyboard and controller users can move between controls with the arrows or D-pad, then press Enter, Space or the main action button.

The complete answer key is in [test/answers.gd](test/answers.gd). The answer checks use the assembled sentence, including spelling changes and every punctuation mark. A recognisable mix-up gets specific help. For example, a player who builds *taping* learns that this would mean sticking on tape. Doubling the p keeps the short a in *tapping*.

## Local checks

Run from the Godot project root.

```sh
godot --headless --audio-driver Dummy --script res://radio/test/suite.gd
godot --headless --audio-driver Dummy --script res://radio/test/integration.gd
godot --display-driver x11 --audio-driver Dummy --resolution 1600x900 --script res://radio/test/suite.gd
```

The first suite plays both trips, checks all tile arrangements against the adult key, exercises feedback and loads saved pieces. On a display it also injects touch input. The integration script uses the real club scene with the save writer disabled. The screenshot script accepts an output folder and views such as `0-story`, `13-assist`, `29-sent` or `35-sky`. Add `-1` for the second trip.
