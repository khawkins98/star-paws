# Godot release checks

The local builds from 29 December 2026 use game revision `1fbc5a8` and Godot 4.8 standard. The [play sessions](godot-journeys.md) describe what the simulated players tried. These checks cover what the software did.

## The exported game

| Target | Observed result |
| --- | --- |
| Source | Imported the tracked Godot directory from a fresh Git archive with a clean user directory. The game launched for 90 frames. The Godot skills checked 186 scripts, 17 shaders and a separate 120-frame boot. |
| Web | Confirmed the live data pack matched the exported file. Played from the title through take-off, triggered the magnet, landed on Skygrove and reached Wake the bridge in Chromium with WebGL 2. |
| Linux x64 | Started the bundled executable under X11 for 150 frames. Mesa software rendering reported that the virtual display could not switch V-sync modes. |
| Windows x64 | Copied the unsigned executable to Windows. It loaded the game in headless mode and exited successfully after 110 frames. A graphical Windows session, installed system voices and physical controllers still need hands-on testing. |
| Video | Recorded a scripted tour in the running engine. Checked the encoded picture and audio and decoded the MP4 through the end. The cuts skip travel and some dialogue. |

The local `releases/SHA256SUMS` covers the two standalone games, the web files and the movie. Run `sha256sum -c SHA256SUMS` from that directory to check the original set. Rebuilding changes the files. There is no hardware performance benchmark here.

## During development

The 30 groups in [the test runner](../game-tools/check.mjs) passed across several runs. Changes to the Clubhouse exposed an outdated coordinate in the railway test. It now finds the train card by name. A long radio clue also failed a reading length check. The shorter wording passed alongside the map, clue and answer checks.

* Godot built and solved all 3,587 question variants and checked 162 adult answer guides. The separate maths and English audits each passed 12 tests. The assisted maths models cover 2,072 variants. The clue check covered 245 English cards with selectable evidence.
* Two rendered campaign runs went through all 54 trips and 162 jobs each, taking about 101 minutes apiece. The return run used different questions, a workshop ship, reduced motion and manual steering. Both finished with zero failures. A later headless run also completed both routes.
* A real-time theatre run completed all 144 performances in about 95 minutes with 17,775 checks and zero failures. The expanded headless suite ran 144 scripts with 18,970 checks. A second rendered run covered both finales for all 18 friends after the voice timing changes. A separate sound check exercised all 162 theatre clips. The mail check rendered 18 letters and 36 replies.
* The original portable browser edition passed its own tests, build and Chromium checks.

The long runs started on development builds while changes continued. The table above describes checks on the final exports. To repeat the automated suites, follow [running and exporting](../README.md#running-and-exporting). For a real-time run with a display, start in the Godot directory with a temporary profile. Use the same Godot executable as the editor.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --script res://smoke/campaign.gd -- --realtime
godot --script res://smoke/campaign.gd -- --realtime --return-trip
godot --script res://theatre/test/plays.gd -- --matinee
```
