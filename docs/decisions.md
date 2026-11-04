# Decisions log

Why things are the way they are. Newest first. Design-level changes belong in `design.md`; this is for build-time choices, placeholder values, and known shortcuts.

## 2026-11-04

- *Input actions added: `dodge` (Space), `tool` (K), `notebook` (Tab), `pause` (Esc).* Nothing uses them yet; they exist so later systems bind to named actions from the start. `tool` is the generic item slot (lantern, later sling), separate from `staff` (J). Keyboard only for now; gamepad bindings come later.

- *Schedule locations are plain `Vector2` positions for now.* Fast to build and test in one room. Known limitation: positions are room-specific, so they will not survive the move to a real town. Likely replacement: named markers looked up by the room. Revisit when building the town.
- *Schedules may leave periods out.* An NPC with no entry for the current period stays where it is.
- *NPCs snap to their scheduled spot on load, then walk on later changes.* So the world is already in the right state when a scene starts, and resting still shows people walking.
- *NPC movement is a straight line, no pathfinding.* Test waypoints are chosen to avoid obstacles. Revisit with `NavigationAgent2D` when the town has real layout.
- *`GameClock` emits `day_changed` before `time_of_day_changed`.* Listeners then never see a half-updated clock.
- *Clock tick is 30 real seconds per period.* Deliberately short for testing. The real value waits until we know how long a schedule needs to feel lived-in.
- *The `rest` key (Shift) calls `GameClock.rest()` from `player.gd`.* Temporary. Resting moves to benches, campfires and beds later. Shift is also a poor long-term binding.
- *`GameClock` is a script-only autoload.* Its exports cannot be edited in the Inspector, only live in the Remote tab. Make it a scene if that gets annoying.
- *Player has a separate `deceleration` export.* So a snappy stop does not force a snappy start.
- *Player collision box is the full 12x12 body.* Top-down games often use a feet-only box. Revisit with real art.
- *The test room is exactly the viewport size (640x360), so there is no camera.* Keeps the screen-by-screen vs. scrolling decision open.
