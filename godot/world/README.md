# On foot with Pip and Bit

## Design

For Lucian, age nine, the primary skill during the island walk is navigating to a story problem and seeing the effect of solving it. Do not assume platforming skill. Keep routes readable without written instructions, offer options for independent exploration and support a player who wants to go directly to the next problem.

A leg starts at a landing site. Follow the first gold beacon to activate a station. A correct solution changes the island itself. A bridge reaches a new area or a path lights up. The last station restores the local landmark. Leave space beside the main path for collecting optional sparks and discovering the special object for each place. The number of decorative objects has no bearing on the problem or answer.

On the three visits to Skygrove the final machine launches a rocket, focuses a telescope, then rescues Sunny. The player can see which job they have just done. A trail of light connects the paw to the machine, Bit describes the change and a bridge rises. Repeat visits to a location use a different sequence of machines. The key reveals, including meeting Flick’s family and discovering the paper boat, wait for their own missions. The final job in each adventure draws a picture in the stars.

- The learner designer's check is whether cause and effect stay visible after a solution.
- The pedagogical check is whether support remains available without affecting rewards or future access.
- The story check is whether later themes are recognisable from their landmarks and local objects.
- The visual check is whether a player can distinguish Pip, the next usable beacon and the path at normal play size.
- For a careful builder, offer safe edges and repeatable jumps. For a fast player, give space to glide and look for secrets. These are design assumptions for testing.

## Scene boundary

The scene is created from GDScript. The host calls `configure` before adding the node and owns the pause menu, puzzle interface, persistence and sound. Puzzle feedback returns through `solve()`. Objects are built from procedural meshes and grouped into local batches for rendering. Smoke scripts live in `test/`.

The island kit in `assembly.gd` merges small shapes into a single mesh per moving part. Larger collections of identical shapes use MultiMesh. This trades a short assembly step when the island opens for fewer draw calls throughout the walk.

`attractions.gd` pairs each of the 54 missions with its three props. The location, leg and station indices come from the host, so the sequence and the restored machines agree with a saved bookmark. The messages in `discovery.gd` never supply a puzzle answer. `relay.gd` handles the visible transfer of power and the optional catch game. `finale.gd` draws constellations with two shared meshes. These effects use the existing effects channel and respect Less motion.

## Playing a route

- Tap the ground to move. Tap a gold paw to approach and use its station. The Guide me button, E, Enter and the controller's west face button do the same thing from anywhere on the island.
- Move with WASD, the arrow keys, the left stick or the directional pad. With assist on, holding forward steers over the bridge and stops near the gold paw. Diagonal and sideways movement remain free.
- Space, the south face button or the on-screen Jump button launch Pip. Hold the button while falling to open the wings. A second tap in mid-air also works.
- A jump near an open bridge catches an updraft. Tapping a winged blue ring glides to the next island and stops within reach of its station. Explore freely or choose Use station to continue. Both routes collect the ground trail. Each airborne ring is worth one extra spark.
- A yellow spring pad launches Pip towards a five-spark prism. Tap a pink heart or approach its owner to meet a new friend. Unmet friends wait on each new island. The crew screen also links directly to the right island.
- Play catch with Bit by walking up to a landmark, tapping it, pressing F or pressing the north face button on a controller. A comet, biscuit, letter, bubble, paper plane or moth heads towards Bit. Tap the toy in flight or press the button again for another pass. Bit always makes the catch and counts any extra passes. Less motion hands the toy straight to Bit. This play is optional, with no points, time limit or change to the story bookmark.

## Persistence

The host passes the zero-based episode, zone, leg and station index in the configuration dictionary. Save each local pickup ID once per leg. The IDs for companions remain the same on every visit to a location. The host can restore a question by passing `at_console` and calling `open()` immediately after adding the scene. The controller freezes while a question is open. Calling `solve()` updates the landmark, reveals the next route, and eventually emits `finished`.

## Verification

Run the following from the repository root with Godot 4.8.

```sh
godot --headless --path godot --script res://world/test/traversal.gd
godot --headless --path godot --script res://crew/test/roster.gd
```

The traversal test drives the controller in fixed steps, including simulated keyboard and controller input, tap targets, returns from questions, all 54 routes and navigation back from the island edges. The roster test checks all 18 selections, direct trips, equipping, resting and focus neighbours. To capture roster screenshots, run the second command with a display, omit `--headless` and append `--` followed by an existing absolute output directory.

To inspect an island on a display, use the album script with an existing scratch folder. It logs scene creation time, node count, draw calls and primitives alongside the images. The optional pair of numbers selects the first and last trip, counting from one. Add `--finales` to see only the six closing trips, `--reduced` to check Less motion or `--detailed` to force the detailed meshes and shaders on a software renderer.

```sh
godot --path godot --fixed-fps 30 --script res://world/test/album.gd -- /tmp/album 1 54 --finales
```
