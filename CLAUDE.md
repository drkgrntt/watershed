# Watershed (working title)

A 2D top-down adventure with a metroidvania lean, built in Godot 4 with GDScript. Solo project by Derek, aiming for Steam eventually.

## The game in brief

A drought-stricken frontier town survives because of a dam. The dam drowned the home of the people the town's founders pushed out. As the reservoir drops, the drowned settlement resurfaces. The player is a young surveyor's apprentice who explores real places (mines, a ghost town, a crypt, a power plant), earns trust on both sides, and pieces together what really happened.

Touchstones: Majora's Mask (a town of people with schedules), Metroid (a world that folds together), Lost (slow mystery), LotR (deep history).

The full design doc lives in `docs/design.md`. Read it before making design-level decisions.

## Design pillars

- *Fun without the story.* Every mechanic should be fun with placeholder boxes and no story at all. Movement, combat-lite, and dungeons carry their own weight. Game feel (responsiveness, hit-stop, knockback, momentum) is a first-class concern, not polish for later.
- *Show, don't tell.* Story comes through the world, schedules, and consequences, not text dumps.
- *People are not enemies.* With people, consequence replaces combat. Threats are animals, the environment, and getting caught. The one exception is the scavenger crew in the ghost town, who can be fought with no trust cost.
- *Every system creates a choice or reinforces the theme.* Water matters; hunger and sleep meters do not exist.
- *Faith, treated faithfully, never preachy.* Scripture is texture in the world, never the explanation. No character explains theology. People can fail; the game never implies God, the Bible, or faith is the problem.
- *Playable by a 6-year-old, still good at 40.* Icons over text, low punishment, teach before testing.
- *Low floor, high ceiling.* The main path is completable by a patient newcomer; harder challenge lives in optional layers. Difficulty is four independent axes (puzzle, combat, navigation, survival), and assist toggles replace Easy/Normal/Hard. Anything that affects difficulty (damage, parry window, telegraph time, thirst rate) is an `@export` or lives in a settings Resource so assists can hook in later. Don't build the assist menu yet. Details in `docs/design.md`.
- *Small and finishable.* The target is town plus three dungeons, roughly 12 main characters. Resist scope creep.

## About me

I'm a senior web developer (TypeScript, React, Go, Node) and new to Godot and game development. When you introduce a Godot concept for the first time, explain it briefly, ideally by relating it to web or backend concepts I already know. Don't over-explain programming basics.

## Tech

- Godot 4, standard build (not .NET). GDScript only.
- Developed on Linux, exported to Windows, Mac, and Linux for Steam.
- 2D top-down with dynamic lighting (Light2D, PointLight2D, CanvasModulate for darkness, normal-mapped sprites later). Visual references: A Link to the Past, Minish Cap, Eastward. The reservoir's discrete water levels are separate tile layers swapped per stage.
- Camera is undecided: screen-by-screen (classic Zelda, leading option) vs. continuous scrolling. Keep the camera behind a small, swappable script so both can be tried in the slice.
- Placeholder art only for now: colored shapes or free CC0 packs.

## Project structure

```
res://
  autoload/        # Global singletons (GameClock, WorldState)
  scenes/
    player/
    npcs/
    world/         # Rooms, town, dungeons
    ui/
  scripts/         # Shared scripts not tied to one scene
  data/
    schedules/     # NPC schedule Resources
    dialogue/
  assets/          # Placeholder art and audio
docs/
  design.md
```

Follow this structure. If something doesn't fit, propose a change instead of improvising.

## Conventions

- Use static typing everywhere: `var speed: float = 120.0`, `func take_hit(amount: int) -> void:`.
- Files and folders in `snake_case`. Use `class_name` in PascalCase for reusable types.
- Signals are named in the past tense: `dialogue_finished`, `trust_changed`.
- Prefer signals over nodes reaching into each other's internals. Children don't know about their parents.
- Use `@export` for anything I might want to tune in the editor (speeds, timings, ranges).
- Keep game content as data (Resources), not hardcoded logic: NPC schedules, dialogue, keepsakes, trust thresholds.
- Define input actions in the Input Map (`move_up`, `interact`, `staff`, etc.), never raw keycodes.
- Keep functions small and readable. Comment the *why*, not the *what*.

