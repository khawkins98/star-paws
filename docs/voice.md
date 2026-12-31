# Voice cues

Pip, the fox co-pilot, narrates the rescue. Bit, the robot, explains steering in cue 3. Sound generated the performances for this game. The mix gives Bit a light chorus and tremolo. Each cue is a separate mono 48 kHz MP3 under `public/audio/pip/`. Durations below are rounded to the nearest hundredth of a second. Use the audio element’s playback events to time interactions.

| File | Speaker | Seconds | Spoken line |
| --- | --- | ---: | --- |
| 1.mp3 | Pip | 7.33 | Hey, pilot! I'm Pip, and this is Bit. We were taking three baby stars home when a comet... sneezed! |
| 2.mp3 | Pip | 7.01 | Now they're scattered across the sky! Take the controls. Let's follow those golden sparks and bring the stars home! |
| 3.mp3 | Bit | 4.46 | Steer into the sparks. Fly through blue rings for a turbo boost! |
| 4.mp3 | Pip | 9.45 | Our engine needs light! See those pods? Two cells in each. I count by twos. Two, four. That's four cells altogether! |
| 5.mp3 | Pip | 4.97 | Your turn! How many cells altogether? Tap the pods to count along. |
| 6.mp3 | Pip | 7.11 | How many pods do we need? Add one pod at a time until the cells match the target. |
| 7.mp3 | Pip | 7.11 | It's Sunny! Look at that little face. One star safe, two to go. Next stop, Ember Canyon! |
| 8.mp3 | Pip | 7.99 | The canyon's hot! These cooling pods take five cells each. Count by fives. Five, ten, fifteen! |
| 9.mp3 | Pip | 8.38 | We found Peach! And... is that a tiny sneeze? Oh, it's Bit! He's picking up a signal from Frostfall. |
| 10.mp3 | Pip | 6.33 | Brrr! Let's warm up. Our heaters take ten cells each. Ten, twenty, thirty! |
| 11.mp3 | Pip | 5.84 | There's the last star, tucked inside the ice! Let's power up the rescue beam. |
| 12.mp3 | Pip | 7.80 | All three stars are home! Look, they're making a paw print in the sky! Welcome to the crew, Captain. |
| 13.mp3 | Pip | 5.55 | Let's try it together. Tap a pod to see how many cells light up. |
| 14.mp3 | Pip | 2.23 | Power on! Let's fly! |
| 15.mp3 | Pip | 2.23 | How many cells altogether? |
| 16.mp3 | Pip | 3.50 | That's it! The rescue beam is ready. |
| 17.mp3 | Pip | 3.11 | We've got company! Follow that sparkle trail! |
| 18.mp3 | Pip | 1.84 | All systems go! |
| 25.mp3 | Pip | 8.31 | The old forest radio just woke up. They call it the Ghost Signal. But ghosts don't leave sparkly footprints... do they? |
| 26.mp3 | Pip | 5.65 | A message! Someone's trying to reach us from the Echo Caves. Come on, detective! |
| 27.mp3 | Pip | 5.45 | Hear that echo? Let's follow the clues and find out who's hiding in these caves. |
| 28.mp3 | Pip | 6.62 | A tiny space dragon! You're the one sending the signal! Let's find your family, little buddy. |
| 29.mp3 | Pip | 5.65 | Frostfall Station can send a message across the galaxy. Help our little dragon call home! |
| 30.mp3 | Pip | 7.60 | They're here! The whole dragon family! And that mysterious signal? It was a tiny voice asking for help. |
| 31.mp3 | Pip | 4.38 | Tap the pieces in order. You can always take one back. |
| 32.mp3 | Pip | 2.72 | Let's look for a clue together. |

Cues 19–24 are reserved for the Moon Market story. These six scenes use on-screen text only.

## Godot adventures

The Godot build includes the original recordings under `godot/assets/audio/pip/` and adds 18 story recordings with the same voice. Pip explains where to go on the first landing. Later movement reminders use captions.

The first puzzle powers a bridge. Godot’s [cue 4](../godot/assets/audio/pip/4.mp3) starts at “See those pods?” and the first pod lights at 4.2 seconds. The browser edition keeps the engine introduction and its original timing.

### First landing

Pip’s two landing cues continue the Clockwork Sea recording in OpenAI Sound. The [island HUD](../godot/ui/hud.gd) shows each cue in two captions, even with voices off.

| Cue | Adventure | First caption | Second caption |
|---|---|---|---|
| [64](../godot/assets/audio/pip/64.mp3) | Star Rescue | We’ve landed in Skygrove! Sunny’s lost in these trees. | Follow the sparks to the gold paw. Solve the puzzle to light the bridge! |
| [65](../godot/assets/audio/pip/65.mp3) | All other adventures | We’ve landed! Follow the sparks to the gold paw. | Each puzzle opens more of the island. |

### Story scenes

