# A fresh case for Captain Lucian

## Brief

Lucian has just turned nine and likes solving mysteries. A radio demo gives him a safe way to practise. Sending back that same line can show recall. To see whether he can use the idea again, offer him a **new situation that needs the same reading move**. Keep the existing setting, dialogue, art, station name, reward and route through the adventure.

A reader who can follow a short spoken or written sentence can start here. These are optional alternatives for existing stations. There is no timer, streak or extra gate. Some readers may remember the right button or the first story. Others may match one word and overlook who did what, take an interesting detail as proof, or drop a small word when building a message.

Use the same routine across stations. Read the question first. Mark the words that matter in Bit’s message. Use each possible answer in the line, or build the sentence aloud. Check the choice against **all** the clues. When two things matter, check them one at a time. The existing lesson or demo models the idea. Each station gets two additional short messages with their own evidence, cue for a next move, worked reason and consequence. Hints remain available. Keeping correctly placed pieces during repair reduces the cost of experimenting.

| Stations | Story job | Reading move and support | What changes |
| --- | --- | --- | --- |
| 54–62 | Track the forest caller and repair the radio | Locate a detail, use context and grammar, build reports, questions and a request. Mark the evidence on the radio. | A destination emerges from broken clues. |
| 63–71 | Help a shy caller in Echo Caves | Match two clues, edit Bit’s log and test ideas. Ask which observation could settle the question. | The caller feels safe enough to answer. |
| 72–80 | Find Flick’s family from Frostfall | Compare a description with the badge, work with word endings, feelings and punctuation. Check a whole code. | A polite landing message brings the family home. |
| 108–116 | Help a book on Canopy Bridge | Interpret a sign, direct a landing, follow pronouns. Say the sentence with the noun back in place. | The ink trail leads to the river. |
| 117–125 | Rescue pages from Ink River | Sequence actions, repair the log and compare two witnesses. Sort evidence from guesses. | The way to the keeper opens. |
| 126–134 | Interview Wick at the Starlight Archive | Punctuate a recorded voice and infer causes and motives. Compare a theory with the record. | The crew sees why one gentle lamp matters. |
| 135, 137, 138, 142 | Build and test the lantern at Sunforge | Check two conditions, choose exact actions and use time clues. Trace one step at a time. | The lamp gives a gentle light. |
| 144, 148, 150 | Turn the mirrors in Mirror Vale | Follow a sign, restore a meaning and sequence two reports. Look for an event in common. | One beam reaches the gate. |
| 153, 155, 157, 160, 161 | Help the last moths through Aurora Gate | Find a synonym, invite the moths, notice an exception and verify two reports before giving a command. | The whole family is safe. The paw print returns to the sky. |

## Review before writing

The learning designer’s priority is to change the evidence while keeping the assessed skill. The teaching risk is adding a second unfamiliar skill to make a question feel different. Keep each instruction short. The story editor's constraint is continuity with both the station before it and the outcome after it. Use the existing portrait and clue marker to guide attention. No new artwork or save data is needed.

In a simulated careful reader walkthrough, an example with two clues needs a hint that splits the work in two. In a simulated fast reader walkthrough, an implausible choice can turn a puzzle into a guessing game. Give each tempting alternative a reason to exist. These are design checks, without direct observation of children.

## Grown-up note

After the story payoff, ask “Which words helped you decide?” or “How did you check the order?” Accept pointing, acting it out or explaining aloud. A correct answer on a new message with a reason is better evidence of transfer than speed. Distinguish an independent answer, a strategy such as marking the passage, a hint and a guided repair. If a reader needs the repair, model the idea again and offer a different example later.

## Cards and checks

The two cases for each numeric station ID come from [english.mjs](english.mjs). Their [adult key](answers.mjs) records complete answers in the same order. For an assembly, the key gives the finished message. Arrows separate whole jobs at stations 119 and 142. Other subjects receive an empty array. The compiler appends the two cases after the original variants. The game shuffles the buttons on screen.

Run from the repository root with a compiled atlas and imported Godot project.

```sh
node --test game-tools/transfer/english.test.mjs
node game-tools/transfer/layout.mjs
```

The first command checks 96 choice cards and 36 assembly cards. It compares all 576 button layouts and 2,298 tile sequences to the written key. It checks the interaction type, bounds, strings, repeated wording, source data and compiled copies. This verifies which inputs the game accepts. Judging whether another answer could make sense in English also needs an editorial read.

The second command uses Godot 4.8 on the path or the executable in `GODOT_EXE`. It puts each case into the real station in memory. It marks a word, checks rendered sizes, tries both distractors or reverses the order, asks for help and solves the case. On X11, pass an absolute path to an existing output directory after the command to render five example screenshots.

## Editorial review

- A clue test that only repeated the first example’s sock was replaced with a light-and-dark experiment. Lucian can disprove Pip’s idea with one observation.
- Where several reports are present, questions now specify what both witnesses saw, which event came first or which came between two others.
- Matching a cosy blanket to a synonym now means choosing between three soft things. The reader needs the describing word.
- The two reports about Wick’s feet and leaf keep the action under the map. The final signal leads into Flick counting the stars.
- These checks cover copy, input and rendering. Whether Lucian can transfer a skill independently is a question for a real play session.
