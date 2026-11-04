# Decisions log

Why things are the way they are. Newest first. Design-level changes belong in `design.md`; this is for build-time choices, placeholder values, and known shortcuts.

## 2026-11-04

- *Stand-in art: Kenney Tiny Town and Tiny Dungeon (CC0), in `assets/art/`.* Only the packed 16x16 tilemaps are kept, plus each pack's licence. The palette is Endesga 32 (in `assets/palettes/` with its hex values). Apollo was considered and removed: 32 colours is a tighter limit, and the constraint should give the game more charm. Kenney's art has its own colours and dark outlines, so recolouring to a palette is a later step, only if the clash bothers us.
- *Placeholders resized to the 16px grid, rooms are 640x336 plus a 24px HUD strip.* Player box is 16x16 (collision still 12x12), walls are one tile thick, props and spawns sit on tile centres or edges, and `room_shell` gained a dark `HudStrip` at the bottom. The hook-room chasm widened from 28 to 32px (two tiles) and its lane to 32px tall. The clock label sits right-aligned in the strip. Villager and dummy are 16x16 boxes (collisions 12 and 14), the hook post is 16x16, the plank is 48x32 to fill the lane, and the villager's route sits on tile centres. Pixel snapping is on in project settings.
- *Pixel scale: keep 640x360, 16px tiles and sprites.* 16px doesn't divide 360 evenly (22.5 rows), so a room is 40x21 tiles (640x336) with a 24px strip for the HUD. Characters are 16x16 sprites with a ~12x12 collision box. Chosen over 480x270 and 320x180 because most free packs are 16px, nothing needs retuning, and it scales evenly to 720p, 1080p, 1440p and 4K.
- *Palette: hybrid, starting with Endesga 32.* Adopt an existing free palette now and recolour CC0 packs to it. Own town and drowned colour ramps may come later. Needs solid mid-values because `CanvasModulate` darkness is a multiplier.
- *Shape-only feel pass: facing marker, swing arc, screen shake, dust.* Added so feel can be judged before art exists. The marker is a white triangle 10px out from the centre; the pole sweeps `swing_arc_degrees` (100) around the player during the active phase; hits shake the screen `hit_shake` (2px, 0.12s) after the hit-stop ends; dust puffs while moving faster than 20px/s. The arc is visual only: the hitbox is unchanged. All of it is throwaway and gets replaced by real art.
- *`ScreenShake` is an autoload that shifts the canvas when there is no camera.* There is no camera yet (style undecided). A future camera should read `ScreenShake.offset` and apply it itself. UI on CanvasLayers does not shake.
- *One staff button, two verbs: J hooks if a hook point is lined up 32px to 72px ahead, otherwise it strikes.* Chosen over a held modifier to honour the "one button" pillar. Known limit: a hook point far ahead beats a dummy or animal close but off to the side of the line. It also won't scale to vault, brace and probe; those will need their own contextual rules or inputs.
- *The hook is the staff's own tip, not a grapple, and it pulls things, never the player.* Reach is 72px at most (about a staff-length), drawn as a thick staff-coloured pole. Two earlier versions were wrong and were replaced the same day: a long-range grapple, then a short lunge that still carried the player across. Pulling the player reads as a grappling hook; pulling a plank or crate does not, and fits the design doc (levers, crates). Hooking from a far-away fixed anchor (rails, ledges) may return later for climbing; see `ideas.md`.
- *Open question: does a jump exist?* If it does, hook gaps must be wider than a jump clears. If not, hook and the staff's vault (see `design.md`) overlap and need telling apart. Decide before building vault.
- *The plank reaches its gap through a `bridged` signal, wired in the room.* A node-reference export (`@export var gap: Gap`) was tried first and showed up empty in the Inspector, so the plank slid but the lane never opened. A signal connection is also what the project rules prefer, and it loads reliably.
- *The plank slides one way and stays bridged.* Hooking it from the wrong side does nothing. It cannot be retrieved, because pulling it back could strand the player on a re-solidified gap. Retrieval is a puzzle idea for later.
- *Hook targeting is geometry, not physics.* Points join a group; the hook checks "how far ahead" and "how far off the line". Reliable on the frame of the button press.
- *The hook only reports.* A `HookPoint` emits `hooked(toward)` and its owner decides what that means, same pattern as `Hurtbox` and `Interactable`. `drag_time` lives on the point so the staff's animation and the thing's own movement stay in step.
- *Gaps are a physics layer (4, "gap") that blocks the player.* A `Gap` has a `BridgeSlot` shape; bridging disables only that shape, so a bridge opens one lane and not the whole chasm. NPCs and dummies ignore gaps for now.
- *Added `room_shell.tscn` (floor and four walls, 640x360).* New rooms start from it instead of copying walls a fourth time. `test_room` and `dark_room` now use it too (migrated the same day). Side effect: `dark_room`'s floor went from a lighter to the shell's darker brown. Per-room floor colour would need an export on the shell; add it when a room needs it.
- *The strike has three timed phases: windup 0.06s, active 0.10s, recovery 0.12s.* All exported on `Staff`. Windup telegraphs, recovery is the commitment. Starting values are guesses; tune by feel.
- *The player faces four ways only, and facing locks during a swing.* Predictable and readable (ALttP style). Facing only changes on input, so it persists when standing still. There is no on-screen facing indicator yet; real art will provide one.
- *Moving while swinging is slowed to 30% (`strike_move_factor`), not stopped.*
- *Hits use a hitbox/hurtbox pair.* `Staff` (mask: "hurtbox" layer) finds `Hurtbox` areas. A target is struck once per swing. A hurtbox only emits `struck`; its owner decides the reaction, same pattern as `Interactable`.
- *Hit-stop is an autoload (`HitStop`) that zeroes `Engine.time_scale` for 0.06s.* An autoload so a deleted node can never leave time frozen. It freezes everything, including tweens, which holds the hit flash on screen.
- *`StrikeDummy` is a training post, not a person or animal.* It exists only to tune feel. It does not break and has no health.
- *No input buffering.* A press during recovery is ignored. Revisit if it feels unresponsive.
- *The lantern toggles on `tool` (K) and starts off.* The dark room is seen dark first, then solved with the key. `starts_on` is exported if that confuses testers. When the sling arrives, `tool` needs a selected-tool slot; for now it calls the lantern directly.
- *The lantern is a child of the player, with a soft fade (0.15s).* The fade is an exported value. A hard cut felt wrong on paper; tune by eye.
- *Light has no shadows yet.* Walls do not block light until they get `LightOccluder2D` nodes. See `ideas.md`.
- *Darkness is a `CanvasModulate` in the room, not part of the lantern.* Rooms decide how dark they are. The lantern in `test_room` has a faint effect and is harmless there.
- *`dark_room.tscn` is run on its own with F6.* No door or scene change between rooms yet; that is its own system and was not asked for.
- *The whole game pauses while dialogue is open.* `DialogueBox` sets `get_tree().paused`, so the day clock and NPCs stop mid-conversation. Talking never costs schedule time. The future `pause` menu will also use tree pausing and must coexist with this.
- *`DialogueBox` is an autoload scene.* Any NPC, sign or door can call `DialogueBox.show_lines(...)` with no wiring through the room.
- *Interaction is player-driven.* The player owns a sensor `Area2D` (mask: "interactable" layer) and interacts with the nearest `Interactable` in reach. Things being interacted with only emit `interacted` and decide for themselves what happens.
- *Trust is a per-character int in `WorldState`, defaulting to 0.* Dialogue tiers (`min_trust` plus lines) are data in `data/dialogue/`; the highest tier reached wins. Tier thresholds 0, 2, 5 in the test villager are arbitrary.
- *Temporary debug key: `debug_trust_up` (`]`) adds 1 trust for every villager, debug builds only.* Remove once trust has real sources.
- *All dialogue text is `TODO:` placeholder.* No story content written.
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