| Cue | Place | Line |
|---|---|---|
| [33](../godot/assets/audio/pip/33.mp3) | Tidepool Wharf | Captain, Flick always counts the stars in that paw print before bed. Wait. Where did the stars go? Let’s wake the tide machines and find out! |
| [34](../godot/assets/audio/pip/34.mp3) | Tidepool Wharf | The sea is ticking again! Bit, get off that wheel! Oh, he’s spotted something shiny out on Gear Reef. |
| [35](../godot/assets/audio/pip/35.mp3) | Gear Reef | There! A flash of silver between the coral and the cogs. Can we turn that enormous wheel and get a closer look? |
| [36](../godot/assets/audio/pip/36.mp3) | Gear Reef | It’s a scrap of silver paper! See those little folds? Something made of paper just sailed towards Storm Spire. |
| [37](../godot/assets/audio/pip/37.mp3) | Storm Spire | Storm Spire! A lighthouse that runs on seawater. Let’s get a beam across those waves before our mystery sails away. |
| [38](../godot/assets/audio/pip/38.mp3) | Storm Spire | A silver paper boat! And a leaf stamped on the sail. I know that seal, Captain. Someone at the Living Library sent this! |
| [39](../godot/assets/audio/pip/39.mp3) | Canopy Bridge | Captain, the silver boat led us to a library in the treetops. The books have wings! Maybe one of them knows why our stars went out. |
| [40](../godot/assets/audio/pip/40.mp3) | Canopy Bridge | Those flapping books were trying to warn us. Their pages fell into the Ink River! Bit, bring the biggest net we’ve got. |
| [41](../godot/assets/audio/pip/41.mp3) | Ink River | Look at all that purple ink! If we rescue those pages, we can piece together what happened on the night the sky went dark. |
| [42](../godot/assets/audio/pip/42.mp3) | Ink River | The pages all mention Wick, the keeper of the lanterns. And now the doors of the Starlight Archive are opening. Hello? Wick? |
| [43](../godot/assets/audio/pip/43.mp3) | Starlight Archive | The whole sky fits inside this room! Someone’s curled up under the star map. I can see a copper foot and a little leaf poking out. |
| [44](../godot/assets/audio/pip/44.mp3) | Starlight Archive | Wick wanted the baby moon moths to see their way home! With all those lights, they kept getting lost. Let’s build them one gentle lantern. |
| [45](../godot/assets/audio/pip/45.mp3) | Sunforge | Captain, the moon moths need one soft light to follow home. Wick has a plan. We’re building a lantern in the heart of a tiny sun! |
| [46](../godot/assets/audio/pip/46.mp3) | Sunforge | We did it! A little drop of sunshine in a jar. Now, how do we get that glow round a mountain? Bit, are those mirrors? |
| [47](../godot/assets/audio/pip/47.mp3) | Mirror Vale | Mirror Vale! A hundred copies of my tail and every single one needs a brush. Let’s bounce our light round the mountain to the Aurora Gate. |
| [48](../godot/assets/audio/pip/48.mp3) | Mirror Vale | Look, our beam made it all the way to the gate! Flick’s family can see it too. They’re coming to help! |
| [49](../godot/assets/audio/pip/49.mp3) | Aurora Gate | I can hear tiny wings, Captain! Let’s guide every last moth through the Aurora Gate. Then Wick can turn the sky back on. |
| [50](../godot/assets/audio/pip/50.mp3) | Aurora Gate | Every wing is home! The moths are tracing that paw print in the stars. Flick’s counting again. One, two… Fast asleep. Goodnight, Captain Lucian. |

## Word Works

The Dock chief opens the broadcast. Pip handles the next five messages. The six cues use a new Sound recording, split and levelled for the same dialogue bus as the voyages.

| Cue | Speaker | Line |
|---|---|---|
| [51](../godot/assets/audio/pip/51.mp3) | Dock chief | Captain Lucian, six stations are trying to reach us! Bit’s radio keeps chopping up their words. |
| [52](../godot/assets/audio/pip/52.mp3) | Pip | That parcel was empty, but listen! I can hear a tiny bell all the way from Gear Reef. |
| [53](../godot/assets/audio/pip/53.mp3) | Pip | A bell for a door? Hang on. There’s a picture coming through, one little dot at a time. |
| [54](../godot/assets/audio/pip/54.mp3) | Pip | Two pointy ears! Could this be a message for me? Let’s ask the voices in Echo Caves. |
| [55](../godot/assets/audio/pip/55.mp3) | Pip | Metal paws and pointy ears. It’s Bit! Quick, Captain, help me put the surprise on air! |
| [56](../godot/assets/audio/pip/56.mp3) | Pip | Every crew you helped wants to thank you, Bit. Captain Lucian, the fireworks are all yours! |

## The Clubhouse

Pip narrates Flick’s journey, introduces Star Haven, and brings Lucian to meet Nori. The train opening begins at the title after trimming an unclear first word. The on-screen heading identifies Flick.

