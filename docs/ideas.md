# Ideas

Things worth keeping that we are not building now. Add the date and a line on why it might matter. Move to `design.md` if adopted.

## 2026-11-06

- *A better downhill visual.* The slope's animated chevrons and darkening tint (`RailSlope._draw`) are a stand-in. Wanted: something that reads as a real drop at a glance, e.g. rail ties that foreshorten, a shaded lip, dust and pebbles sliding down, a sound. Everything slope-related is in `rail_slope.gd` `_draw`, so it can be swapped without touching the logic.

## 2026-11-04

- *More things to hook.* Crates to drag into stepping stones, levers to pull, rings. The plank is the first; `HookPoint.hooked` is the extension point.
- *Hook onto a fixed anchor to move yourself.* Rails and ledges you can catch and heave across or up. Distinct from the plank: here the player moves, so it needs a believable, effortful animation. Good fit for climbing ledges, per the design doc.
- *Gravity slide.* Hook a sloped rail or ledge and slide along it, carried by the slope rather than by the hook. The staff is the grip, gravity does the work. Needs sloped geometry and a direction, so likely a dungeon feature.
- *Retrievable bridges.* Pull a plank back to reuse it elsewhere. Needs a rule for what happens if you are standing on it.
- *Input buffering for the strike.* Remember a press made late in recovery and fire it as soon as the swing ends. Cheap, and it is a big part of "responsive".
- *Brittle objects the strike can break, and switches it can hit.* Both are in the design doc; the hurtbox already supports them.
- *Walls cast shadows from the lantern.* Add `LightOccluder2D` to walls and turn on `shadow_enabled`. Big mood gain, and it makes "reading" a room with light feel real.
- *Subtle lantern flicker.* A small energy wobble would make the light feel alive. Also a natural hook for the uncanny later ("sometimes the light shows things that aren't there").
- *Bats scatter from the lantern.* Already in the design doc; the light's radius is the thing they would react to.
- *Clock HUD as a sun/moon icon instead of text.* Fits "icons over text" and the 6-year-old pillar.
- *Pocket watch UI to choose a rest time.* Already floated in the design doc; the slice only skips to the next period.
- *Signs with a small picture instead of (or beside) the words.* A loaf for the bakery, a cross for the church, a quill for the ledger office. Fits "icons over text" and a young reader. Signs show plain words for now.

## Lightable lamps (2026-11-07)

Old oil lamps on posts along the mine's main drift. Touch one with the lit lantern and it stays lit, lighting a patch of the room for good. Gives a believable reason for lit and unlit areas, a visible record of progress, and a safe spot in dead air. Not building now; revisit when the per-room ambient setting exists.
