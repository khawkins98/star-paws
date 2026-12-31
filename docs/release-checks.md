# Godot release checks

Use [running and exporting](../README.md#running-and-exporting) to recreate the builds. The videos are local captures stored in `releases/`. The overview, `Star-Paws-Preview.mp4`, shows flying, two practice activities and a performance. A fresh checkout includes the [illustrated examples](visual-learning.md).

## Offline voices and reuse · 29 December 2026

The local preview `releases/Narration.mp4` follows the flying book and valve puzzles in the running engine. The [voice guide](voice.md#reading-a-puzzle-aloud) covers controls, the two voices, silent material and the simulated playthroughs. [Maintenance](maintenance.md) explains how to change one lesson and rebuild the game and [standalone question ZIP](maintenance.md#starting-a-different-game).

| What was checked | Result |
| --- | --- |
| Content and recordings | The game has readings, hints, explanations and a spoken coaching example for each of the 3,587 variants. The archive has 7,634 distinct recordings totalling about 478 minutes. There are also 224 new Sound performances and 32 existing spelling clips. All 7,890 files decoded in an independent audio scan. None was empty or digitally clipped in that check. |
| Voice controls | Godot loaded every packed MP3 and rejected bad offsets and checksums. The lesson suite passed 7,292 checks and the spelling playback suite passed 1,234. Coverage includes automatic reading, muted play, animated counts, a pause just before a spoken move, support credit, replay, spelling feedback and changing screens. |
| Content checks | Independent maths and English checks passed. The English layout test examined 132 transfer stories. The new atlas retained the ordered question IDs from the previous bank. Stable IDs now travel with recent attempts and active station saves. Tests exercise reordered, retired and restored questions and legacy saves. |
| Game progression | All 3,587 boards reached a win. The 162 answer guides passed. The first campaign completed 2,453 checks and the return trip completed 2,916 across the same 162 stations. A retry followed by opening the drawing pad on the celebration screen no longer affects the next question. |
| Standalone bank | Version `4d15fd40e7ec965a` has 7,792 MP3s. The bank includes question and model recordings. The game also has activity-specific audio. All 16 bank tests passed. A reviewer working solely from the ZIP drew all 51 topic and level combinations, checked all five response kinds and tested playback cancellation. The final extracted browser page played the correct explanation and completed recording for all 31 spelling cards at a 375-pixel viewport width. |
| Maintenance rehearsal | A clean extraction of the source reproduced the game data, all 16 audio packs, their index and the ZIP byte for byte. A separate reviewer changed one story at station 54. The workflow identified one missing recording. A stale pack and an incomplete rebuild both failed without replacing the last working content. Restoring the original text reproduced the outputs. |
| Godot toolkit | All 202 GDScript files passed the compilation check. A clean checkout passed the 120-frame headless smoke test. The export checker reported a 298.94 MB web build including a 267.47 MB game pack and 30.53 MB of WebAssembly. A remote host should enable WebAssembly compression. The whole game pack loads before the first screen. |
| Linux x64 and web | The Linux game under X11 and the Chromium WebGL 2 export reached the spelling builder, played the packed question and reached the missing-letter step. On Linux, the filled sentence played, the settings remained accessible and the game quit cleanly. Chromium tested stopping, sounding out and spelling. Its only network host was the local preview server. |
| Windows x64 | The unsigned exported executable ran headlessly on Windows with a temporary profile for 110 frames and exited successfully. |
| Narration preview | Reviewed the recorded sights and sounds of the lesson, including the S E E and S E A spellings and the guided comparison of four eighths, two quarters and one half. The final clip runs about 100 seconds at 24 frames per second. |

The first full run caught an intermittent shutdown warning in the mission finder test. Its final input opened a narrated demo just before the engine quit. Giving the audio mixer time to release the stream cleared the warning in three repeated verbose runs. The runner still fails on engine errors or leaked resources.

These are technical checks and AI simulations. No child took a learning assessment. Listening checks used selected readings and recorded output. Automated tests cannot establish pronunciation or comprehension. Windows graphics, hardware speakers, physical controllers and touchscreens were outside this pass.

## Visual learning update · 29 December 2026

The local builds and checksums include the [learning activities](visual-learning.md), updated story questions and practice levels. The [toolkit assessment](skills-review.md) explains what the checks cover. All playtests used separate profiles.

A clean source archive of `bc8a248` regenerated byte-identical copies of the game atlas and portable bank. It passed the library checks and the Godot spelling, word playback and fraction suites. The data pack downloaded from the local preview matched the exported file. The local ZIP includes the bank, reference guide and helpers.

| Check | Observation |
| --- | --- |
| Godot 4.8 standard | 199 GDScript files passed compilation and the toolkit's 120-frame headless smoke test passed. The full bank run solved 3,587 boards and opened 162 answer guides. Both headless campaign routes completed all 162 stations. |
| Guided maths | The numeric models checked 2,273 keys, including the 154 sharing examples. Comparison tests covered 532 ordered boards. The final rendered fraction and guided-start run passed 6,685 checks. |
| English and voice | The rendered spelling run covered 31 cards, including both orders of the two-word writing task. A separate playback test passed 482 checks in headless and graphical modes, using a dummy output device. All 32 new clips were also reviewed by listening. |
| Portable library | The export checks covered all five response kinds, every question key and all 17 topics at three levels. The separate maths and English audits passed. The original browser edition passed its tests, build and Chromium checks. |
| Godot browser build | Local Chromium with WebGL 2 reached Sound-alikes, activated Spell and entered the missing-ending step. The export checker reported about 122 MB uncompressed including 30.53 MB of WebAssembly. |
| Linux x64 | Tested the shipped game under X11 with software rendering. Used the Practise filter, opened a quarter question, tapped the diagram, explored thirds and quarters and quit from Settings. Normal exit was clean. Forcing exit with the engine's `--quit-after` while the score was playing reported in-use audio resources. |
| Windows x64 | Launched the rebuilt unsigned executable on Windows with a temporary profile. It exited successfully after 110 headless frames. The Windows graphical interface, hardware controllers, physical speakers and installed system voices remain unverified. |
| Movie | Recorded `releases/Visual-Learning.mp4` from scripted inputs in the running engine. Decoded the MP4 through the end, reviewed sampled frames and listened to the see and sea sequence. |

During the final Linux journey, a burst of synthetic keyboard events sometimes registered a single **e** in place of **ee**. Sending the letter again worked. Five consecutive trials with separate key events roughly 100 ms apart completed both spellings. The automated Godot input tests also passed. Physical keyboard timing remains unverified. Keep the tap controls as a fallback.

These are checks across several development builds. A regression test that assumed a prior fraction selection was changed to explicitly request three sixths. Both the six- and eight-part paths then passed. The main game's existing history uses station and variation indices. The first Mirror Vale spelling item now uses *sea*, so an older log entry for that slot will show the updated question if opened again. The new portable IDs distinguish edited questions. No save migration was performed.

## Previous baseline

The earlier builds from 29 December 2026 used game revision `1fbc5a8` and Godot 4.8 standard. The [play sessions](godot-journeys.md) describe what the simulated players tried. The checks below refer to that earlier version.

### The exported game

| Target | Observed result |
| --- | --- |
| Source | Imported the tracked Godot directory from a fresh Git archive with a clean user directory. The game launched for 90 frames. The Godot skills checked 186 scripts, 17 shaders and a separate 120-frame boot. |
| Web | Confirmed the live data pack matched the exported file. Played from the title through take-off, triggered the magnet, landed on Skygrove and reached Wake the bridge in Chromium with WebGL 2. |
| Linux x64 | Started the bundled executable under X11 for 150 frames. Mesa software rendering reported that the virtual display could not switch V-sync modes. |
| Windows x64 | Copied the unsigned executable to Windows. It loaded the game in headless mode and exited successfully after 110 frames. A graphical Windows session, installed system voices and physical controllers still need hands-on testing. |
| Video | Recorded a scripted tour in the running engine. Checked the encoded picture and audio and decoded the MP4 through the end. The cuts skip travel and some dialogue. |

The local `releases/SHA256SUMS` covers the two standalone games, the web files and the movie. Run `sha256sum -c SHA256SUMS` from that directory to check the original set. Rebuilding changes the files. There is no hardware performance benchmark here.

### During development

The 30 groups in [the test runner](../game-tools/check.mjs) passed across several runs. Changes to the Clubhouse exposed an outdated coordinate in the railway test. It now finds the train card by name. A long radio clue also failed a reading length check. The shorter wording passed alongside the map, clue and answer checks.

* Godot built and solved all 3,587 question variants and checked 162 adult answer guides. The separate maths and English audits each passed 12 tests. The assisted maths models cover 2,072 variants. The clue check covered 245 English cards with selectable evidence.
* Two rendered campaign runs went through all 54 trips and 162 jobs each, taking about 101 minutes apiece. The return run used different questions, a workshop ship, reduced motion and manual steering. Both finished with zero failures. A later headless run also completed both routes.
* A real-time theatre run completed all 144 performances in about 95 minutes with 17,775 checks and zero failures. The expanded headless suite ran 144 scripts with 18,970 checks. A second rendered run covered both finales for all 18 friends after the voice timing changes. A separate sound check exercised all 162 theatre clips. The mail check rendered 18 letters and 36 replies.
* The original portable browser edition passed its own tests, build and Chromium checks.

The long runs started on development builds while changes continued. The table above describes checks on the final exports. To repeat the automated suites, follow [the test commands](maintenance.md#routine-checks). For a real-time run with a display, start in the Godot directory with a temporary profile. Use the same Godot executable as the editor.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --script res://smoke/campaign.gd -- --realtime
godot --script res://smoke/campaign.gd -- --realtime --return-trip
godot --script res://theatre/test/plays.gd -- --matinee
```
