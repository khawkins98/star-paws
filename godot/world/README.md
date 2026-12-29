# On foot with Pip and Bit

## Design

For Lucian, age nine, the primary skill during the island walk is navigating to a story problem and seeing the effect of solving it. Do not assume platforming skill. Keep routes readable without written instructions, offer options for independent exploration and support a player who wants to go directly to the next problem.

A leg starts at a landing site. Follow the first gold beacon to activate a station. A correct solution changes the island itself. A bridge reaches a new area or a path lights up. The last station restores the local landmark. Leave space beside the main path for collecting optional sparks and discovering the special object for each place. The number of decorative objects has no bearing on the problem or answer.

- The learner designer's check is whether cause and effect stay visible after a solution.
- The pedagogical check is whether support remains available without affecting rewards or future access.
- The story check is whether later themes are recognisable from their landmarks and local objects.
- The visual check is whether a player can distinguish Pip, the next usable beacon and the path at normal play size.
- For a careful builder, offer safe edges and repeatable jumps. For a fast player, give space to glide and look for secrets. These are design assumptions for testing.

## Scene boundary

The scene is created from GDScript. The host calls `configure` before adding the node and owns the pause menu, puzzle interface, persistence and sound. Puzzle feedback returns through `solve()`. Objects are built from procedural meshes and grouped into local batches for rendering. Smoke scripts live in `test/`.

## Playing a route

- Tap the ground to move. Tap a gold paw to approach and use its station. The Guide me button, E, Enter and the controller's west face button do the same thing from anywhere on the island.
- Move with WASD, the arrow keys, the left stick or the directional pad. With assist on, holding forward steers over the bridge and stops near the gold paw. Diagonal and sideways movement remain free.
- Space, the south face button or the on-screen Jump button launch Pip. Hold the button while falling to open the wings. A second tap in mid-air also works.
- A jump near an open bridge catches an updraft. Tapping a winged blue ring glides to the next island and stops within reach of its station. Explore freely or choose Use station to continue. Both routes collect the ground trail. Each airborne ring is worth one extra spark.
- A yellow spring pad launches Pip towards a five-spark prism. Tap a pink heart or approach its owner to meet a new friend. Unmet friends wait on each new island. The crew screen also links directly to the right island.

## Persistence

The host passes the zero-based episode, zone, leg and station index in the configuration dictionary. Save each local pickup ID once per leg. The IDs for companions remain the same on every visit to a location. The host can restore a question by passing `at_console` and calling `open()` immediately after adding the scene. The controller freezes while a question is open. Calling `solve()` updates the landmark, reveals the next route, and eventually emits `finished`.

## Verification

Run the following from the repository root with Godot 4.8.

```sh
godot --headless --path godot --script res://world/test/traversal.gd
godot --headless --path godot --script res://crew/test/roster.gd
```

The traversal test drives the controller in fixed steps, including simulated keyboard and controller input, tap targets, returns from questions, all 54 routes and navigation back from the island edges. The roster test checks all 18 selections, direct trips, equipping, resting and focus neighbours. To capture roster screenshots, run the second command with a display, omit `--headless` and append `--` followed by an existing absolute output directory.
