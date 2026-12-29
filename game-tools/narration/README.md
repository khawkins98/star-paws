# Updating offline narration

The game plays saved recordings. A normal checkout already has the audio. The code below is for producing new files on a development machine. No voice model, device speech service, microphone, API key or network is needed for play.

## Change a question

Edit the appropriate generator in [the content map](../content.mjs). Leave the old atlas in place until the new recordings are ready. Work from the repository root. Select a persistent local cache outside the repository. This example uses a POSIX shell.

```sh
cache="$HOME/.cache/star-paws/voice"
npm run voice:scripts -- "$cache"
```

This writes all required lines to `scripts.json` and the unrecorded ones to `missing.json`. Every existing take in the checked-out packs replaces the matching cached MP3. Save any local retakes elsewhere before repeating this command. Files for new sentences stay in the cache. An unchanged checkout should report zero missing.

Review the changed words, including money, time, arithmetic, plurals and letter names. To locate a question, copy a key from `missing.json` and add the `read-` prefix. For instance, `npm run voice:map -- read-2789554f41327ce2` finds the question about a flying book. For mail and place-value cues, check the sources listed below.

If zero files are missing, skip rendering. Still run `npm run voice:pack -- "$cache"` after an edit because a needed recording might be in the local cache only. Packing checks the original index against `base.json`. If the index has changed since you prepared the scripts, start in a new cache.

### Render the missing sentences

The full question reader uses [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) with `bm_george`, British English and speed 0.98. Get the two named weights from [kokoro-onnx v1.0 model files](https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0). The game distributes only audio. These commands download the production dependencies. Run them once in a new cache with Python 3.12.

```sh
python3.12 -m venv "$cache/venv"
"$cache/venv/bin/python" -m pip install -r game-tools/narration/requirements.txt
base=https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0
curl -fL "$base/kokoro-v1.0.int8.onnx" -o "$cache/kokoro-v1.0.int8.onnx"
curl -fL "$base/voices-v1.0.bin" -o "$cache/voices-v1.0.bin"
```

```sh
"$cache/venv/bin/python" game-tools/narration/render.py "$cache" -j 2
npm run voice:pack -- "$cache"
```

The renderer skips complete files. Resume an interrupted batch with the same render command. Two workers are a conservative starting point. Each worker loads its own model. Check long lines, ambiguous verbs, the names of letters and transitions between sentence files by ear. A script edit creates a new key. For a different performance of unchanged words, move only the affected MP3 out of the cache **after** preparing scripts, then render and pack again.

For a complete re-recording, start with an empty `sentences` directory in a separate cache. Prepare it with `npm run voice:scripts -- "$cache" --fresh` to skip restoring any performances. Changing the encoding also requires corresponding changes to both the packer and the player.

## Know which material you changed

| Source | Output |
| --- | --- |
| [read.mjs](read.mjs) and [support.mjs](support.mjs) | The changing question, printed hint and solved explanation. A gap is spoken as “blank”. English passages are read as one performance. Maths can reuse complete sentences. |
| [spelling.mjs](spelling.mjs) | One written sentence frame, shared between the word builder and its completed reading. Only the completed version contains the missing word. |
| [mail.mjs](mail.mjs) and [segments.mjs](segments.mjs) | Mallow’s letters, both reply branches and place-value moves. The letter source is [letters.json](../../godot/sky/letters.json). |
| [maths.mjs](maths.mjs), [english.mjs](english.mjs), [guides.mjs](guides.mjs) and [club.mjs](club.mjs) | Authored coaching, sound demonstrations and examples. These are separate OpenAI Sound performances, edited into [individual MP3s](../../godot/assets/audio/lessons/). The Kokoro commands do not update them. |
| [Word clips](../../godot/assets/audio/words/) and [letter timings](../../godot/puzzles/pip/spell/cues.json) | A phrase, the letter names and their highlight times in seconds. Include the apostrophe. |

Run `npm run voice:map -- 111` to see the clips used by a station, or `npm run voice:map -- homophones-example` to see which questions use a particular recording. The report lists station numbers, roles and variant positions where relevant. It covers the questions. Look up other activities directly in the sources above.

For a Sound edit, inspect [lessons.mjs](lessons.mjs). A `shared` role links to another recording by name. A `transfer` is a written example only. To change one station without affecting others, give it a separate recording name. Trim with room for initial and final consonants, update its transcript, import the MP3 and check its mix under a live question. Spelling recordings should be checked against each letter, then checked against the animation. Keep private production material and recording caches outside Git.

The [archive code](archive.mjs) stores mono 24 kHz, 48 kbps frame-only MP3s in 16 prefix files under `godot/assets/readings`. Each ID is the first 16 hex digits of the SHA-256 of the spoken line. [The index](../../godot/data/readings.json) maps IDs to byte offsets, lengths and SHA-256 digests of the recordings. A Godot `read-` key lists sentence IDs in playback order. The [Godot reader](../../godot/game/recordings.gd) loads and checks only those bytes. Preserve the `*.pvoice` include filter in each export preset. The [portable export](library.mjs) unpacks individual MP3s and writes ordered arrays of clip IDs.

The packer checks its staged files before replacing the current set. The compiler stages the portable folder and all three generated game data files. Run both commands before playing a changed question. They are separate operations. If a move fails, [publish.mjs](../publish.mjs) attempts to restore the previous files. Close any running game or editor that is holding them open and check the reported paths before retrying.

## Rebuild and verify

```sh
npm run game:data
npm run bank:check
npm run game:check -- archive lessons words mail spelling regroup family
```

Check **Quick play → Build with Pip → Sound-alikes** and **Simplify fractions** with sound, with voices off and with **Automatic reading** on. Try playback before an answer, immediately after a miss and after solving. Check that repeating the question leaves independent credit intact. Commit the edited source, generated `atlas.json`, `mail.json` and `steps.json`, matching packs and index, changed MP3s and Godot import metadata together. See [maintenance and release checks](../../docs/maintenance.md).
