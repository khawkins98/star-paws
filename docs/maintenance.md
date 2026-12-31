# Maintaining Star Paws

Start with [setup and export](../README.md#running-and-exporting) for the Godot game or [the portable browser guide](browser-edition.md#develop-and-verify) for the original edition. The game already includes the audio. Use the recording tools only when changing spoken material.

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

For changes to the question bank or teaching controls, run these checks from the repository root. The Godot test runner creates a temporary player profile. To check a smaller change, name just the relevant [suites](../game-tools/check.mjs), for example `npm run game:check -- mail plays voices family finder`. If you change a generator shared with the original browser game, run `npm test` too.

```sh
npm run game:data
npm run bank:check
npm run game:maths
npm run game:english
npm run game:check -- archive lessons words spelling guidance regroup family saves revisions
```

## Check a release

To check a branch **before publishing**, open [Actions → Release checks](https://github.com/khawkins98/star-paws/actions/workflows/release.yml), choose **Run workflow** and select the branch. Publishing a GitHub release or prerelease starts the [same workflow](../.github/workflows/release.yml) on the tagged commit. A failed check leaves the release published.

Open the run and check all three jobs.

| Job | What it checks |
| --- | --- |
| Godot campaigns and lessons | The maths and English audits, every question and both campaign routes in `npm run game:check -- --full`. |
| Exports, browser game and question bank | Regenerated data matches Git, the extracted ZIP plays its spelling audio and the original browser game passes its tests. Godot builds all three exports. Linux starts headlessly and Chromium opens Quick play in the WebGL build. |
| Launch the Windows export | A Windows runner downloads the unsigned executable and runs it headlessly for 120 frames. |

After all three pass, download **Star-Paws-Windows-x64** from **Artifacts** on the run page. GitHub keeps this ZIP for three days. Extract it before opening `StarPaws.exe`. To get the WebGL build too, select **Include a private WebGL download without publishing** when starting a manual run. The workflow leaves release attachments unchanged.

To reproduce a failure, check out the commit shown on the run and repeat the failing step from the repository root. If the generated data differs, run `npm run game:data` and review the changes in `godot/data`. For the WebGL check, [export the game](../README.md#running-and-exporting), then run `npx playwright install chromium` and `npm run game:web-smoke`.

Try the exported game with a fresh profile and listen on the intended device where possible. Record what you checked and any limits in [release checks](release-checks.md).

## Publish the web game from a tag

Push one tag at a time. Each tag push starts the release checks. While Pages is off, the run saves **Star-Paws-Web** as a private download for three days. Extract that ZIP and run `python3 -m http.server 5189 --bind 127.0.0.1` in the folder containing `index.html`. Open [the local game](http://127.0.0.1:5189/) in a WebGL 2 browser.

**Enabling Pages makes the game public**, including the player name, dialogue and downloadable game assets. The source repository can stay private on a [plan that supports private repositories for Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages).

1. In [Settings → Pages](https://github.com/khawkins98/star-paws/settings/pages), choose **GitHub Actions** as the source. If the `github-pages` environment restricts deployments, allow the intended tags in [Settings → Environments](https://github.com/khawkins98/star-paws/settings/environments).
2. Push a new tag on a commit containing the workflow. After all three checks pass, the Pages job replaces the site with the tested contents of `releases/web/`. Open the site link on the deployment job.
3. Manual runs and publishing a release for an existing tag leave the site alone. To restore an earlier build, push a new tag on that earlier commit.

## Starting a different game

Use Node.js 24.2 or newer, npm and Python 3.9 or newer available as `python3`. From the repository root, install dependencies with `npm ci`, then run `npm run bank:pack`. This builds and verifies `releases/Star-Paws-Questions.zip`. You can also use the unpacked files in `releases/questions/`.

Extract the ZIP to an empty folder. Try [three practice questions](../question-bank/README.md#try-three-questions) or open the [browser spelling example](../question-bank/PLAYBACK.md). The example shows how to check an answer, offer a hint and stop the previous voice. Other engines can read the JSON and MP3s directly.

Keep the question ID in the learner’s history. Use the bank content version for the audio cache and upgrade the JSON and audio together. Your game owns progress, rewards, accessibility settings and when to offer help. The [bank format](../question-bank/README.md#using-the-data) travels with the ZIP. Authoring still lives in this repository and assumes six episodes of 27 stations.

For an automated playback check, install Chromium with `npx playwright install chromium`. From the repository root, run `npm run bank:browser` against `releases/questions` or `npm run bank:browser -- /path/to/extracted-folder` against a fresh extraction. The test checks playback events, file paths, retry, the filled sentence and the next card at a narrow viewport. Listen by ear to check pronunciation.

## Before committing

- Keep one change together. For a lesson, include its source, independent checks, changed game data and recordings. Leave local exports in `releases/` and `dist/` out of Git.
- Put instructions where the reader uses them. Keep first play in the [README](../README.md), controls in the [family guide](playing.md), teaching decisions in [visual learning](visual-learning.md) and build results in [release checks](release-checks.md). Try changed instructions from a clean checkout or the actual ZIP.
- Use Conventional Commits for new work. Choose the type by the result, for example `fix(spelling): read the completed sentence after a correct answer` or `docs(play): explain how to start a practice round`. Include the reason in the body when the title needs context.
- Preserve authorship, [production credits](../godot/ui/credits.gd) and third-party notices. Document tools used for code, artwork, voices or music where the work is credited. Label simulated playtests as simulations. Omit automatic AI co-author trailers, tool signatures and generated-by lines from commits.

For design context, see the [Godot brief](godot-brief.md), [simulated sessions](godot-journeys.md) and [assessment of EL4CTEO’s Godot skills](skills-review.md).
