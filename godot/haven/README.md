# Star Haven

## Brief

Pip and Bit have found a tiny green island between voyages. The friends they bring home need somewhere to live, play and meet. Captain Lucian gets to build that place, walk across it and see the crew use it. The island belongs to the player even before any friends have joined.

The intended player has just turned nine, enjoys constructing worlds and gets frustrated by repeated failure. The first interaction should make something visible in the world. Start with a useful kit, let the player try ideas in any order and keep undo within reach. A lifetime spark total unlocks extra toys. Nothing costs sparks.

## Play

- Build in a square plot on a floating island. Place a single piece, paint a line of paths, stack blocks, turn a cottage, change colours or move the camera. Lift a block a layer at a time to span a gap.
- Visit the same space on foot as Pip. Jump onto a creation, try a spring, talk to a friend or throw a ball for the crew. Bit can play when Lucian is still looking for his first island friend.
- Return to the island in daylight or under the stars. Keep the main village, each separate project, their edit histories and earned rewards with the local profile. No project replaces the village. Never clear a plot automatically.
- Use touch, mouse, keyboard or a controller. Large visible controls support the main actions. Keep the grid clear of the toolbars, show the selected piece in place before building and make an accidental edit reversible.

## Optional building projects

The learning promise is to read a spatial model and turn it into a working build. Start from familiar building and counting. Model one move, point out what repeats or stays equal, then let the child choose the next space. The project keeps its example visible. Guide marks and a demonstration are available without losing a reward. Every project can be visited, left unfinished and returned to later.

| Crew request | What to notice | Model and completion check | What changes |
| --- | --- | --- | --- |
| Lantern walk | The smallest repeating part | Continue a pair of different colours until six path stones alternate | The arrivals team has a path home |
| Party floor | Area in equal rows | Three rows of four tiles cover twelve squares | Bit can invite everyone to dance |
| Twin towers | Comparing heights | Raise the shorter tower to match a three-block tower | The lookout team can see over both walls |
| Moon gate | Position in three dimensions | Build two supports and a lintel, leaving a clear opening | Pip can pass under the arch |
| Mirror garden | Equal distances from a line | Match each plant with one across a central path | The crew sees the same garden on both sides |
| Sky steps | One more in each column | Build four towers with heights one to four | Pip can climb to the top |
| Picnic lights | Boundary and corners | Light the outside of a four-by-four square, counting each corner once | A ring shines around the picnic space |
| Star dance | Reusing an alternating pattern | Make a three-by-three checkerboard that alternates both ways | Friends have a dance floor for the night sky |

Celebrate the last placement with a character response and a visible change. The reward belongs to the project permanently, even after undo. A grown-up can ask “Which part did you repeat?” or “How could you check that without starting again?” Watch for counting edge pieces instead of covering an area, counting corners twice, or copying a shape without reversing it. Try one row, one matched pair or one layer together. No speed target is needed.

### Play inside a finished project

Choose **Try it!** after finishing a model. On the Party floor, choose Hop, Robot, Spin or Shuffle for Pip and Bit. Watch four new lights come on with each row. The total goes from 4 to 8 to 12. On Star dance the five blue tiles and four pink tiles light up in groups. **Replay** performs the last four moves in order. Try making a repeating pair with the dancers too. Gentle motion shows a pose for each move and lights the whole floor at once.

The other six projects each have a star trail. Run to any star or tap it to send Pip there. **Guide me** takes Pip to the next star, one at a time. Light the pairs on Lantern walk, hang flags between the Twin towers or above the Moon gate, find matching butterflies in Mirror garden, light a marker on each of the Sky steps, and put rings around the Picnic lights in four groups of three. Try the picnic at night to see the rings glow.

**Again** restarts a trail. Nothing is timed. These walks and dance sequences last for the visit. They leave the saved build and spark balance untouched.

## Review and verification

- The builder should be able to explore before reading an instruction. A child who prefers support should find a clear example, a next move and an easy way back to free play.
- Verify unit counts, symmetry and traversal through the gate in the 3D view. Decorative items sit outside the plot used for counting.
- Check keyboard, touch and controller input, saves, repeated undo and redo, interrupted projects, revisits, reduced motion and first-time play without friends. Check the same tasks at normal play size on the rendered scene.

## Playing the finished village

There are 11 by 11 squares and six building layers. Nineteen pieces are available at the start. The fountain, mill, rocket, telescope and carousel unlock at 20, 45, 75, 115 and 160 lifetime sparks. Each project awards 10 sparks once and adds a light to the village dock. Rebuilding an old project keeps the award.

Tap a cottage, tent, tower, mill or roof during a visit to choose a resident. A roof lets Pip move into a house made from individual blocks. The sign shows the resident. Anyone can move house, including Pip and Bit before the first rescue. Erasing a building hides the sign. Bringing the house back also brings back its resident unless they have since moved.

| Action | Touch or mouse | Keyboard | Controller |
| --- | --- | --- | --- |
| Move the cursor or walk | Tap a square | WASD | Left stick |
| Place one piece | Drag from the tray, or tap a piece then a square | Space | X |
| Paint a row | Drag across the grass | Move and build | Move and build |
| Choose a tool | Tap a tray button | Tab and Enter | D-pad and A |
| Undo and redo | Arrows on the left | Z and Y | Y to undo, choose the arrow to redo |
| Turn the camera | Arrows on the right | Q and E | Shoulder buttons |
| Turn a piece | Turn piece | R | Choose Turn piece |
| Change layers | Plus or minus on the left | Page Up or Page Down | Choose a layer button |
| Visit or build | Visit or Build | V | Press right stick |
| Jump or glide | Tap or hold Jump | Tap or hold Space | Tap or hold left stick |
| Try a toy or nearby home | Tap the object | X | X |
| Fetch | Fetch, then tap a spot | F, then X | Y, then X |
| Dance | Dance or tap Bit | B | Choose Dance |
| Follow the trail | Tap a star or Guide me | G | Choose Guide me |
| Return | Back or Home | Escape | B |

A lifted piece snaps to a square with a see-through preview. Drop it to build. Drop it outside the grid or press Escape while holding it to cancel. The selected paint and turn carry over when you pull another copy from the tray.

Zoom with the camera buttons or mouse wheel. Pan with the right mouse button. Tap Centre or press C to recover the full view. Each island keeps its last 48 building strokes, including drag strokes, with the local profile. The profile also stores each island’s residents, the current project, completed projects and the time of day. If saving is unavailable the header reads **Session only**.

## Running the checks

From the imported Godot project directory, run `godot --headless --script res://haven/test/checks.gd`. For a rendered run, supply an existing output directory after `--` as in `godot --script res://haven/test/checks.gd -- /tmp/haven-shots`. The latter writes PNG captures. Both variants instantiate the shipping scene with in-memory fixtures. Neither writes to the player’s save.

The checks exercise generated mouse, keyboard, controller-button and screen-touch events, dragging from the tray, recovery after a wrong tile, the path under the gate, eight project rewards, JSON persistence and a full 726-cell village. They also play all six star trails and both dance stages, check the framing of each star from four camera angles and replay a custom dance. The touch checks use Godot’s touch-to-mouse translation. Hardware controller and tablet feel require a device playtest.
