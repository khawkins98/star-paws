# Review of Godot skills and checks

**Keep the toolkit. Use it for engine work, and budget a separate teaching review.** The most useful check in this pass was trying to play the recorded words with the D-pad. A script can verify that the spelling and timing file match while the speaker button is impossible to reach.

This review covers the visual learning update on Godot 4.8. The project records [the toolkit revision](https://github.com/EL4CTEO/godot-skills/tree/94f4bc909ae102d491c8e20521fccd480fdff365). The [upstream catalogue](https://github.com/EL4CTEO/godot-skills) describes the available specialisms. The game runs without the toolkit. Available skills and a matching coding pattern do not establish which prompts were used in earlier sessions.

## What earned its place

| Area | Evidence from this pass | Decision |
| --- | --- | --- |
| Core and GDScript | Project inspection identified Godot 4.8, the compatibility renderer and the viewport. The toolkit's GDScript checker compiled 199 scripts. The toolkit's headless smoke run completed 120 frames. | Run these after changes to scenes, scripts or engine version. |
| UI and input | Actual interaction exposed that the **Spell** control inside a larger choice could be reached by mouse but was skipped by directional navigation. Switching off voices while that control had focus also stranded the player. Explicit focus routes and a fallback fixed both. | Test one full route with each input, including changing settings during an activity. Keep the [voice and controller regression](../godot/puzzles/test/voice_words.gd). |
| Audio | The mixer test observed playback through the Crew bus, an interruption, a replay, timed letter highlights and mute during review. All 32 word controls were exercised. Listening found incorrect letter names that duration checks missed. | Use both automated playback checks and a listening pass against the spelling. The recordings were created with Sound. |
| Testing and debugging | The [project runner](../game-tools/check.mjs) exercises actual Godot scenes with isolated saves. It now rejects unknown test names. The [release notes](release-checks.md) separate headless checks from rendered runs. | Keep project-specific tests for undo, clue use, answer keys, profile changes and focus. A successful engine boot cannot answer those questions. |
| Architecture | The compiler assigns the same editorial levels to both the game and the portable [question bank](../question-bank/README.md). The UI receives a playback callback. The station owns scoring. | Keep gameplay and export formats separate. For the next batch of models, move quantities and units out of prose parsing and into authored data. |
| Export | The export skill enumerated the presets and checked the web package. The [build runner](../game-tools/engine.mjs) now checks required files for freshness and nonzero size after export. | Keep the three local builds. For public hosting, test compressed delivery and initial loading on slower hardware. |

An independent agent reviewed the implementation, tests and available skill files. It highlighted that the original voice-off test read cue metadata without touching a speaker. The follow-up test reproduced the input issues above. That is the clearest reason to re-run an independent review when an interaction changes.

## Follow-up with offline narration

The [next release](release-checks.md#offline-voices-and-reuse--29-december-2026) exercised the toolkit alongside three kinds of independent review. The runtime review found saved help leaking into a new station and automatic reading suppressing a visual count. The maintenance review exposed the risk of a stale recording cache. The reuse review found that 60 different departure-time puzzles collapsed to five when only the printed instruction was compared. Each finding now has a regression check.

The toolkit remains useful for checking the engine, imports, scripts and exports. Keep project-specific tests for content identity, scoring, whether a clip matches the visible sentence and whether the browser example can run from a fresh ZIP. A recording that decodes successfully can still teach the wrong thing. The final review caught a completed spelling that still said “blank” in the standalone example.

## Where the toolkit stops

The [teaching review](visual-learning.md) addressed meaning, misconceptions, how a child might take a shortcut and how much help to remove. A game-engine skill cannot validate those decisions. Simulated children and teachers identified testable risks. Only direct observation of the learner on a later example can tell us what he retained.

The most useful next engineering sample is a real family device with a physical controller and speakers. Check focus after pausing, the legibility of the smallest letters, audio timing, the first load and the cost of the 3D scenes. Use the performance and 3D skills when measuring those scenes. Extra networking, C# or migration work would have added little to this particular pass.
