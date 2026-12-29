# Bit’s wing workshop

Lucian can build ships, repair Bit’s missing wing blocks and fly the results. The aim is to stay in the same row and count the same number of squares from the middle. Reading numbers and counting up to three are enough to get started.

## Design review

- Learning design. Keep a complete example on the board, then vary the missing set from three to five to seven blocks. Only the right wing needs repairing. Later ships introduce gaps in the nose and tail, different distances and several rows to compare.
- Teaching. A simulated pilot went straight to an already completed pair. Say that the example is finished and guide the first move to a real gap. Label the rows and middle column. Leave the left wing intact, so the model stays available.
- Story. Bit has lost some wing blocks and needs the pilot to rebuild the ship. Show each repair on the ship and add the finished craft to the fleet.
- Art. The board faces the same way as the ship seen from behind. Identical marks on matching block materials make the task work across paint choices.
- Simulated careful builder. An accidental tap leaves the model intact and prompts the pilot to check the row. Free edits need undo. Explain automatic saving and make switching ships safe for existing designs.
- Simulated fast detective. Show the first target on the first ship. Later hints identify one pair at a time on request. Completing a repair must require choosing positions on the grid.

Keep puzzles untimed and copy the matching material automatically on a correct tap. This keeps attention on reflection. Show the pilot how to compare one pair, keep help optional and preserve an existing custom design when a repaired ship is selected.

## Answer key

Rows and columns start at 1. The middle is column 4. Every pattern keeps the cabin and engine blocks in place.

| Pattern | Missing positions |
| --- | --- |
| 1 · Sunbird | Row 5, columns 5, 6, 7 |
| 2 · Arrow | Row 4, columns 5, 6. Row 5, columns 5, 6, 7 |
| 3 · Manta | Row 3, columns 5, 6. Row 4, columns 5, 6, 7. Row 5, columns 5, 7 |
| 4 · Kite | Row 3, column 7. Row 4, column 6. Row 5, column 5. Row 6, column 5 |
| 5 · Stingray | Row 1, column 5. Row 2, column 6. Row 3, columns 5, 7. Row 4, column 6. Row 5, column 6 |
| 6 · Firefly | Row 1, column 7. Row 2, column 5. Row 3, column 7. Row 4, column 5. Row 5, columns 6, 7. Row 6, column 5 |
| 7 · Lobster | Row 1, columns 5, 7. Row 2, column 6. Row 3, column 5. Row 4, column 6. Row 5, column 6. Row 6, column 7 |
| 8 · Dragon | Row 2, column 7. Row 3, column 6. Row 4, columns 5, 6, 7. Row 5, columns 5, 6. Row 6, column 5 |
| 9 · Phoenix | Row 2, columns 5, 7. Row 3, columns 6, 7. Row 4, column 6. Row 5, columns 5, 6. Row 6, columns 5, 7 |

A grown-up can point to a complete pair and ask “How far is each block from the middle?” After a repair, try turning Mirror off and ask “How would you make a pair by hand?” Notice whether the pilot checks the same row as well as the distance.

## Checks

Use the hangar smoke test to compare every puzzle with the key. Check that retries preserve the board, each hint targets a gap, every repair earns five sparks once and all solved ships have matching wings. Try equipping a repair, changing its paint and reloading the fleet after a JSON round trip. The original, its paint and each repair must still be selectable. Make a copy and a new ship. Confirm that edits and undo stay on the selected ship and that a pilot without disk access sees a temporary save notice.
