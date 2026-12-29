# Star Paws playthroughs

## What we tested

Could a newly nine-year-old pilot find a way forward after a miss, finish a story without being good at steering, return to a checkpoint, and use something they built? These were **four simulated participants** working from visible Chromium screens. There were no human participants. The findings identify steps to inspect and improve. They say nothing conclusive about Lucian’s enjoyment, reading level or learning.

Each participant received a goal and short profile in a fresh context. Each had an isolated browser profile, no previous saves, no source or solution key, no audio channel and no live coaching. The controller returned screenshots after taps, mouse actions, keys and reloads. Only local game state could change. The participant could use any visible controls and stop on completion or repeated lack of new information. The two rescue trials had a 12-minute budget. The later trials had five and four minutes respectively. These budgets controlled the sessions, never the puzzles.

Early desktop and portrait preflight checked the title and controls. In the first two sessions an empty command was misread as input by the screenshot controller. We corrected the controller and restarted the affected sessions before the first repair. The incident came from the controller. No gameplay failure was inferred.

## First-attempt records

The identifiers below refer to frames within each session. Selected screenshots are preserved here. Repeated clicks, setup frames and technical rechecks are omitted.

| Trial | Goal and setup | Observed course and end state |
| --- | --- | --- |
| Careful builder | Frozen rescue build, 768 × 1024 touch emulation. Knows counting, uncertain recall. Recover from a mistake and finish. | Chose 5 for three pairs, counted 2, 4, 6 and picked 6. Tried tapping an empty pod, then used the plus button. Completed nine repairs, earned 89 sparks and chose “I counted in groups”. Frames builderb 10–14, 27–29, 54–56 and 76–82. |
| Fast detective | Same rescue build, 1100 × 700 desktop. Skims directions, wants to customise the ship and resume after reload. | Counted after picking 5. Saw 7 sparks turn to 0 at the next flight. Reloaded, found 7 in the Hangar, equipped teal and continued at 2/3. Used Skip flight on six legs. Finished with 46 sparks and flew again to reach 56 and unlock gold. Frames speedy 12–24, 33 and 59–62. |
| Explorer | Frozen three-story build, 940 × 640 desktop. Try an English case, switch to a short time or money job and come back. | Picked Red by noticing the first colour. A clue led to Gold and full rewards. Solved a sentence, looked for Quick play via Missions and picked 5:30 on a 4:30 clock. Recovered by elimination. After reload, English showed 3/27, sparks increased from 25 to 28 and Continue returned to flight 2/3. Skip led to Forest Radio 4/9. Frames explorer 14–28, 31–37 and 42–45. |
| Inventor | Frozen portable ship editor build, 940 × 640 desktop. Likes making things, can count squares and skims phrases. Build, try a challenge and fly the result. | Used the rocket icon to find the unfamiliar word Hangar. Tried locked purple paint. Followed a misleading instruction below the needed row. Used the highlighted pair to finish, earned five sparks, mirrored gold blocks, equipped teal and saw the [custom design fly](screens/inventor-21.jpg). Frames inventor 1–3, 5–9 and 10–21. |

## Findings, fixes and checks

1. **Counting after a miss.** The [full pod display](screens/builderb-13.jpg) still invited another tap. The repair footer used the generic hint after all lights were on. The retest shows [the equivalent addition](screens/corrected.jpg) instead. Two participants also expected to tap an empty pod when building. Those pods now operate the builder directly. Automated tap checks cover both behaviours.
2. **Did I lose my sparks?** The [new flight](screens/speedy-18.jpg) showed a per-flight count in the same place as the saved total. The saved seven were intact. The display now uses the saved total, increases on each pickup and names the new paint and Hangar. Free flight still reports that run separately. We checked reload and reward persistence.
3. **Which hour?** The [old hint](screens/explorer-36.jpg) explained how to get minutes without resolving the short hand between two numbers. The [updated clock](screens/task0-18.jpg) explains which hour to use. The text is verified on screen. Whether that changes a learner’s understanding remains open.
4. **Reading and recovery.** An early title gave away a vocabulary answer. A bee example seemed unrelated to the tracks. The title is neutral now and the example uses pawprints. A [highlighter](screens/marked.jpg) and a maths drawing pad give the player ways to work. A separate content review caught an ambiguous capital-letter hint and a success message that appeared after two misses. The second miss now points to the remaining answer. Scripted checks cover that path, word ordering and preserving the correct prefix.
5. **Coming back.** After a save the title had replaced Quick play with Missions. Pause was vague about what persisted. Both buttons are now visible with Continue, and the pause text distinguishes a restartable flight or puzzle from a finished step. Reload, topic switching and checkpoint retention were checked separately.
6. **Reflection.** In the first pattern all three gaps share a row. A [fixed prompt to move rows](screens/inventor-6.jpg) led to a tap below the gap and a [contradictory recovery cue](screens/inventor-7.jpg). The editor now checks remaining gaps on that row. The regression test checks all three patterns, deliberately taps below a gap, verifies the highlighted partner and confirms return to the [free-build draft](screens/blocks.jpg).
7. **Fresh practice.** A code review found that increasing the variant number on each of nine jobs repeated groups with three possible counts on every lap. Variants now advance once per lap or on a focused retry. The clock cycles through 20 readings. Pick a skill can hold one kind of problem steady while the details change.

## Scope of verification

The implementers separately reproduced key interactions and checked the installed single-file game. The unit suite checks the original keys, both English versions, all market templates over 840 seed values, ship layouts and audio file presence. Chromium checks use keyboard, mouse or emulated touch, cover all story solutions and check real audio playback progression, help, optional flights, local saves, drawing, highlighting, the ship editor and focused practice. The extended story test invokes button actions programmatically and skips the flight legs. Separate renderer checks exercise the 27 routes, assisted flight, steering, the magnet and the Canvas fallback.

No physical tablet, dedicated graphics card or child was available for testing. Software WebGL can be slow. The participant sessions could only evaluate visible storytelling. A useful first real session would be to let Lucian choose the starting activity, wait through his first misstep, and write down what he actually tries before offering a suggestion.