| Cue | Place | Line |
|---|---|---|
| [57](../godot/assets/audio/pip/57.mp3) | Cloudline Express | Cloudline Express! He’s got a train, a whistle and a very smart hat. But no track! |
| [58](../godot/assets/audio/pip/58.mp3) | Cloudline Express | A ticket just blew in through the window. It says, pick up the first star at Blossom Falls. Who sent it? |
| [59](../godot/assets/audio/pip/59.mp3) | Cloudline Express | A second ticket! It’s covered in glitter, and it smells of cinnamon. I know that smell! |
| [60](../godot/assets/audio/pip/60.mp3) | Cloudline Express | Look! That cloud has a tail. And wings. Flick, do you think your family’s planning something? |
| [61](../godot/assets/audio/pip/61.mp3) | Cloudline Express | A whole train full of birthday buns! One for every friend we’ve made. Happy birthday, Flick! |
| [62](../godot/assets/audio/pip/62.mp3) | Star Haven | Welcome to Star Haven, Captain Lucian. Our friends have been camping in my ship. Shall we build them a home? |
| [63](../godot/assets/audio/pip/63.mp3) | Star Freight | That’s Nori, the sky whale! She’s still asleep. Let’s get the cargo balanced before she wakes up. |

## The puppet theatre

Each of the [18 original scripts](../godot/theatre/scripts.gd) has nine [recorded lines](../godot/assets/audio/plays/). The first introduces the scene. The next six perform both options for each of three action words. The last two close the story. File names start with the friend number from 00 to 17, then the line number from 0 to 8. OpenAI Sound generated the performances for this game in separate sessions, so the narrator can sound different between stories. The game plays the matching line during a preview, a choice and the final performance. The 162 clips total approximately 9 minutes 39 seconds.

## Spelling by ear and by eye

In **Build with Pip → Sound-alikes**, **Spell** plays a short example in context followed by the letter names. Compare [see](../godot/assets/audio/words/see.mp3) and [sea](../godot/assets/audio/words/sea.mp3). The [32 original recordings](../godot/assets/audio/words/) were made with OpenAI Sound. Seven spellings needed edits using speech from those recordings. The final clips were checked by listening and matching against the printed letters. The [timing table](../godot/puzzles/pip/spell/cues.json) follows playback in seconds, with a separate cue for the apostrophe in *they’re*. Update and listen to both the recording and the highlights after an edit.

## Reading a puzzle aloud

With **Crew voices** on, **Read to me** plays the saved question and instruction. Press the same button to stop. Listening and replaying leave the player’s independent credit intact. **Example** opens Pip’s worked example and records a request for help.

**Automatic reading** is off by default. Switch it on in **Settings** to start with the full question. The speaker button repeats the short instruction. On cards with a **Charge** button, the narrator reads the full question on entry and replay so the player hears the target. The three counting tutorials time the lights to the spoken counts. All platforms use the bundled recordings. The game doesn’t use a microphone.

### Which voice does what

Pip gives short instructions, models a strategy and demonstrates sounds. These are [224 new Sound recordings](../godot/assets/audio/lessons/), in addition to the earlier cast and spelling clips. Performances were recorded in batches and trimmed by hand. The character can sound slightly different between sessions.

A second narrator reads the changing text. The recordings were made offline with Kokoro-82M, using the British English voice `bm_george`. The [indexed recordings](../godot/data/readings.json) include full English passages, reusable maths sentences, hints, explanations, completed spelling messages, place-value steps and Sky Mail dialogue. The game uses saved audio on Windows, Linux and the web. It has no speech model or device speech dependency at runtime. See [production and editing](../game-tools/narration/README.md).

| Try this | Expected behaviour |
| --- | --- |
| Open a puzzle and listen | A short instruction plays. **Read to me** reads the story and question. A missing word is “blank”. The player still chooses among the visible options or tiles. |
| Open **Example** | Follow one example with its transcript. Use the other buttons to rehear the instruction or strategy. Sixteen English skill groups share recordings and add a more specific written example. That extra text is silent. |
| Ask for a hint | When the displayed hint matches the recorded line, listen to its wording and replay it from the footer. A miss can prompt a shorter coaching cue. Some changing clock hints, order corrections and rescues have different wording and remain visual. |
| Build a word | Compare the sounds, then spell each candidate. Once the word is complete, **Read it back** speaks the filled sentence. Writing both words hides the completed reading until the activity is over. |
| Solve | Play the explanation with the speaker beside it. With automatic reading on, it starts straight away. **See why** can revisit the model without changing the solved attempt. |
| Change activity | A new line, pause or exit interrupts the previous recording. **Crew voices** can be turned off separately from the other sounds. The text, models and feedback are still available. |

### What changed after the simulated playthroughs

Two AI reviewers used the running game under separate profiles. One played a nine-year-old trying the place-value activity at station 31. After a miss, a general instruction left the quantities unclear. The updated activity keeps a gold pointer on the suggested move and says which hundreds, tens or ones to change. Replaying a recorded printed hint repeats the numbers. A final check asks the learner to put the parts back together.

The second reviewer took an educator's perspective on station 111. Reading “blank” was useful before choosing between *see* and *sea*, but confusing once the child had built *see*. The completed line now reads “Can I see your wing?” The child can compare S E E and S E A, try building the word before a further rescue, and write both in a different context.

These are usability observations from simulations. They provide no evidence of improved reading or retention in children. A useful follow-up is to offer a different sentence later with automatic help off and listen for the meaning clue the child uses. See [the visual teaching notes](visual-learning.md).
