# Maintaining Star Paws

Start from [the setup and export commands](../README.md#running-and-exporting). You can play from a fresh checkout in Godot 4.8. Regenerating content takes Node.js 24.2 or newer. The optional recording tools are needed only when a sentence changes.

## Pick the smallest change

| Goal | Start here | Check the result |
| --- | --- | --- |
| Make a skill more challenging | [Level groups](../question-bank/progression.mjs) and [topics](../game-tools/topics.mjs) | Rebuild data. Draw a short practice set at each level. No voice work is needed if the words stay the same. |
| Correct a question or add a new example | [Content sources](../game-tools/content.mjs), [English transfer cards](../game-tools/transfer/english.mjs) and [evidence spans](../game-tools/evidence/index.mjs) | Check the answer and teaching model. Run the [recording workflow](../game-tools/narration/README.md) for changed lines, then rebuild both editions. |
| Change a worked example | [Maths](../game-tools/narration/maths.mjs), [English](../game-tools/narration/english.mjs) and [recording assignments](../game-tools/narration/lessons.mjs) | Check every station sharing its recording. Listen alongside the transcript in **Example**. |
| Change a guided activity | [Pip’s instruments](../godot/puzzles/pip/README.md) and [guide lookup](../godot/puzzles/pip/guide.gd) | Try a miss, an undo, a replay and a return to the original question. Verify focus with the keyboard. |
| Build another learning game | [Portable bank](../question-bank/README.md) | Extract the bank into an empty folder. Run its example with no Star Paws code or Godot on the path. |

## How one question reaches the screen

1. [content.mjs](../game-tools/content.mjs) evaluates the question generators in a fixed order. The first 27 stations use the rescue data. The next 54 use the market and radio generators. Later stations use the voyage generators. The compiler filters repeats, varies some wrong options and attaches English transfer questions and evidence.
2. [lessons.mjs](../game-tools/narration/lessons.mjs) binds the shared coaching and the exact reading keys. The [voice guide](../game-tools/narration/README.md) explains how to change either kind.
3. [editions.mjs](../game-tools/editions.mjs) calls [the bank compiler](../question-bank/compile.mjs) once, then copies the level, response kind, revision and fraction model into the game data. [compile.mjs](../game-tools/compile.mjs) publishes the resulting [atlas](../godot/data/atlas.json), two voice lookups and a standalone folder in `releases/questions`. Keep the generated Godot files in Git. The portable folder is a local release.
4. [Pilot](../godot/game/pilot.gd) chooses a variant and stores progress. [Game](../godot/game/game.gd) wires the current screen, settings and audio. [Station](../godot/puzzles/station.gd) owns the live attempt and reports help or completion. A worked example, a recording or a drawing should never award a star.
5. The shared [audio player](../godot/game/sound.gd) interrupts the previous voice. The [recording reader](../godot/game/recordings.gd) retrieves compressed sentences only as needed. Leave speaker-specific presentation and input in the relevant screen.

## Worked change · the gold footprint

The first extra story at station 54 asks where the gold print is. Find it at `ghost[54][0]` in [ghost.mjs](../game-tools/transfer/ghost.mjs). Station numbers are zero-based, calculated as 27 × episode + index. This station has two original stories followed by its two transfer stories. The gold print is therefore variant 2 in the atlas. A generator seed and a final variant position can differ because duplicate outputs are removed.

1. If the story changes, keep the prompt, choices, clue and explanation consistent. Check the first entry for station 54 in [the independent answer key](../game-tools/transfer/answers.mjs). Confirm that only one choice fits.
2. Verify that entry 2 for station 54 in [the evidence table](../game-tools/evidence/index.mjs) still marks the words “gold print” in the passage. Check punctuation as printed. A change to the number or order of original stories can move these spans. Each English station currently appends exactly two transfer stories.
3. Run `npm run voice:map -- 54` to see which instructions are shared. Check the [recording workflow](../game-tools/narration/README.md) for missing sentences. Rebuild data and run the checks below. In the game, compare the spoken question to the printed passage, open the clue, retry and listen to the explanation.
4. Include edited source, independent checks, the generated atlas and any changed recording files together. Never patch the JSON by hand. Rebuild the portable ZIP and exports for distribution.

## Changes that can break a save or a lesson

- Keep station numbers stable. The game writes a question revision alongside the variant position for active tasks, linked clock stories and recent history. Earlier saves only know positions until upgraded, so append new variants where possible. If a revision disappears, the active task restarts at the first variant in that station with a fresh help record. Retired entries in the last 80 turns stay hidden until that revision returns. Test with [synthetic profiles](../godot/smoke/revisions.gd).
- A portable question ID depends on the prompt and response. A correction to an answer or choice changes it. Adding audio, changing a hint or moving a level does not. Keep IDs with saved practice history and use `exclude` on the next draw.
- A choice question keeps the answer first in source. The UI shuffles it. For an ordering question, the entire ordered array is the answer. Preserve the difference when adding distractors.
- Several physical models read numbers in display order. Moving a number in prose can silently change the model. Compare a worked model with the independent maths checks and the visible question. For new models, pass the quantities and units as named fields in the visual data. Prefer the existing clock and fraction examples over a new text parser.
- Keep child-facing data separate from help and answers. A homophone sound may play before a choice. Its completed sentence and the answer explanation belong after the reveal. Replaying a question preserves independent credit.

## Routine checks

Run from the repository root. Start the engine with a temporary profile through the test runner.

```sh
npm run game:data
npm run bank:check
npm run game:maths
npm run game:english
npm run game:check -- archive lessons words spelling guidance regroup family saves revisions
```

For a release, run `npm run game:check -- --full` and [build the exports](../README.md#running-and-exporting). Run `npm run bank:pack` with Python 3.9 or newer available as `python3` to create and check the portable ZIP. Run the [practice example](../question-bank/README.md) from an empty directory containing only the extracted files. Test the exported game with a fresh profile and listen on the actual device where possible. Record what you checked and any limits in [release checks](release-checks.md).

To check the browser example automatically, install the project dependencies with `npm ci` and the matching browser with `npx playwright install chromium`. From the project root, run `npm run bank:browser` against `releases/questions` or `npm run bank:browser -- /path/to/extracted-folder` against a fresh extraction. The test listens for playback events and checks the MP3 paths, the retry, the filled text, and the next card at a narrow viewport. Listen by ear as well. A valid path says nothing about pronunciation.

## Starting a different game

Take the ZIP as a versioned input. A small host needs a way to select a question, display the interaction, compare an attempt, offer support and switch off any voice still playing when the player leaves. The [browser example](../question-bank/PLAYBACK.md) implements a complete choice turn. Other engines can follow the same data contract with their own UI and audio player. Progress, rewards, attempts, accessibility settings and the choice of when to show help belong to that game.

Keep the question ID in the learner’s history and use the bank content version for its audio cache. Upgrade the bank as a unit. The game-specific story, saving, level map and narration production tools stay here. If your new game needs new stories or subjects, the portable ZIP gives you a runtime contract. Authoring still lives in this repository and assumes six episodes of 27 stations.

Use [visual learning](visual-learning.md) for the teaching rationale, [the voice guide](voice.md) for player controls, and [the Godot skills assessment](skills-review.md) for the checks the tools cannot perform. The [original browser game](../README.md#original-portable-browser-edition) has its own release commands. Its shared question generators still need `npm test` after edits.