## Core systems (planned)

Time is split into separate clocks, each with one job. Keep them separate in code.

- *GameClock* (autoload): the day clock. Morning, afternoon, evening, night. Resting skips ahead and is always free. Drives NPC schedules only. Emits signals when time changes.
- *WorldState* (autoload): story flags, trust, and the season clock. The reservoir level is a few discrete stages advanced by story beats, never by time passing.
- *Local water*: player-driven (sluices, cisterns, pumps). Belongs to rooms, not to a global clock.
- *NPC schedules*: each NPC has a schedule Resource mapping time of day to a location and activity.
- *Trust*: per character, never a single karma value. Tiers (roughly acquainted, trusted, devoted) unlock rewards. Some trust is chained: a character only opens up once another one trusts you. All of it is data (Resources), and a validation script should check the trust graph for cycles and unreachable essential rewards.
- *Player tools*: the staff (strike, vault, hook, brace, probe) and the lantern. The sling comes later as a trust reward; it's utility first (switches, bells, startling animals), with windup and limited stones.
- *Combat-lite*: animals with readable behaviors, a dodge, and the staff brace as a timed parry. Stun and drive off rather than kill.
- *Survival*: hearts for health, no passive regeneration. A canteen for water; thirst can be turned off as an assist option. Food heals. Sleep is not required.
- *Notebook*: sketches over text. Some knowledge (matched inscriptions, a few sketches) carries over between playthroughs.

## Working rules

- *Scene files:* I often have scenes open in the editor. Don't edit a `.tscn` file without telling me which one, so I can close it first or make the change in the editor myself. Editing `.gd` scripts is always fine.
- Work in small, testable steps. After a change, tell me how to test it in the editor (which scene to run, what to press, what should happen).
- Don't add systems, features, or dependencies I didn't ask for. Suggest them instead.
- If a request conflicts with the design pillars or the design doc, point it out before building.
- Commit-sized changes. Suggest a commit message when a step is done.
- Don't touch the `.godot/` folder; it's generated and gitignored.

## Documentation

Document as we go, without waiting to be asked.

- *Design changes* go in `docs/design.md` in the same step as the code, and get called out in the step summary.
- *Decisions made while building* (why X over Y, placeholder values, known shortcuts, things deliberately deferred) go in `docs/decisions.md`, newest first, dated.
- *Ideas we are not building now* go in `docs/ideas.md`. Capture them there instead of building them (see scope creep above).

## Writing for the game

When writing any in-game text (dialogue, UI, item descriptions):

- Short lines. Assume a young reader might be playing.
- Characters sound like people, not quest-givers. Understatement over exposition.
- No em-dashes.
- Scripture is quoted from the KJV only (public domain). Inscriptions carry no citations.
- Use the character names in the design doc. Don't invent new main characters; background townsfolk are fine.
- Never write placeholder story content I didn't ask for. Use obvious placeholder text like `TODO: Mattie greeting` instead.

## Current milestone: first slice

The goal is to learn Godot and prove the core feel. Placeholder art only.

- [x] Player moves around a room with collision
- [x] GameClock autoload, time shown on screen, rest to skip ahead
- [x] One villager walks between points on a data-driven schedule
- [x] Talk to the villager; dialogue changes based on one trust value
- [x] The staff, with strike and hook
- [x] A dark room that needs the lantern (2D lights)

## Next milestone: the mine

The first dungeon, in five areas (design in `docs/design.md`, "The mine"). Greybox only until each area plays well.

- [ ] Upper workings: carts, timber and probing, taught safely
- [ ] Middle galleries: bad air and the lantern; the official map stops matching
- [ ] Flooded lower levels: pumps and water; the dungeon tool (iron-shod tip) is found here
- [ ] The sealed section: Jonas Pell's secret
- [ ] The den: the bear, and the way out to the hills

After the slice: (pixel scale settled: 640x360, 16px; palette is hybrid, see `docs/decisions.md`) build *town plus one dungeon*.
